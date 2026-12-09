import 'dart:async';
import 'dart:io' show Directory, File;
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:record/record.dart';

import 'media_repository.dart';

// Package choice (all three support Android AND web):
// - `record` (^7): records to AAC-LC/m4a on Android and, on web, to
//   opus/webm (Chrome, Firefox) or AAC/mp4 (Safari) through MediaRecorder;
//   it also does the Android runtime permission request itself.
// - `just_audio`: plays a URL on Android (ExoPlayer) and web (<audio>);
//   unlike `audioplayers` it exposes position/duration/state streams that the
//   tile needs and handles seeking on web.
// - `file_picker`: one API for image/video/audio/any file on Android + web
//   (no `dart:io` paths needed, bytes are read on demand).

// ===========================================================================
// Recording
// ===========================================================================

/// A finished recording, ready for `POST /v1/voice`.
class RecordedAudio {
  const RecordedAudio({
    required this.bytes,
    required this.filename,
    required this.contentType,
  });
  final Uint8List bytes;
  final String filename;
  final String contentType;

  UploadFile toUploadFile() =>
      UploadFile.bytes(filename, bytes, contentType: contentType);
}

abstract class RecorderService {
  /// Whether the microphone is usable; with [request] true the OS/browser
  /// permission prompt is shown when it has not been decided yet.
  Future<bool> hasPermission({required bool request});
  Future<void> start();

  /// Stops and returns the audio (null if nothing was recorded).
  Future<RecordedAudio?> stop();

  /// Stops and throws the recording away.
  Future<void> cancel();
  Future<void> dispose();
}

final recorderFactoryProvider = Provider<RecorderService Function()>(
  (ref) => RecordPackageRecorder.new, // overridden in widget tests with a fake
);

/// Formats the server accepts for audio: ogg, opus, m4a, webm, wav
/// (`/v1/uploads` description). Android: AAC-LC in m4a. Web: opus in webm when
/// the browser can (Chrome, Firefox), else AAC (Safari, mp4/m4a), else wav.
class RecordPackageRecorder implements RecorderService {
  RecordPackageRecorder([AudioRecorder? recorder])
    : _rec = recorder ?? AudioRecorder();

  final AudioRecorder _rec;
  String _ext = 'm4a';
  String _mime = 'audio/mp4';

  @override
  Future<bool> hasPermission({required bool request}) =>
      _rec.hasPermission(request: request);

  @override
  Future<void> start() async {
    var encoder = AudioEncoder.aacLc;
    if (kIsWeb) {
      if (await _rec.isEncoderSupported(AudioEncoder.opus)) {
        encoder = AudioEncoder.opus;
      } else if (!await _rec.isEncoderSupported(AudioEncoder.aacLc)) {
        encoder = AudioEncoder.wav;
      }
    }
    if (encoder == AudioEncoder.opus) {
      _ext = 'webm';
      _mime = 'audio/webm';
    } else if (encoder == AudioEncoder.wav) {
      _ext = 'wav';
      _mime = 'audio/wav';
    } else {
      _ext = 'm4a';
      _mime = 'audio/mp4';
    }
    // Speech: mono, 16 kHz is plenty for STT and keeps 5 min far below 10 MB
    // (wav fallback: 5 min * 32 KB/s = 9.6 MB, still under the limit).
    final config = RecordConfig(
      encoder: encoder,
      numChannels: 1,
      sampleRate: 16000,
      bitRate: 48000,
      noiseSuppress: true,
      echoCancel: true,
    );
    // On web the path is ignored (the result is a blob: URL).
    final path = kIsWeb
        ? 'voice'
        : '${Directory.systemTemp.path}/voice_${DateTime.now().microsecondsSinceEpoch}.$_ext';
    await _rec.start(config, path: path);
  }

  @override
  Future<RecordedAudio?> stop() async {
    final path = await _rec.stop();
    if (path == null) return null;
    final Uint8List bytes;
    if (kIsWeb) {
      final r = await Dio().get<List<int>>(
        path, // blob: URL held in memory by the browser
        options: Options(responseType: ResponseType.bytes),
      );
      bytes = Uint8List.fromList(r.data ?? const []);
    } else {
      final f = File(path);
      bytes = await f.readAsBytes();
      try {
        await f.delete();
      } on Object {
        // temp file; the OS cleans the cache dir
      }
    }
    if (bytes.isEmpty) return null;
    return RecordedAudio(
      bytes: bytes,
      filename: 'voice.$_ext',
      contentType: _mime,
    );
  }

  @override
  Future<void> cancel() => _rec.cancel();

  @override
  Future<void> dispose() => _rec.dispose();
}

// ===========================================================================
// Playback
// ===========================================================================

abstract class AudioPlayerHandle {
  /// Loads [url] (a signed URL); returns the duration when known.
  Future<Duration?> load(String url);
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);

  /// true while audio is actually playing (false when paused or finished).
  Stream<bool> get playing;
  Stream<Duration> get position;
  Future<void> dispose();
}

final audioPlayerFactoryProvider = Provider<AudioPlayerHandle Function()>(
  (ref) => JustAudioHandle.new,
);

class JustAudioHandle implements AudioPlayerHandle {
  JustAudioHandle() : _p = AudioPlayer();
  final AudioPlayer _p;

  @override
  Future<Duration?> load(String url) => _p.setUrl(url);

  @override
  Future<void> play() async {
    if (_p.processingState == ProcessingState.completed) {
      await _p.seek(Duration.zero);
    }
    // play() completes when playback ends; do not await it.
    unawaited(_p.play());
  }

  @override
  Future<void> pause() => _p.pause();

  @override
  Future<void> seek(Duration position) => _p.seek(position);

  @override
  Stream<bool> get playing => _p.playerStateStream
      .map((s) => s.playing && s.processingState != ProcessingState.completed)
      .distinct();

  @override
  Stream<Duration> get position => _p.positionStream;

  @override
  Future<void> dispose() => _p.dispose();
}

// ===========================================================================
// File picking
// ===========================================================================

enum PickKind { image, video, audio, file }

abstract class FilePickerService {
  /// Returns at most [max] files (empty when cancelled). Files are NOT
  /// size-filtered here: the repository rejects > 10 MB with a clear message.
  Future<List<UploadFile>> pick(PickKind kind, {required int max});
}

final filePickerServiceProvider = Provider<FilePickerService>(
  (ref) => const PlatformFilePicker(),
);

class PlatformFilePicker implements FilePickerService {
  const PlatformFilePicker();

  @override
  Future<List<UploadFile>> pick(PickKind kind, {required int max}) async {
    final files = await FilePicker.pickFiles(
      type: switch (kind) {
        PickKind.image => FileType.image,
        PickKind.video => FileType.video,
        PickKind.audio => FileType.audio,
        PickKind.file => FileType.custom,
      },
      // "File": only what POST /v1/uploads accepts (image/video/audio).
      allowedExtensions: kind == PickKind.file
          ? MediaLimits.allowedExtensions.toList()
          : null,
    );
    final out = <UploadFile>[];
    for (final f in files.take(max)) {
      final size = f.lengthSync() ?? await f.length() ?? 0;
      out.add(
        UploadFile.lazy(
          f.name,
          size,
          f.readAsBytes,
          contentType: guessContentType(f.name),
        ),
      );
    }
    return out;
  }
}

const _mimeByExt = {
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'png': 'image/png',
  'webp': 'image/webp',
  'gif': 'image/gif',
  'mp4': 'video/mp4',
  'ogg': 'audio/ogg',
  'opus': 'audio/opus',
  'm4a': 'audio/mp4',
  'aac': 'audio/aac',
  'mp3': 'audio/mpeg',
  'webm': 'audio/webm',
  'wav': 'audio/wav',
};

/// Best-effort MIME from the extension (the server sniffs content anyway).
String? guessContentType(String filename) {
  final i = filename.lastIndexOf('.');
  if (i < 0) return null;
  return _mimeByExt[filename.substring(i + 1).toLowerCase()];
}
