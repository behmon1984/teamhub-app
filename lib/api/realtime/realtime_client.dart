import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:web_socket_channel/status.dart' as status;
import 'package:web_socket_channel/web_socket_channel.dart';

/// Server -> client event (`x-websocket.envelope`).
class RealtimeEvent {
  const RealtimeEvent({
    required this.type,
    required this.id,
    required this.ts,
    required this.data,
  });

  final String type;
  final String? id;
  final DateTime ts;
  final Map<String, dynamic> data;
}

typedef ChannelFactory = WebSocketChannel Function(Uri uri);

WebSocketChannel _defaultChannel(Uri uri) => WebSocketChannel.connect(uri);

/// Realtime channel per `x-websocket` in the contract.
///
/// - the access token is sent as the FIRST frame, never in the URL;
/// - `ping` is answered with `pong`;
/// - close code 4401 -> [refresh] then reconnect;
/// - other drops -> exponential backoff with jitter (1 s .. 30 s);
/// - subscriptions are re-sent after every reconnect;
/// - [onResync] fires after each successful RE-connect (not the first
///   connect): features re-fetch with `since=` to close the gap.
class RealtimeClient {
  RealtimeClient({
    required this.url,
    required this._accessToken,
    required this._refresh,
    ChannelFactory? connect,
    Random? random,
    Future<void> Function(Duration)? delay,
    this.authTimeout = const Duration(seconds: 10),
    this.maxSeenIds = 500,
  }) : _connect = connect ?? _defaultChannel,
       _random = random ?? Random(),
       _delay = delay ?? Future<void>.delayed;

  static const authExpiredCloseCode = 4401;
  static const _minBackoff = Duration(seconds: 1);
  static const _maxBackoff = Duration(seconds: 30);

  final Uri url;
  final Duration authTimeout;
  final int maxSeenIds;
  final Future<String?> Function() _accessToken;
  final Future<void> Function() _refresh;
  final ChannelFactory _connect;
  final Random _random;
  final Future<void> Function(Duration) _delay;

  final _events = StreamController<RealtimeEvent>.broadcast();
  final _resync = StreamController<void>.broadcast();
  final _seen = <String>{}; // insertion-ordered (LinkedHashSet)
  final _channelIds = <String>{};

  bool _running = false;
  int _gen = 0;
  bool _connectedBefore = false;
  WebSocketChannel? _channel;
  bool _authed = false;
  Completer<void> _wake = Completer<void>();

  Stream<RealtimeEvent> get events => _events.stream;
  Stream<void> get onResync => _resync.stream;
  bool get isRunning => _running;

  /// Backoff for the n-th consecutive failure (0-based): 1 s, 2 s, 4 s ...
  /// capped at 30 s, minus up to 25 % jitter.
  Duration backoffFor(int attempt) {
    final ms = min(
      _maxBackoff.inMilliseconds,
      _minBackoff.inMilliseconds * (1 << min(attempt, 20)),
    );
    return Duration(
      milliseconds: (ms * (1 - 0.25 * _random.nextDouble())).round(),
    );
  }

  void start() {
    if (_running) return;
    _running = true;
    _connectedBefore = false;
    _wake = Completer<void>();
    unawaited(_loop(++_gen));
  }

  void stop() {
    if (!_running) return;
    _running = false;
    _gen++;
    _authed = false;
    if (!_wake.isCompleted) _wake.complete();
    _closeChannel();
  }

  /// Adds channels to the subscription set (sent now if connected, and again
  /// after every reconnect).
  void subscribe(Iterable<String> channelIds) {
    final before = _channelIds.length;
    _channelIds.addAll(channelIds);
    if (_authed && _channelIds.length != before) _sendSubscribe();
  }

  /// Removes channels from the subscription set.
  ///
  /// The contract has no `unsubscribe` message, so this is local only: the
  /// ids are not re-sent after the next reconnect (the server drops them with
  /// the old connection). Until then the live connection may still deliver
  /// their events; consumers filter by channel.
  void unsubscribe(Iterable<String> channelIds) {
    _channelIds.removeAll(channelIds);
  }

  /// Channels currently in the subscription set.
  Set<String> get subscribedChannelIds => Set.unmodifiable(_channelIds);

  Future<void> dispose() async {
    stop();
    await _events.close();
    await _resync.close();
  }

  bool _alive(int gen) => _running && gen == _gen;

  Future<void> _loop(int gen) async {
    var attempt = 0;
    var lastWasUnauthed4401 = false;
    while (_alive(gen)) {
      final r = await _session(gen);
      if (!_alive(gen)) break;
      if (r.authed) {
        attempt = 0;
        lastWasUnauthed4401 = false;
      }
      if (r.closeCode == authExpiredCloseCode && !lastWasUnauthed4401) {
        lastWasUnauthed4401 = !r.authed;
        try {
          await _refresh();
          continue; // reconnect right away with the new token
        } on Object {
          // fall through to backoff
        }
      }
      if (!_alive(gen)) break;
      final d = backoffFor(attempt++);
      await Future.any<void>([_delay(d), _wake.future]);
    }
  }

  Future<({bool authed, int? closeCode})> _session(int gen) async {
    final token = await _accessToken();
    if (token == null || !_alive(gen)) return (authed: false, closeCode: null);

    final WebSocketChannel ch;
    try {
      ch = _connect(url);
      _channel = ch;
      await ch.ready.timeout(authTimeout);
    } on Object {
      _closeChannel();
      return (authed: false, closeCode: null);
    }
    if (!_alive(gen)) {
      _closeChannel();
      return (authed: false, closeCode: null);
    }

    final authOk = Completer<bool>();
    final closed = Completer<void>();
    final sub = ch.stream.listen(
      (raw) => _onFrame(ch, raw, authOk),
      onError: (Object _) {},
      onDone: () {
        if (!authOk.isCompleted) authOk.complete(false);
        if (!closed.isCompleted) closed.complete();
      },
    );

    try {
      ch.sink.add(jsonEncode({'type': 'auth', 'token': token}));
    } on Object {
      // closed already; handled by onDone
    }

    var authed = false;
    final ok = await authOk.future.timeout(authTimeout, onTimeout: () => false);
    if (ok && _alive(gen)) {
      authed = true;
      _authed = true;
      if (_channelIds.isNotEmpty) _sendSubscribe();
      if (_connectedBefore) _resync.add(null);
      _connectedBefore = true;
      await closed.future;
    } else if (!closed.isCompleted) {
      try {
        unawaited(ch.sink.close(status.goingAway));
      } on Object {
        // ignore
      }
      await closed.future.timeout(const Duration(seconds: 1), onTimeout: () {});
    }
    _authed = false;
    final code = ch.closeCode;
    await sub.cancel();
    if (identical(_channel, ch)) _channel = null;
    return (authed: authed, closeCode: code);
  }

  void _onFrame(WebSocketChannel ch, dynamic raw, Completer<bool> authOk) {
    if (raw is! String) return;
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return;
    }
    if (decoded is! Map<String, dynamic>) return;
    final type = decoded['type'];
    if (type is! String) return;
    switch (type) {
      case 'auth.ok':
        if (!authOk.isCompleted) authOk.complete(true);
      case 'ping':
        try {
          ch.sink.add(jsonEncode({'type': 'pong'}));
        } on Object {
          // closing
        }
      default:
        final id = decoded['id'];
        if (id is String && !_remember(id)) return;
        final data = decoded['data'];
        _events.add(
          RealtimeEvent(
            type: type,
            id: id is String ? id : null,
            ts: DateTime.tryParse('${decoded['ts']}') ?? DateTime.now().toUtc(),
            data: data is Map<String, dynamic> ? data : const {},
          ),
        );
    }
  }

  /// Bounded LRU of seen event ids. Returns false for a duplicate.
  bool _remember(String id) {
    if (_seen.remove(id)) {
      _seen.add(id); // refresh recency
      return false;
    }
    _seen.add(id);
    if (_seen.length > maxSeenIds) _seen.remove(_seen.first);
    return true;
  }

  void _sendSubscribe() {
    try {
      _channel?.sink.add(
        jsonEncode({'type': 'subscribe', 'channel_ids': _channelIds.toList()}),
      );
    } on Object {
      // closing; re-sent after reconnect
    }
  }

  void _closeChannel() {
    final ch = _channel;
    _channel = null;
    if (ch == null) return;
    try {
      unawaited(ch.sink.close(status.normalClosure));
    } on Object {
      // ignore
    }
  }
}
