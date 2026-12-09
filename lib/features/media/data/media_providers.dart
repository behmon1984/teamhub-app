import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../api/api_exception.dart';
import '../../auth/data/auth_providers.dart';
import 'media_models.dart';
import 'media_repository.dart';

final mediaRepositoryProvider = Provider<MediaRepository>((ref) {
  // Reading the auth repository installs the auth interceptor on the client.
  ref.watch(authRepositoryProvider);
  return MediaRepository(api: ref.watch(apiClientProvider));
});

/// Signed, short-lived URL of an attachment, for `Image.network`.
final attachmentUrlProvider = FutureProvider.family<String, String>((
  ref,
  attachmentId,
) async {
  final r = await ref
      .watch(mediaRepositoryProvider)
      .attachmentUrl(attachmentId);
  return r.url;
});

/// Poll timing of [voiceNoteProvider]; overridable in tests.
class VoicePolling {
  const VoicePolling({
    this.interval = const Duration(seconds: 3),
    this.timeout = const Duration(minutes: 2),
  });
  final Duration interval;

  /// After this long without `done`/`failed` the UI says "still converting".
  final Duration timeout;
}

final voicePollingProvider = Provider<VoicePolling>(
  (ref) => const VoicePolling(),
);

class VoiceTrackState {
  const VoiceTrackState({
    this.note,
    this.error,
    this.slow = false,
    this.loading = true,
  });

  final VoiceNote? note;

  /// Set when the note cannot be loaded (404, offline on first load).
  final ApiException? error;

  /// Polling stopped after the timeout while still queued/processing.
  final bool slow;
  final bool loading;

  VoiceTrackState copyWith({
    VoiceNote? note,
    ApiException? error,
    bool clearError = false,
    bool? slow,
    bool? loading,
  }) => VoiceTrackState(
    note: note ?? this.note,
    error: clearError ? null : (error ?? this.error),
    slow: slow ?? this.slow,
    loading: loading ?? this.loading,
  );
}

/// Tracks one voice note: realtime `voice.updated` events AND a 3 s poll of
/// `GET /v1/voice/{id}` while queued/processing (so it works without the
/// WebSocket). Polling stops at done/failed and after [VoicePolling.timeout].
class VoiceNoteTracker extends Notifier<VoiceTrackState> {
  VoiceNoteTracker(this.id);

  final String id;
  Timer? _timer;
  StreamSubscription<dynamic>? _events;
  // Time spent waiting for a result: timer waits + request durations. (Not a
  // Stopwatch over the whole span, so tests with fake time work too.)
  Duration _waited = Duration.zero;
  bool _disposed = false;

  MediaRepository get _repo => ref.read(mediaRepositoryProvider);
  VoicePolling get _cfg => ref.read(voicePollingProvider);

  @override
  VoiceTrackState build() {
    ref.onDispose(() {
      _disposed = true;
      _timer?.cancel();
      _events?.cancel();
    });
    _events = ref.read(realtimeClientProvider).events.listen((e) {
      if (e.type != 'voice.updated' || e.data['id'] != id) return;
      try {
        _apply(VoiceNote.fromJson(e.data));
      } on Object {
        // malformed payload: the poll (or next event) corrects it
      }
    });
    Future.microtask(_begin);
    return const VoiceTrackState();
  }

  Future<void> _begin() async {
    if (_disposed) return;
    await _fetch(initial: true);
  }

  /// Re-load after an initial error, or restart a timed-out poll.
  Future<void> refresh() async {
    state = state.copyWith(loading: true, clearError: true, slow: false);
    await _fetch(initial: true);
  }

  Future<void> retry() async {
    try {
      final n = await _repo.retryVoice(id);
      if (_disposed) return;
      _apply(n, force: true);
      _startPolling();
    } on ApiException catch (e) {
      if (!_disposed) state = state.copyWith(error: e, loading: false);
    }
  }

  Future<void> _fetch({bool initial = false}) async {
    final sw = Stopwatch()..start();
    try {
      final n = await _repo.getVoice(id);
      if (_disposed) return;
      if (!initial) _waited += sw.elapsed;
      _apply(n);
      if (n.status.isPending) initial ? _startPolling() : _schedule();
    } on ApiException catch (e) {
      if (_disposed) return;
      if (initial || e.status == 404) {
        _timer?.cancel();
        state = state.copyWith(error: e, loading: false);
      } else {
        _schedule(); // transient: keep polling until the timeout
      }
    }
  }

  void _apply(VoiceNote n, {bool force = false}) {
    if (_disposed) return;
    final cur = state.note;
    // A late/stale "pending" snapshot must not undo a terminal one.
    if (!force && cur != null && !cur.status.isPending && n.status.isPending) {
      return;
    }
    state = state.copyWith(
      note: n,
      clearError: true,
      loading: false,
      slow: n.status.isPending ? state.slow : false,
    );
    if (!n.status.isPending) _timer?.cancel();
  }

  void _startPolling() {
    _timer?.cancel();
    _waited = Duration.zero;
    state = state.copyWith(slow: false);
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    if (_waited >= _cfg.timeout) {
      if (!_disposed) state = state.copyWith(slow: true);
      return;
    }
    _timer = Timer(_cfg.interval, () async {
      if (_disposed) return;
      _waited += _cfg.interval;
      await _fetch();
    });
  }
}

final voiceNoteProvider = NotifierProvider.autoDispose
    .family<VoiceNoteTracker, VoiceTrackState, String>(VoiceNoteTracker.new);
