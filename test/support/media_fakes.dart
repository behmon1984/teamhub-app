import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/api/api_client.dart';
import 'package:teamhub_app/api/realtime/realtime_client.dart';
import 'package:teamhub_app/features/auth/data/auth_providers.dart';
import 'package:teamhub_app/features/media/data/media_models.dart';
import 'package:teamhub_app/features/media/data/media_providers.dart';
import 'package:teamhub_app/features/media/data/media_repository.dart';
import 'package:teamhub_app/features/media/data/media_services.dart';
import 'package:teamhub_app/ui/theme.dart';

Map<String, dynamic> voiceJson(
  String id,
  String status, {
  String? transcript,
  String? error,
  double? duration = 24,
  String? audioUrl = 'https://api.test/v1/attachments/aud-1',
}) => {
  'id': id,
  'status': status,
  'transcript': ?transcript,
  'error': ?error,
  'duration_seconds': ?duration,
  'audio_url': ?audioUrl,
  'created_at': '2030-01-01T00:00:00Z',
};

VoiceNote voice(
  String id,
  String status, {
  String? transcript,
  String? error,
}) => VoiceNote.fromJson(
  voiceJson(id, status, transcript: transcript, error: error),
);

Map<String, dynamic> attachmentJson(String id, {String kind = 'image'}) => {
  'id': id,
  'filename': 'shot.png',
  'content_type': 'image/png',
  'size_bytes': 1234,
  'kind': kind,
  'created_at': '2030-01-01T00:00:00Z',
};

/// Only `events` is used by the media code.
class FakeRealtime extends Fake implements RealtimeClient {
  final controller = StreamController<RealtimeEvent>.broadcast();

  @override
  Stream<RealtimeEvent> get events => controller.stream;

  void emitVoice(Map<String, dynamic> data) => controller.add(
    RealtimeEvent(
      type: 'voice.updated',
      id: 'e-${data['id']}-${data['status']}',
      ts: DateTime.utc(2030),
      data: data,
    ),
  );
}

/// Repository whose calls are closures; nothing touches the network.
class FakeMediaRepository extends MediaRepository {
  FakeMediaRepository() : super(api: ApiClient(baseUrl: 'https://api.test'));

  Future<VoiceNote> Function(String id) onGetVoice = (id) async =>
      voice(id, 'queued');
  Future<VoiceNote> Function(String id) onRetry = (id) async =>
      voice(id, 'queued');
  Future<VoiceNote> Function(UploadFile f, VoiceContext? c) onUploadVoice =
      (f, c) async => voice('v-new', 'queued');
  Future<Attachment> Function(UploadFile f, UploadProgress? p, UploadCancel? c)
  onUploadAttachment = (f, p, c) async =>
      Attachment.fromJson(attachmentJson('a-1', kind: 'video'));
  Future<AttachmentUrl> Function(String url) onSignedUrl = (url) async =>
      AttachmentUrl(
        url: 'https://files.test/signed',
        expiresAt: DateTime.utc(2099),
      );

  int getVoiceCalls = 0;
  VoiceContext? lastVoiceContext;

  @override
  Future<VoiceNote> getVoice(String id) {
    getVoiceCalls++;
    return onGetVoice(id);
  }

  @override
  Future<VoiceNote> retryVoice(String id) => onRetry(id);

  @override
  Future<VoiceNote> uploadVoice(
    UploadFile file, {
    VoiceContext? context,
    UploadProgress? onProgress,
    UploadCancel? cancel,
  }) {
    lastVoiceContext = context;
    return onUploadVoice(file, context);
  }

  @override
  Future<Attachment> uploadAttachment(
    UploadFile file, {
    UploadProgress? onProgress,
    UploadCancel? cancel,
  }) => onUploadAttachment(file, onProgress, cancel);

  @override
  Future<AttachmentUrl> signedUrlFor(String audioUrl) => onSignedUrl(audioUrl);

  @override
  Future<AttachmentUrl> attachmentUrl(String attachmentId) =>
      onSignedUrl(attachmentId);
}

class FakeRecorder implements RecorderService {
  bool permission = true;
  bool grantOnRequest = true;
  int permissionRequests = 0;
  int started = 0;
  int cancelled = 0;
  int disposed = 0;
  RecordedAudio? result = RecordedAudio(
    bytes: Uint8List.fromList([1, 2, 3]),
    filename: 'voice.m4a',
    contentType: 'audio/mp4',
  );

  @override
  Future<bool> hasPermission({required bool request}) async {
    if (permission) return true;
    if (!request) return false;
    permissionRequests++;
    permission = grantOnRequest;
    return grantOnRequest;
  }

  @override
  Future<void> start() async => started++;

  @override
  Future<RecordedAudio?> stop() async => result;

  @override
  Future<void> cancel() async => cancelled++;

  @override
  Future<void> dispose() async => disposed++;
}

class FakePlayer implements AudioPlayerHandle {
  final playingCtrl = StreamController<bool>.broadcast();
  final posCtrl = StreamController<Duration>.broadcast();
  final loaded = <String>[];
  int plays = 0;
  int pauses = 0;
  Object? loadError;

  @override
  Future<Duration?> load(String url) async {
    if (loadError != null) throw loadError!;
    loaded.add(url);
    return const Duration(seconds: 24);
  }

  @override
  Future<void> play() async {
    plays++;
    playingCtrl.add(true);
  }

  @override
  Future<void> pause() async {
    pauses++;
    playingCtrl.add(false);
  }

  @override
  Future<void> seek(Duration position) async {}

  @override
  Stream<bool> get playing => playingCtrl.stream;
  @override
  Stream<Duration> get position => posCtrl.stream;
  @override
  Future<void> dispose() async {}
}

class FakeFilePicker implements FilePickerService {
  FakeFilePicker(this.files);
  List<UploadFile> files;
  PickKind? lastKind;
  int? lastMax;

  @override
  Future<List<UploadFile>> pick(PickKind kind, {required int max}) async {
    lastKind = kind;
    lastMax = max;
    return files.take(max).toList();
  }
}

/// A themed RTL app around [child] with the media providers faked.
Widget mediaApp(
  Widget child, {
  FakeMediaRepository? repo,
  FakeRealtime? realtime,
  FakeRecorder? recorder,
  FakePlayer? player,
  FakeFilePicker? picker,
  VoicePolling polling = const VoicePolling(
    interval: Duration(milliseconds: 20),
    timeout: Duration(milliseconds: 200),
  ),
  Brightness brightness = Brightness.light,
}) {
  return ProviderScope(
    overrides: [
      mediaRepositoryProvider.overrideWithValue(repo ?? FakeMediaRepository()),
      realtimeClientProvider.overrideWithValue(realtime ?? FakeRealtime()),
      voicePollingProvider.overrideWithValue(polling),
      if (recorder != null)
        recorderFactoryProvider.overrideWithValue(() => recorder),
      if (player != null)
        audioPlayerFactoryProvider.overrideWithValue(() => player),
      if (picker != null) filePickerServiceProvider.overrideWithValue(picker),
    ],
    child: MaterialApp(
      theme: brightness == Brightness.light ? AppTheme.light : AppTheme.dark,
      locale: const Locale('fa', 'IR'),
      builder: (context, c) =>
          Directionality(textDirection: TextDirection.rtl, child: c!),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}
