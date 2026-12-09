// Wire models of the media part of the contract (`Attachment`, `AttachmentUrl`,
// `VoiceNote`). Field names on the wire are exactly the contract's.
import 'package:json_annotation/json_annotation.dart';

part 'media_models.g.dart';

enum AttachmentKind { image, video, audio }

/// `Attachment` (response of `POST /v1/uploads`).
@JsonSerializable(fieldRename: FieldRename.snake)
class Attachment {
  const Attachment({
    required this.id,
    required this.filename,
    required this.contentType,
    required this.sizeBytes,
    required this.kind,
    this.width,
    this.height,
    this.createdAt,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) =>
      _$AttachmentFromJson(json);

  final String id;
  final String filename;
  final String contentType;
  final int sizeBytes;
  final AttachmentKind kind;
  final int? width;
  final int? height;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => _$AttachmentToJson(this);
}

/// `AttachmentUrl`: `GET /v1/attachments/{id}?redirect=false`.
@JsonSerializable(fieldRename: FieldRename.snake)
class AttachmentUrl {
  const AttachmentUrl({required this.url, required this.expiresAt});

  factory AttachmentUrl.fromJson(Map<String, dynamic> json) =>
      _$AttachmentUrlFromJson(json);

  final String url;
  final DateTime expiresAt;

  Map<String, dynamic> toJson() => _$AttachmentUrlToJson(this);
}

enum VoiceStatus {
  queued,
  processing,
  done,
  failed;

  /// Still being worked on (keep polling).
  bool get isPending => this == queued || this == processing;
}

/// `context` form field of `POST /v1/voice`.
enum VoiceContext { message, bug, handover, note, comment }

/// `VoiceNote`: response of `/v1/voice` and payload of the `voice.updated`
/// realtime event.
@JsonSerializable(fieldRename: FieldRename.snake)
class VoiceNote {
  const VoiceNote({
    required this.id,
    required this.status,
    required this.createdAt,
    this.transcript,
    this.language,
    this.durationSeconds,
    this.audioUrl,
    this.error,
  });

  factory VoiceNote.fromJson(Map<String, dynamic> json) =>
      _$VoiceNoteFromJson(json);

  final String id;
  final VoiceStatus status;
  final String? transcript;
  final String? language;
  final double? durationSeconds;
  final String? audioUrl;

  /// Stable code when `status == failed`: stt_timeout, stt_unavailable,
  /// audio_unreadable, audio_too_large, audio_gone.
  final String? error;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => _$VoiceNoteToJson(this);
}
