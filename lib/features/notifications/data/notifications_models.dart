// Wire models of the notifications part of the contract (`Notification`,
// `NotificationPrefs`, `NotificationUnreadCount`, `VapidKey`,
// `PushSubscription*`). Named `AppNotification` to avoid Flutter's
// `Notification` widget class.
import 'package:json_annotation/json_annotation.dart';

part 'notifications_models.g.dart';

/// `Notification.type` / `NotificationPrefs.events` items.
@JsonEnum()
enum NotificationType {
  mention,
  assigned,
  @JsonValue('status_changed')
  statusChanged,
  comment,
  @JsonValue('bug_reported')
  bugReported,
  handover,
  digest,
  @JsonValue('voice_failed')
  voiceFailed,
  // Not in the contract: a type the server adds later must not break parsing.
  unknown,
}

/// `Notification.target.kind`.
@JsonEnum()
enum NotificationTargetKind {
  message,
  @JsonValue('work_item')
  workItem,
  project,
  space,
  unknown,
}

/// `Notification.target`.
@JsonSerializable()
class NotificationTarget {
  const NotificationTarget({this.kind, this.id});

  factory NotificationTarget.fromJson(Map<String, dynamic> json) =>
      _$NotificationTargetFromJson(json);

  @JsonKey(unknownEnumValue: NotificationTargetKind.unknown)
  final NotificationTargetKind? kind;
  final String? id;

  Map<String, dynamic> toJson() => _$NotificationTargetToJson(this);
}

/// `components.schemas.Notification`.
@JsonSerializable(fieldRename: FieldRename.snake)
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.read,
    required this.createdAt,
    this.body,
    this.spaceId,
    this.target,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      _$AppNotificationFromJson(json);

  final String id;
  @JsonKey(unknownEnumValue: NotificationType.unknown)
  final NotificationType type;
  final String title;
  final String? body;
  final String? spaceId;
  final NotificationTarget? target;
  final bool read;
  final DateTime createdAt;

  AppNotification copyWith({bool? read}) => AppNotification(
    id: id,
    type: type,
    title: title,
    read: read ?? this.read,
    createdAt: createdAt,
    body: body,
    spaceId: spaceId,
    target: target,
  );

  Map<String, dynamic> toJson() => _$AppNotificationToJson(this);
}

/// Event names of `NotificationPrefs.events` (wire values, in display order).
const notificationEventTypes = <String>[
  'mention',
  'assigned',
  'status_changed',
  'comment',
  'bug_reported',
  'handover',
  'digest',
  'voice_failed',
];

/// `components.schemas.NotificationPrefs`. Missing fields read as: in-app on,
/// email / web push off, every event enabled.
@JsonSerializable(fieldRename: FieldRename.snake)
class NotificationPrefs {
  const NotificationPrefs({
    this.inApp = true,
    this.email = false,
    this.webPush = false,
    this.events = notificationEventTypes,
  });

  factory NotificationPrefs.fromJson(Map<String, dynamic> json) =>
      _$NotificationPrefsFromJson(json);

  @JsonKey(defaultValue: true)
  final bool inApp;
  @JsonKey(defaultValue: false)
  final bool email;
  @JsonKey(defaultValue: false)
  final bool webPush;
  @JsonKey(defaultValue: notificationEventTypes)
  final List<String> events;

  NotificationPrefs copyWith({
    bool? inApp,
    bool? email,
    bool? webPush,
    List<String>? events,
  }) => NotificationPrefs(
    inApp: inApp ?? this.inApp,
    email: email ?? this.email,
    webPush: webPush ?? this.webPush,
    events: events ?? this.events,
  );

  Map<String, dynamic> toJson() => _$NotificationPrefsToJson(this);
}

/// `components.schemas.PushSubscription` (`POST /v1/push/subscriptions`).
@JsonSerializable(
  fieldRename: FieldRename.snake,
  includeIfNull: false,
  explicitToJson: true,
)
class PushSubscriptionIn {
  const PushSubscriptionIn({
    required this.endpoint,
    required this.keys,
    this.userAgent,
  });

  factory PushSubscriptionIn.fromJson(Map<String, dynamic> json) =>
      _$PushSubscriptionInFromJson(json);

  final String endpoint;
  final PushKeys keys;
  final String? userAgent;

  Map<String, dynamic> toJson() => _$PushSubscriptionInToJson(this);
}

/// `PushSubscription.keys`.
@JsonSerializable()
class PushKeys {
  const PushKeys({required this.p256dh, required this.auth});

  factory PushKeys.fromJson(Map<String, dynamic> json) =>
      _$PushKeysFromJson(json);

  final String p256dh;
  final String auth;

  Map<String, dynamic> toJson() => _$PushKeysToJson(this);
}
