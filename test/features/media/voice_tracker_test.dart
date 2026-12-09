import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/api/api_exception.dart';
import 'package:teamhub_app/api/models.dart';
import 'package:teamhub_app/features/auth/data/auth_providers.dart';
import 'package:teamhub_app/features/media/data/media_models.dart';
import 'package:teamhub_app/features/media/data/media_providers.dart';

import '../../support/media_fakes.dart';

Future<void> until(bool Function() cond, {int ms = 1500}) async {
  final end = DateTime.now().add(Duration(milliseconds: ms));
  while (!cond()) {
    if (DateTime.now().isAfter(end)) fail('condition not reached in ${ms}ms');
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

void main() {
  late FakeMediaRepository repo;
  late FakeRealtime rt;
  late ProviderContainer container;

  ProviderContainer make({
    Duration interval = const Duration(milliseconds: 20),
    Duration timeout = const Duration(milliseconds: 300),
  }) {
    final c = ProviderContainer(
      overrides: [
        mediaRepositoryProvider.overrideWithValue(repo),
        realtimeClientProvider.overrideWithValue(rt),
        voicePollingProvider.overrideWithValue(
          VoicePolling(interval: interval, timeout: timeout),
        ),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  VoiceTrackState watch(String id) {
    container.listen(voiceNoteProvider(id), (_, _) {});
    return container.read(voiceNoteProvider(id));
  }

  setUp(() {
    repo = FakeMediaRepository();
    rt = FakeRealtime();
    container = make();
  });

  test('starts loading, then holds the fetched note', () async {
    repo.onGetVoice = (id) async => voice(id, 'queued');
    expect(watch('v1').loading, isTrue);
    await until(() => container.read(voiceNoteProvider('v1')).note != null);
    expect(
      container.read(voiceNoteProvider('v1')).note!.status,
      VoiceStatus.queued,
    );
  });

  test('polls while queued/processing and stops at done', () async {
    var n = 0;
    repo.onGetVoice = (id) async {
      n++;
      if (n < 3) return voice(id, n == 1 ? 'queued' : 'processing');
      return voice(id, 'done', transcript: 'سلام');
    };
    watch('v1');
    await until(
      () =>
          container.read(voiceNoteProvider('v1')).note?.status ==
          VoiceStatus.done,
    );
    final calls = repo.getVoiceCalls;
    expect(calls, 3);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(repo.getVoiceCalls, calls, reason: 'no polling after done');
    expect(container.read(voiceNoteProvider('v1')).note!.transcript, 'سلام');
    expect(container.read(voiceNoteProvider('v1')).slow, isFalse);
  });

  test('stops at failed', () async {
    repo.onGetVoice = (id) async => voice(id, 'failed', error: 'stt_timeout');
    watch('v1');
    await until(
      () =>
          container.read(voiceNoteProvider('v1')).note?.status ==
          VoiceStatus.failed,
    );
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(repo.getVoiceCalls, 1);
  });

  test(
    'realtime voice.updated completes it without waiting for the poll',
    () async {
      container.dispose();
      container = make(interval: const Duration(seconds: 30));
      repo.onGetVoice = (id) async => voice(id, 'queued');
      watch('v1');
      await until(() => container.read(voiceNoteProvider('v1')).note != null);
      // other voice notes are ignored
      rt.emitVoice(voiceJson('other', 'done', transcript: 'x'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(
        container.read(voiceNoteProvider('v1')).note!.status,
        VoiceStatus.queued,
      );
      rt.emitVoice(voiceJson('v1', 'done', transcript: 'از وب‌سوکت'));
      await until(
        () =>
            container.read(voiceNoteProvider('v1')).note?.status ==
            VoiceStatus.done,
      );
      expect(
        container.read(voiceNoteProvider('v1')).note!.transcript,
        'از وب‌سوکت',
      );
    },
  );

  test('a stale pending poll cannot undo a realtime done', () async {
    final gate = Completer<VoiceNote>();
    var first = true;
    repo.onGetVoice = (id) {
      if (first) {
        first = false;
        return gate.future; // slow poll, answers "processing" later
      }
      return Future.value(voice(id, 'processing'));
    };
    watch('v1');
    await Future<void>.delayed(const Duration(milliseconds: 5));
    rt.emitVoice(voiceJson('v1', 'done', transcript: 't'));
    await until(
      () =>
          container.read(voiceNoteProvider('v1')).note?.status ==
          VoiceStatus.done,
    );
    gate.complete(voice('v1', 'processing'));
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(
      container.read(voiceNoteProvider('v1')).note!.status,
      VoiceStatus.done,
    );
  });

  test('after the timeout polling stops and `slow` is set', () async {
    container.dispose();
    container = make(timeout: const Duration(milliseconds: 100));
    repo.onGetVoice = (id) async => voice(id, 'processing');
    watch('v1');
    await until(() => container.read(voiceNoteProvider('v1')).slow);
    final calls = repo.getVoiceCalls;
    expect(calls, greaterThanOrEqualTo(2));
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(repo.getVoiceCalls, calls);
    // a late realtime event still completes it and clears `slow`
    rt.emitVoice(voiceJson('v1', 'done', transcript: 'دیر رسید'));
    await until(() => !container.read(voiceNoteProvider('v1')).slow);
    expect(
      container.read(voiceNoteProvider('v1')).note!.status,
      VoiceStatus.done,
    );
  });

  test('transient poll errors keep polling', () async {
    var n = 0;
    repo.onGetVoice = (id) async {
      n++;
      if (n == 1) return voice(id, 'queued');
      if (n == 2) throw const ApiException.network();
      return voice(id, 'done', transcript: 'ok');
    };
    watch('v1');
    await until(
      () =>
          container.read(voiceNoteProvider('v1')).note?.status ==
          VoiceStatus.done,
    );
    expect(container.read(voiceNoteProvider('v1')).error, isNull);
  });

  test('404 sets the error and stops', () async {
    repo.onGetVoice = (id) async => throw const ApiException(
      status: 404,
      code: ErrorCode.notFound,
      message: 'nf',
    );
    watch('v1');
    await until(() => container.read(voiceNoteProvider('v1')).error != null);
    final s = container.read(voiceNoteProvider('v1'));
    expect(s.note, isNull);
    expect(s.loading, isFalse);
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(repo.getVoiceCalls, 1);
  });

  test('retry() restarts polling after failed', () async {
    var phase = 0; // 0 failed, 1 queued after retry, 2 done
    repo.onGetVoice = (id) async => switch (phase) {
      0 => voice(id, 'failed', error: 'stt_unavailable'),
      1 => voice(id, 'processing'),
      _ => voice(id, 'done', transcript: 'پس از تلاش'),
    };
    repo.onRetry = (id) async {
      phase = 1;
      Timer(const Duration(milliseconds: 50), () => phase = 2);
      return voice(id, 'queued');
    };
    watch('v1');
    await until(
      () =>
          container.read(voiceNoteProvider('v1')).note?.status ==
          VoiceStatus.failed,
    );
    await container.read(voiceNoteProvider('v1').notifier).retry();
    expect(
      container.read(voiceNoteProvider('v1')).note!.status,
      VoiceStatus.queued,
    );
    await until(
      () =>
          container.read(voiceNoteProvider('v1')).note?.status ==
          VoiceStatus.done,
    );
  });
}
