import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../api/api_client.dart';
import '../../../api/api_exception.dart';
import '../../../api/endpoints.dart';
import '../../../api/models.dart';
import 'media_models.dart';

/// Limits from the contract (`/v1/uploads`, `/v1/voice`).
abstract final class MediaLimits {
  static const maxFileBytes = 10 * 1024 * 1024;
  static const maxFiles = 10;
  static const maxVoiceDuration = Duration(minutes: 5);

  /// What the backend sniffer (`app/media/detect.py`) accepts: image
  /// jpeg/png/webp/gif, video mp4/webm, audio m4a/aac/mp3/ogg(opus)/webm/wav.
  /// HEIC/HEIF/AVIF and MOV are rejected by the server.
  static const allowedExtensions = <String>{
    'jpg',
    'jpeg',
    'png',
    'webp',
    'gif',
    'mp4',
    'webm',
    'm4a',
    'aac',
    'mp3',
    'ogg',
    'opus',
    'wav',
  };

  /// False only for a file whose extension is known and not allowed (files
  /// without an extension pass: the server sniffs the content).
  static bool isAllowedName(String filename) {
    final i = filename.lastIndexOf('.');
    if (i < 0 || i == filename.length - 1) return true;
    return allowedExtensions.contains(filename.substring(i + 1).toLowerCase());
  }
}

/// Raised before any request for a file type the server does not accept.
class UnsupportedFileTypeException implements Exception {
  const UnsupportedFileTypeException(this.filename);
  final String filename;
  @override
  String toString() => 'UnsupportedFileTypeException($filename)';
}

/// Raised before any request when a file is over [MediaLimits.maxFileBytes].
class FileTooLargeException implements Exception {
  const FileTooLargeException(this.sizeBytes);
  final int sizeBytes;
  @override
  String toString() => 'FileTooLargeException($sizeBytes bytes)';
}

/// The caller cancelled an upload through [UploadCancel].
class UploadCancelledException implements Exception {
  const UploadCancelledException();
  @override
  String toString() => 'UploadCancelledException';
}

/// Cancels one upload. Keeps dio out of the UI layer.
class UploadCancel {
  final CancelToken _token = CancelToken();
  bool get isCancelled => _token.isCancelled;
  void cancel() {
    if (!_token.isCancelled) _token.cancel('cancelled');
  }
}

typedef UploadProgress = void Function(int sent, int total);

/// A file to upload. The size is known up front so the 10 MB check can run
/// before the bytes are read into memory ([UploadFile.lazy]).
class UploadFile {
  UploadFile.bytes(this.filename, Uint8List data, {this.contentType})
    : size = data.length,
      _reader = (() async => data);

  UploadFile.lazy(
    this.filename,
    this.size,
    Future<Uint8List> Function() reader, {
    this.contentType,
  }) : _reader = reader;

  final String filename;
  final int size;

  /// Optional MIME type; the server sniffs content and does not trust it.
  final String? contentType;
  final Future<Uint8List> Function() _reader;

  Future<Uint8List> read() => _reader();
}

/// Uploads, voice notes and auth-checked media URLs.
///
/// ### How a player / image widget loads an auth-checked file
/// `GET /v1/attachments/{id}` streams the bytes behind `Authorization`, or
/// (`?redirect=false`) returns JSON `{url, expires_at}` with a short-lived
/// signed URL. An `<audio>`/`<img>` element (web) or a native player
/// (Android) cannot add an `Authorization` header, and the access token must
/// never be put in a URL. So we ALWAYS call the endpoint with
/// `redirect=false` through the authenticated [ApiClient] and hand the signed
/// `url` to `just_audio` / `Image.network`. The same code path serves Android
/// and web; the signature (not the token) is what is in the URL. The URL is
/// cached until shortly before `expires_at`.
///
/// `VoiceNote.audio_url` is documented as "auth-checked URL (same rules as
/// attachments)", so [signedUrlFor] applies the same `redirect=false` call to
/// it.
class MediaRepository {
  MediaRepository({required this._api, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final ApiClient _api;
  final DateTime Function() _now;
  final _urlCache = <String, AttachmentUrl>{};

  static const _urlMargin = Duration(seconds: 30);

  // ---- uploads -----------------------------------------------------------

  /// `POST /v1/uploads` (multipart `file`). Throws [FileTooLargeException]
  /// (before reading the file), [UploadCancelledException] or [ApiException].
  Future<Attachment> uploadAttachment(
    UploadFile file, {
    UploadProgress? onProgress,
    UploadCancel? cancel,
  }) async {
    if (!MediaLimits.isAllowedName(file.filename)) {
      throw UnsupportedFileTypeException(file.filename);
    }
    final json = await _postForm(
      Endpoints.uploadAttachment,
      file,
      fields: const {},
      onProgress: onProgress,
      cancel: cancel,
    );
    return guardParse(() => Attachment.fromJson(json));
  }

  /// `POST /v1/voice` (202). Throws like [uploadAttachment]; the server
  /// answers `voice_too_long` ([ErrorCode.voiceTooLong]) over 5 minutes.
  Future<VoiceNote> uploadVoice(
    UploadFile file, {
    VoiceContext? context,
    UploadProgress? onProgress,
    UploadCancel? cancel,
  }) async {
    final json = await _postForm(
      Endpoints.uploadVoice,
      file,
      fields: {if (context != null) 'context': context.name},
      onProgress: onProgress,
      cancel: cancel,
    );
    return guardParse(() => VoiceNote.fromJson(json));
  }

  Future<VoiceNote> getVoice(String id) => _api.sendFor(
    Endpoints.voice,
    VoiceNote.fromJson,
    pathParams: {'voice_id': id},
  );

  /// `POST /v1/voice/{id}/retry`; only the author, only while `failed`.
  Future<VoiceNote> retryVoice(String id) => _api.sendFor(
    Endpoints.retryVoice,
    VoiceNote.fromJson,
    pathParams: {'voice_id': id},
  );

  // ---- downloads ---------------------------------------------------------

  /// Signed short-lived URL of an attachment (see class comment).
  Future<AttachmentUrl> attachmentUrl(String attachmentId) async {
    final cached = _fresh(attachmentId);
    if (cached != null) return cached;
    final url = await _api.sendFor(
      Endpoints.attachment,
      AttachmentUrl.fromJson,
      pathParams: {'attachment_id': attachmentId},
      query: {'redirect': false},
    );
    return _urlCache[attachmentId] = url;
  }

  /// Playable URL for a `VoiceNote.audio_url`.
  ///
  /// The backend returns an absolute, already-signed
  /// `{base}/v1/media/{id}?exp=<unix s>&sig=<hmac>` (GET streams the bytes, no
  /// auth). It may be expired (old message), so for `/v1/media/{id}` (and
  /// `/v1/attachments/{id}`) we take the id and ask
  /// `GET /v1/attachments/{id}?redirect=false` for a fresh one. Any other shape
  /// is used as is only if its `exp` is still valid; otherwise [ApiException].
  /// No request here ever carries the Authorization header to the signed URL.
  Future<AttachmentUrl> signedUrlFor(String audioUrl) async {
    final cached = _fresh(audioUrl);
    if (cached != null) return cached;
    final uri = Uri.parse(audioUrl);
    final m = RegExp(
      r'/v1/(?:media|attachments)/([^/?#]+)/?$',
    ).firstMatch(uri.path);
    if (m != null) {
      final r = await attachmentUrl(Uri.decodeComponent(m[1]!));
      return _urlCache[audioUrl] = r;
    }
    final exp = int.tryParse(uri.queryParameters['exp'] ?? '');
    if (exp != null) {
      final expiresAt = DateTime.fromMillisecondsSinceEpoch(
        exp * 1000,
        isUtc: true,
      );
      if (expiresAt.difference(_now()) > _urlMargin) {
        return _urlCache[audioUrl] = AttachmentUrl(
          url: audioUrl,
          expiresAt: expiresAt,
        );
      }
    }
    throw const ApiException(
      status: null,
      code: ErrorCode.unknown,
      message: 'unrecognised or expired audio url',
    );
  }

  AttachmentUrl? _fresh(String key) {
    final c = _urlCache[key];
    if (c == null) return null;
    if (c.expiresAt.difference(_now()) <= _urlMargin) {
      _urlCache.remove(key);
      return null;
    }
    return c;
  }

  // ---- internals ---------------------------------------------------------

  Future<Map<String, dynamic>> _postForm(
    Endpoint endpoint,
    UploadFile file, {
    required Map<String, String> fields,
    UploadProgress? onProgress,
    UploadCancel? cancel,
  }) async {
    if (file.size > MediaLimits.maxFileBytes) {
      throw FileTooLargeException(file.size);
    }
    final bytes = await file.read();
    if (bytes.length > MediaLimits.maxFileBytes) {
      throw FileTooLargeException(bytes.length);
    }

    Future<Map<String, dynamic>> attempt() async {
      // A FormData can be finalized only once, so each attempt builds its own.
      final form = FormData.fromMap({
        ...fields,
        'file': MultipartFile.fromBytes(
          bytes,
          filename: file.filename,
          contentType: file.contentType == null
              ? null
              : DioMediaType.parse(file.contentType!),
        ),
      });
      try {
        final r = await _api.dio.request<dynamic>(
          endpoint.resolve(),
          data: form,
          options: Options(
            method: endpoint.method,
            contentType: Headers.multipartFormDataContentType,
            extra: {kRequiresAuthExtra: endpoint.requiresAuth},
          ),
          cancelToken: cancel?._token,
          onSendProgress: onProgress,
        );
        final body = r.data;
        if (body is Map<String, dynamic>) return body;
        throw ApiException(
          status: r.statusCode,
          code: ErrorCode.unknown,
          message: 'unexpected response body',
        );
      } on DioException catch (e) {
        if (CancelToken.isCancel(e)) throw const UploadCancelledException();
        throw ApiException.fromDio(e);
      }
    }

    try {
      return await attempt();
    } on ApiException catch (e) {
      // The auth interceptor refreshes the token on 401 and replays the SAME
      // request object; a multipart body cannot be replayed (StateError ->
      // ApiException.network('StateError')), so redo it once with a new body
      // (the token is fresh by then).
      final replayFailed = e.isNetwork && e.message == 'StateError';
      if ((e.status == 401 || replayFailed) &&
          !(cancel?.isCancelled ?? false)) {
        return attempt();
      }
      rethrow;
    }
  }
}
