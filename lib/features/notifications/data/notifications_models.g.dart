// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notifications_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationTarget _$NotificationTargetFromJson(Map<String, dynamic> json) =>
    NotificationTarget(
      kind: $enumDecodeNullable(
        _$NotificationTargetKindEnumMap,
        json['kind'],
        unknownValue: NotificationTargetKind.unknown,
      ),
      id: json['id'] as String?,
    );

Map<String, dynamic> _$NotificationTargetToJson(NotificationTarget instance) =>
    <String, dynamic>{
      'kind': _$NotificationTargetKindEnumMap[instance.kind],
      'id': instance.id,
    };

const _$NotificationTargetKindEnumMap = {
  NotificationTargetKind.message: 'message',
  NotificationTargetKind.workItem: 'work_item',
  NotificationTargetKind.project: 'project',
  NotificationTargetKind.space: 'space',
  NotificationTargetKind.unknown: 'unknown',
};

AppNotification _$AppNotificationFromJson(Map<String, dynamic> json) =>
    AppNotification(
      id: json['id'] as String,
      type: $enumDecode(
        _$NotificationTypeEnumMap,
        json['type'],
        unknownValue: NotificationType.unknown,
      ),
      title: json['title'] as String,
      read: json['read'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      body: json['body'] as String?,
      spaceId: json['space_id'] as String?,
      target: json['target'] == null
          ? null
          : NotificationTarget.fromJson(json['target'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AppNotificationToJson(AppNotification instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$NotificationTypeEnumMap[instance.type]!,
      'title': instance.title,
      'body': instance.body,
      'space_id': instance.spaceId,
      'target': instance.target,
      'read': instance.read,
      'created_at': instance.createdAt.toIso8601String(),
    };

const _$NotificationTypeEnumMap = {
  NotificationType.mention: 'mention',
  NotificationType.assigned: 'assigned',
  NotificationType.statusChanged: 'status_changed',
  NotificationType.comment: 'comment',
  NotificationType.bugReported: 'bug_reported',
  NotificationType.handover: 'handover',
  NotificationType.digest: 'digest',
  NotificationType.voiceFailed: 'voice_failed',
  NotificationType.unknown: 'unknown',
};

NotificationPrefs _$NotificationPrefsFromJson(Map<String, dynamic> json) =>
    NotificationPrefs(
      inApp: json['in_app'] as bool? ?? true,
      email: json['email'] as bool? ?? false,
      webPush: json['web_push'] as bool? ?? false,
      events:
          (json['events'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [
            'mention',
            'assigned',
            'status_changed',
            'comment',
            'bug_reported',
            'handover',
            'digest',
            'voice_failed',
          ],
    );

Map<String, dynamic> _$NotificationPrefsToJson(NotificationPrefs instance) =>
    <String, dynamic>{
      'in_app': instance.inApp,
      'email': instance.email,
      'web_push': instance.webPush,
      'events': instance.events,
    };

PushSubscriptionIn _$PushSubscriptionInFromJson(Map<String, dynamic> json) =>
    PushSubscriptionIn(
      endpoint: json['endpoint'] as String,
      keys: PushKeys.fromJson(json['keys'] as Map<String, dynamic>),
      userAgent: json['user_agent'] as String?,
    );

Map<String, dynamic> _$PushSubscriptionInToJson(PushSubscriptionIn instance) =>
    <String, dynamic>{
      'endpoint': instance.endpoint,
      'keys': instance.keys.toJson(),
      'user_agent': ?instance.userAgent,
    };

PushKeys _$PushKeysFromJson(Map<String, dynamic> json) =>
    PushKeys(p256dh: json['p256dh'] as String, auth: json['auth'] as String);

Map<String, dynamic> _$PushKeysToJson(PushKeys instance) => <String, dynamic>{
  'p256dh': instance.p256dh,
  'auth': instance.auth,
};
