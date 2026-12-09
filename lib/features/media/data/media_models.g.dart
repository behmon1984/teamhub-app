// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Attachment _$AttachmentFromJson(Map<String, dynamic> json) => Attachment(
  id: json['id'] as String,
  filename: json['filename'] as String,
  contentType: json['content_type'] as String,
  sizeBytes: (json['size_bytes'] as num).toInt(),
  kind: $enumDecode(_$AttachmentKindEnumMap, json['kind']),
  width: (json['width'] as num?)?.toInt(),
  height: (json['height'] as num?)?.toInt(),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$AttachmentToJson(Attachment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'filename': instance.filename,
      'content_type': instance.contentType,
      'size_bytes': instance.sizeBytes,
      'kind': _$AttachmentKindEnumMap[instance.kind]!,
      'width': instance.width,
      'height': instance.height,
      'created_at': instance.createdAt?.toIso8601String(),
    };

const _$AttachmentKindEnumMap = {
  AttachmentKind.image: 'image',
  AttachmentKind.video: 'video',
  AttachmentKind.audio: 'audio',
};

AttachmentUrl _$AttachmentUrlFromJson(Map<String, dynamic> json) =>
    AttachmentUrl(
      url: json['url'] as String,
      expiresAt: DateTime.parse(json['expires_at'] as String),
    );

Map<String, dynamic> _$AttachmentUrlToJson(AttachmentUrl instance) =>
    <String, dynamic>{
      'url': instance.url,
      'expires_at': instance.expiresAt.toIso8601String(),
    };

VoiceNote _$VoiceNoteFromJson(Map<String, dynamic> json) => VoiceNote(
  id: json['id'] as String,
  status: $enumDecode(_$VoiceStatusEnumMap, json['status']),
  createdAt: DateTime.parse(json['created_at'] as String),
  transcript: json['transcript'] as String?,
  language: json['language'] as String?,
  durationSeconds: (json['duration_seconds'] as num?)?.toDouble(),
  audioUrl: json['audio_url'] as String?,
  error: json['error'] as String?,
);

Map<String, dynamic> _$VoiceNoteToJson(VoiceNote instance) => <String, dynamic>{
  'id': instance.id,
  'status': _$VoiceStatusEnumMap[instance.status]!,
  'transcript': instance.transcript,
  'language': instance.language,
  'duration_seconds': instance.durationSeconds,
  'audio_url': instance.audioUrl,
  'error': instance.error,
  'created_at': instance.createdAt.toIso8601String(),
};

const _$VoiceStatusEnumMap = {
  VoiceStatus.queued: 'queued',
  VoiceStatus.processing: 'processing',
  VoiceStatus.done: 'done',
  VoiceStatus.failed: 'failed',
};
