import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../api/realtime/realtime_client.dart';
import '../../auth/data/auth_controller.dart';
import '../../auth/data/auth_providers.dart';
import '../../media/data/media_models.dart';
import '../../spaces/data/spaces_providers.dart';
import 'messages_repository.dart';
import 'models.dart';

/// API failures are shown with a retry button, not retried silently.
Duration? _noRetry(int retryCount, Object error) => null;

final messagesRepositoryProvider = Provider<MessagesRepository>((ref) {
  // Like SpacesRepository: the auth interceptor is installed by the auth
  // controller, which the app shell depends on.
  return MessagesRepository(ref.watch(apiClientProvider));
});

/// Id of the signed-in user (null when signed out).
final currentUserIdProvider = Provider<String?>((ref) {
  final auth = ref.watch(authControllerProvider);
  return auth is AuthSignedIn ? auth.me.id : null;
});

/// Channels of a space (general + per project) with unread counts.
final channelsProvider = FutureProvider.family<List<Channel>, String>((
  ref,
  spaceId,
) {
  ref.watch(currentUserIdProvider);
  return ref.watch(messagesRepositoryProvider).listChannels(spaceId);
}, retry: _noRetry);

/// Realtime events after which the channel list (last message time, unread
/// counts) is stale.
const channelListEventTypes = {'message.created', 'message.deleted'};

/// Keeps [channelsProvider] fresh while the channel list is on screen:
/// refetch (debounced) on message events and on realtime resync.
final channelsSyncProvider = Provider<void>((ref) {
  final client = ref.watch(realtimeClientProvider);
  final debounce = ref.watch(unreadDebounceProvider);
  Timer? timer;
  void refresh() {
    timer?.cancel();
    timer = Timer(debounce, () => ref.invalidate(channelsProvider));
  }

  final eventSub = client.events
      .where((e) => channelListEventTypes.contains(e.type))
      .listen((_) => refresh());
  final resyncSub = client.onResync.listen((_) => refresh());
  ref.onDispose(() {
    timer?.cancel();
    eventSub.cancel();
    resyncSub.cancel();
  });
});

/// Quiet period before the read marker is sent.
final readMarkerDebounceProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 800),
);

/// A channel's top-level list ([parentId] null) or one thread's replies.
typedef MessageListKey = ({String channelId, String? parentId});

class MessageListState {
  const MessageListState({
    this.messages = const [],
    this.nextCursor,
    this.loadingOlder = false,
    this.olderError,
    this.lastReadMessageId,
  });

  /// Newest first (the order of the API); the UI renders it with a reversed
  /// list so the newest message sits at the bottom.
  final List<Message> messages;

  /// Cursor of the next OLDER page; null when the history is complete.
  final String? nextCursor;
  final bool loadingOlder;
  final Object? olderError;

  /// Last message I have read in this channel (null = unknown).
  final String? lastReadMessageId;

  bool get hasOlder => nextCursor != null;

  MessageListState copyWith({
    List<Message>? messages,
    Object? nextCursor = _keep,
    bool? loadingOlder,
    Object? olderError = _keep,
    String? lastReadMessageId,
  }) => MessageListState(
    messages: messages ?? this.messages,
    nextCursor: identical(nextCursor, _keep)
        ? this.nextCursor
        : nextCursor as String?,
    loadingOlder: loadingOlder ?? this.loadingOlder,
    olderError: identical(olderError, _keep) ? this.olderError : olderError,
    lastReadMessageId: lastReadMessageId ?? this.lastReadMessageId,
  );
}

const Object _keep = Object();

String _newClientId() {
  final r = Random.secure();
  final suffix = List.generate(
    8,
    (_) => r.nextInt(16).toRadixString(16),
  ).join();
  return '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}-$suffix';
}

final _channelRefs = Expando<Map<String, int>>('channelRefs');

void _retainChannel(RealtimeClient client, String channelId) {
  final refs = _channelRefs[client] ??= <String, int>{};
  refs[channelId] = (refs[channelId] ?? 0) + 1;
  client.subscribe([channelId]);
}

void _releaseChannel(RealtimeClient client, String channelId) {
  final refs = _channelRefs[client];
  final n = (refs?[channelId] ?? 0) - 1;
  if (refs == null || n > 0) {
    refs?[channelId] = n;
    return;
  }
  refs.remove(channelId);
  client.unsubscribe([channelId]);
}

/// Loaded messages of one channel / thread, kept live from the realtime
/// stream. Messages are de-duplicated by id, so the POST response and the
/// `message.created` event can arrive in either order.
class MessageListController extends AsyncNotifier<MessageListState> {
  MessageListController(this.key);

  final MessageListKey key;

  /// Latest server time seen (message timestamps, event `ts`): the `since`
  /// anchor of a resync, so the device clock is never used.
  DateTime? _serverTime;
  final _buffer = <Message>[];
  final _countedReplies = <String>{};
  Timer? _readTimer;
  String? _pendingRead;

  MessagesRepository get _repo => ref.read(messagesRepositoryProvider);

  @override
  Future<MessageListState> build() async {
    final client = ref.watch(realtimeClientProvider);
    // A channel screen and its thread screen share the channel id: the
    // subscription is reference-counted and dropped with the last screen.
    _retainChannel(client, key.channelId);
    final eventSub = client.events.listen(_onEvent);
    final resyncSub = client.onResync.listen((_) => _resync());
    ref.onDispose(() {
      _releaseChannel(client, key.channelId);
      eventSub.cancel();
      resyncSub.cancel();
      _readTimer?.cancel();
    });

    final page = await _repo.listMessages(
      key.channelId,
      parentId: key.parentId,
    );
    final loaded = _sorted([
      for (final m in page.items)
        if (_belongs(m)) m,
    ]);
    for (final m in loaded) {
      _touch(m.createdAt);
      _touch(m.editedAt);
    }
    var result = MessageListState(
      messages: loaded,
      nextCursor: page.nextCursor,
    );
    // Events that arrived while the first page was loading.
    final buffered = List<Message>.of(_buffer);
    _buffer.clear();
    for (final m in buffered) {
      result = _merge(result, m, replace: false);
    }
    return result;
  }

  bool _belongs(Message m) =>
      m.channelId == key.channelId && m.parentId == key.parentId;

  List<Message> _sorted(List<Message> l) => l
    ..sort((a, b) {
      final c = b.createdAt.compareTo(a.createdAt);
      return c != 0 ? c : b.id.compareTo(a.id);
    });

  void _touch(DateTime? t) {
    if (t == null) return;
    final cur = _serverTime;
    if (cur == null || t.isAfter(cur)) _serverTime = t;
  }

  MessageListState _merge(
    MessageListState s,
    Message m, {
    required bool replace,
  }) {
    if (!_belongs(m)) return s;
    final i = s.messages.indexWhere((e) => e.id == m.id);
    if (i >= 0) {
      if (!replace) return s;
      final list = [...s.messages]..[i] = m;
      return s.copyWith(messages: list);
    }
    if (m.deleted) return s; // tombstone of something never loaded
    return s.copyWith(messages: _sorted([...s.messages, m]));
  }

  /// Applies [m]. [replace] false = insert only (creation); true = also
  /// overwrite an existing entry (edit, tombstone, resync).
  void _apply(Message m, {required bool replace}) {
    _touch(m.createdAt);
    _touch(m.editedAt);
    final cur = state.value;
    if (cur == null) {
      if (_belongs(m)) _buffer.add(m);
      return;
    }
    state = AsyncData(_merge(cur, m, replace: replace));
  }

  void _update(String messageId, Message Function(Message) f) {
    final cur = state.value;
    if (cur == null) return;
    final i = cur.messages.indexWhere((e) => e.id == messageId);
    if (i < 0) return;
    final list = [...cur.messages]..[i] = f(cur.messages[i]);
    state = AsyncData(cur.copyWith(messages: list));
  }

  /// A reply was created: the parent's `reply_count` grows once per reply.
  void bumpReplyCount(String parentId, String replyId) {
    if (key.parentId != null || !_countedReplies.add(replyId)) return;
    _update(parentId, (p) => p.copyWith(replyCount: p.replyCount + 1));
  }

  void _onEvent(RealtimeEvent e) {
    _touch(e.ts);
    try {
      switch (e.type) {
        case 'message.created':
          final m = Message.fromJson(e.data);
          if (m.channelId != key.channelId) return;
          if (m.parentId != null && key.parentId == null) {
            bumpReplyCount(m.parentId!, m.id);
          }
          _apply(m, replace: false);
        case 'message.updated':
          _apply(Message.fromJson(e.data), replace: true);
        case 'message.deleted':
          final id = e.data['id'];
          if (id is String) {
            if (e.data['channel_id'] != null &&
                e.data['channel_id'] != key.channelId) {
              return;
            }
            _update(id, (m) => m.copyWith(deleted: true));
          }
        case 'read.updated':
          final rs = ReadState.fromJson(e.data);
          final cur = state.value;
          if (rs.channelId == key.channelId &&
              cur != null &&
              rs.lastReadMessageId != null) {
            state = AsyncData(
              cur.copyWith(lastReadMessageId: rs.lastReadMessageId),
            );
          }
        case 'voice.updated':
          final v = VoiceNote.fromJson(e.data);
          final cur = state.value;
          if (cur == null) return;
          for (final m in cur.messages) {
            if (m.voice?.id == v.id) _update(m.id, (x) => x.copyWith(voice: v));
          }
      }
    } on Object {
      // A malformed event must never break the list.
    }
  }

  /// After a reconnect: fetch what changed since the last server time we saw.
  Future<void> _resync() async {
    final cur = state.value;
    if (cur == null) return;
    final anchor = _serverTime;
    if (anchor == null) {
      ref.invalidateSelf();
      return;
    }
    try {
      final changed = await _repo.listMessagesSince(
        key.channelId,
        anchor.subtract(const Duration(seconds: 1)),
        parentId: key.parentId,
      );
      for (final m in changed) {
        _apply(m, replace: true);
      }
    } on Object {
      // Best effort: the next resync or a manual refresh catches up.
    }
  }

  /// Loads the next older page (cursor). Safe to call repeatedly.
  Future<void> loadOlder() async {
    final cur = state.value;
    if (cur == null || cur.nextCursor == null || cur.loadingOlder) return;
    state = AsyncData(cur.copyWith(loadingOlder: true, olderError: null));
    try {
      final page = await _repo.listMessages(
        key.channelId,
        cursor: cur.nextCursor,
        parentId: key.parentId,
      );
      var next = state.value ?? cur;
      for (final m in page.items) {
        next = _merge(next, m, replace: false);
      }
      state = AsyncData(
        next.copyWith(
          nextCursor: page.nextCursor,
          loadingOlder: false,
          olderError: null,
        ),
      );
    } on Object catch (e) {
      final now = state.value ?? cur;
      state = AsyncData(now.copyWith(loadingOlder: false, olderError: e));
    }
  }

  /// Posts a message. The reply is added right away; the `message.created`
  /// event that follows is ignored (same id).
  Future<Message> send(MessageCreate body) async {
    final m = await _repo.postMessage(
      key.channelId,
      MessageCreate(
        kind: body.kind,
        body: body.body,
        parentId: key.parentId ?? body.parentId,
        attachmentIds: body.attachmentIds,
        voiceId: body.voiceId,
        mentions: body.mentions,
        clientId: body.clientId ?? _newClientId(),
      ),
    );
    _apply(m, replace: false);
    if (m.parentId != null) {
      final main = messageListProvider((
        channelId: m.channelId,
        parentId: null,
      ));
      // ignore: deprecated_member_use
      if (ref.exists(main)) {
        ref.read(main.notifier).bumpReplyCount(m.parentId!, m.id);
      }
    }
    return m;
  }

  Future<void> edit(
    String messageId,
    String body,
    List<Mention> mentions,
  ) async {
    final m = await _repo.editMessage(
      messageId,
      MessageEdit(body: body, mentions: mentions),
    );
    _apply(m, replace: true);
  }

  Future<void> delete(String messageId) async {
    await _repo.deleteMessage(messageId);
    _update(messageId, (m) => m.copyWith(deleted: true));
  }

  /// Converts a message to a task / bug and shows the badge on it.
  Future<WorkItemRef> convertToWorkItem(
    String messageId,
    WorkItemFromMessage body,
  ) async {
    final ref0 = await _repo.createWorkItem(messageId, body);
    _update(
      messageId,
      (m) => m.copyWith(
        workItem: WorkItemBadge(id: ref0.id, stateGroup: ref0.stateGroup),
      ),
    );
    return ref0;
  }

  /// The newest message is on screen: mark it read after a quiet period, then
  /// refresh the unread counts. Only meaningful for a channel's main list.
  void newestVisible() {
    final cur = state.value;
    if (cur == null || cur.messages.isEmpty || key.parentId != null) return;
    final id = cur.messages.first.id;
    if (id == cur.lastReadMessageId || id == _pendingRead) return;
    _pendingRead = id;
    _readTimer?.cancel();
    _readTimer = Timer(ref.read(readMarkerDebounceProvider), _flushRead);
  }

  Future<void> _flushRead() async {
    final id = _pendingRead;
    if (id == null) return;
    try {
      final rs = await _repo.markRead(key.channelId, id);
      final cur = state.value;
      if (cur != null) {
        state = AsyncData(
          cur.copyWith(lastReadMessageId: rs.lastReadMessageId ?? id),
        );
      }
      ref.invalidate(unreadProvider);
      ref.invalidate(channelsProvider);
    } on Object {
      _pendingRead = null; // try again on the next trigger
    }
  }
}

final messageListProvider = AsyncNotifierProvider.autoDispose
    .family<MessageListController, MessageListState, MessageListKey>(
      MessageListController.new,
      retry: _noRetry,
    );
