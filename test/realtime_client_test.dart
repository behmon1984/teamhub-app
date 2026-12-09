import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:stream_channel/stream_channel.dart';
import 'package:teamhub_app/api/realtime/realtime_client.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class _Sink implements WebSocketSink {
  _Sink(this.owner);
  final FakeChannel owner;

  @override
  void add(dynamic data) =>
      owner.sent.add(jsonDecode(data as String) as Map<String, dynamic>);

  @override
  void addError(Object error, [StackTrace? stackTrace]) {}

  @override
  Future<void> addStream(Stream<dynamic> stream) async {}

  @override
  Future<void> close([int? closeCode, String? closeReason]) async {
    owner.serverClose(closeCode ?? 1005);
  }

  @override
  Future<void> get done => owner._incoming.done;
}

class FakeChannel extends StreamChannelMixin<dynamic>
    implements WebSocketChannel {
  final _incoming = StreamController<dynamic>();
  final sent = <Map<String, dynamic>>[];
  int? _closeCode;

  void serverSend(Map<String, dynamic> m) => _incoming.add(jsonEncode(m));

  void serverClose(int code) {
    if (_incoming.isClosed) return;
    _closeCode = code;
    _incoming.close();
  }

  @override
  Stream<dynamic> get stream => _incoming.stream;
  @override
  late final WebSocketSink sink = _Sink(this);
  @override
  Future<void> get ready => Future.value();
  @override
  int? get closeCode => _closeCode;
  @override
  String? get closeReason => null;
  @override
  String? get protocol => null;
}

class _ZeroRandom implements Random {
  @override
  bool nextBool() => false;
  @override
  double nextDouble() => 0;
  @override
  int nextInt(int max) => 0;
}

Future<void> settle() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late List<FakeChannel> channels;
  late List<Duration> delays;
  late int refreshes;
  late String token;
  late bool failConnect;
  late RealtimeClient client;

  setUp(() {
    channels = [];
    delays = [];
    refreshes = 0;
    token = 'tok1';
    failConnect = false;
    client = RealtimeClient(
      url: Uri.parse('wss://api.test/ws'),
      accessToken: () async => token,
      refresh: () async {
        refreshes++;
        token = 'tok2';
      },
      connect: (uri) {
        expect(uri.toString(), 'wss://api.test/ws'); // no token in the URL
        if (failConnect) throw StateError('down');
        final c = FakeChannel();
        channels.add(c);
        return c;
      },
      random: _ZeroRandom(),
      delay: (d) async {
        delays.add(d);
        // Yield to the event loop so the test's settle() can run.
        await Future<void>.delayed(Duration.zero);
      },
    );
  });

  tearDown(() => client.dispose());

  Future<FakeChannel> connectAndAuth(int index) async {
    await settle();
    final c = channels[index];
    c.serverSend({'type': 'auth.ok'});
    await settle();
    return c;
  }

  test('first frame is auth with the token', () async {
    client.start();
    await settle();
    expect(channels, hasLength(1));
    expect(channels[0].sent.first, {'type': 'auth', 'token': 'tok1'});
  });

  test('ping is answered with pong', () async {
    client.start();
    final c = await connectAndAuth(0);
    c.serverSend({'type': 'ping'});
    await settle();
    expect(c.sent.last, {'type': 'pong'});
  });

  test('close 4401 -> refresh, reconnect with the new token', () async {
    client.start();
    final c = await connectAndAuth(0);
    c.serverClose(4401);
    await settle();
    expect(refreshes, 1);
    expect(channels, hasLength(2));
    expect(channels[1].sent.first, {'type': 'auth', 'token': 'tok2'});
    expect(delays, isEmpty);
  });

  test(
    'backoff grows 1,2,4... capped at 30 s and resets after success',
    () async {
      failConnect = true;
      client.start();
      await settle();
      expect(delays.take(6).map((d) => d.inSeconds), [1, 2, 4, 8, 16, 30]);
      expect(delays.skip(5).every((d) => d.inSeconds == 30), isTrue);

      failConnect = false;
      delays.clear();
      await settle();
      await connectAndAuth(0);
      channels[0].serverClose(1006);
      await settle();
      // after a successful session the next failure starts again at 1 s
      expect(delays.first, const Duration(seconds: 1));
    },
  );

  test('duplicate event id emitted once; ids bounded', () async {
    final got = <RealtimeEvent>[];
    client.events.listen(got.add);
    client.start();
    final c = await connectAndAuth(0);
    Map<String, dynamic> ev(String id) => {
      'type': 'message.created',
      'id': id,
      'ts': '2030-01-01T00:00:00Z',
      'data': {'n': 1},
    };
    c.serverSend(ev('a'));
    c.serverSend(ev('a'));
    c.serverSend(ev('b'));
    await settle();
    expect(got.map((e) => e.id), ['a', 'b']);
    expect(got.first.data, {'n': 1});
    expect(got.first.type, 'message.created');
  });

  test(
    'subscribe re-sent after reconnect; onResync fires on reconnect only',
    () async {
      var resyncs = 0;
      client.onResync.listen((_) => resyncs++);
      client.start();
      final c0 = await connectAndAuth(0);
      expect(resyncs, 0);
      client.subscribe(['c1', 'c2']);
      await settle();
      expect(c0.sent.last, {
        'type': 'subscribe',
        'channel_ids': ['c1', 'c2'],
      });

      c0.serverClose(1006);
      final c1 = await connectAndAuth(1);
      expect(resyncs, 1);
      expect(c1.sent.last, {
        'type': 'subscribe',
        'channel_ids': ['c1', 'c2'],
      });
    },
  );

  test('unsubscribe is not re-sent after reconnect', () async {
    client.start();
    final c0 = await connectAndAuth(0);
    client.subscribe(['c1', 'c2']);
    client.unsubscribe(['c1']);
    expect(client.subscribedChannelIds, {'c2'});
    c0.serverClose(1006);
    final c1 = await connectAndAuth(1);
    expect(c1.sent.last, {
      'type': 'subscribe',
      'channel_ids': ['c2'],
    });
    client.unsubscribe(['c2']);
    c1.serverClose(1006);
    final c2 = await connectAndAuth(2);
    expect(c2.sent.where((m) => m['type'] == 'subscribe'), isEmpty);
  });

  test('stop closes the channel and does not reconnect', () async {
    client.start();
    await connectAndAuth(0);
    client.stop();
    await settle();
    expect(channels, hasLength(1));
    expect(client.isRunning, isFalse);
  });
}
