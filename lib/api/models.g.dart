// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FieldError _$FieldErrorFromJson(Map<String, dynamic> json) => FieldError(
  field: json['field'] as String,
  message: json['message'] as String,
);

Map<String, dynamic> _$FieldErrorToJson(FieldError instance) =>
    <String, dynamic>{'field': instance.field, 'message': instance.message};

ApiError _$ApiErrorFromJson(Map<String, dynamic> json) => ApiError(
  type: json['type'] as String?,
  title: json['title'] as String?,
  status: (json['status'] as num?)?.toInt(),
  detail: json['detail'] as String?,
  code: $enumDecodeNullable(
    _$ErrorCodeEnumMap,
    json['code'],
    unknownValue: ErrorCode.unknown,
  ),
  requestId: json['request_id'] as String?,
  errors: (json['errors'] as List<dynamic>?)
      ?.map((e) => FieldError.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ApiErrorToJson(ApiError instance) => <String, dynamic>{
  'type': instance.type,
  'title': instance.title,
  'status': instance.status,
  'detail': instance.detail,
  'code': _$ErrorCodeEnumMap[instance.code],
  'request_id': instance.requestId,
  'errors': instance.errors,
};

const _$ErrorCodeEnumMap = {
  ErrorCode.validationError: 'validation_error',
  ErrorCode.unauthenticated: 'unauthenticated',
  ErrorCode.tokenExpired: 'token_expired',
  ErrorCode.tokenReused: 'token_reused',
  ErrorCode.forbiddenRole: 'forbidden_role',
  ErrorCode.notFound: 'not_found',
  ErrorCode.conflict: 'conflict',
  ErrorCode.otpRateLimited: 'otp_rate_limited',
  ErrorCode.otpInvalid: 'otp_invalid',
  ErrorCode.otpExpired: 'otp_expired',
  ErrorCode.rateLimited: 'rate_limited',
  ErrorCode.payloadTooLarge: 'payload_too_large',
  ErrorCode.unsupportedMediaType: 'unsupported_media_type',
  ErrorCode.planeUnavailable: 'plane_unavailable',
  ErrorCode.planeRejected: 'plane_rejected',
  ErrorCode.voiceTooLong: 'voice_too_long',
  ErrorCode.sttUnavailable: 'stt_unavailable',
  ErrorCode.invitationInvalid: 'invitation_invalid',
  ErrorCode.internalError: 'internal_error',
  ErrorCode.authMethodDisabled: 'auth_method_disabled',
  ErrorCode.otpAttemptsExceeded: 'otp_attempts_exceeded',
  ErrorCode.otpProviderUnavailable: 'otp_provider_unavailable',
  ErrorCode.emailChangeNotAllowed: 'email_change_not_allowed',
  ErrorCode.notAuthenticated: 'not_authenticated',
  ErrorCode.invalidToken: 'invalid_token',
  ErrorCode.refreshInvalid: 'refresh_invalid',
  ErrorCode.refreshReused: 'refresh_reused',
  ErrorCode.invalidWorkerToken: 'invalid_worker_token',
  ErrorCode.badRequest: 'bad_request',
  ErrorCode.emptyFile: 'empty_file',
  ErrorCode.methodNotAllowed: 'method_not_allowed',
  ErrorCode.httpError: 'http_error',
  ErrorCode.databaseUnavailable: 'database_unavailable',
  ErrorCode.unknown: 'unknown',
  ErrorCode.network: 'network',
};

NotificationPrefs _$NotificationPrefsFromJson(Map<String, dynamic> json) =>
    NotificationPrefs(
      inApp: json['in_app'] as bool?,
      email: json['email'] as bool?,
      webPush: json['web_push'] as bool?,
      events: (json['events'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$NotificationPrefsToJson(NotificationPrefs instance) =>
    <String, dynamic>{
      'in_app': instance.inApp,
      'email': instance.email,
      'web_push': instance.webPush,
      'events': instance.events,
    };

Me _$MeFromJson(Map<String, dynamic> json) => Me(
  id: json['id'] as String,
  phone: json['phone'] as String?,
  name: json['name'] as String,
  email: json['email'] as String?,
  isSuperadmin: json['is_superadmin'] as bool,
  notificationPrefs: json['notification_prefs'] == null
      ? null
      : NotificationPrefs.fromJson(
          json['notification_prefs'] as Map<String, dynamic>,
        ),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$MeToJson(Me instance) => <String, dynamic>{
  'id': instance.id,
  'phone': instance.phone,
  'name': instance.name,
  'email': instance.email,
  'is_superadmin': instance.isSuperadmin,
  'notification_prefs': instance.notificationPrefs?.toJson(),
  'created_at': instance.createdAt?.toIso8601String(),
};

TokenPair _$TokenPairFromJson(Map<String, dynamic> json) => TokenPair(
  accessToken: json['access_token'] as String,
  tokenType: json['token_type'] as String,
  expiresIn: (json['expires_in'] as num).toInt(),
  refreshToken: json['refresh_token'] as String,
  refreshExpiresAt: DateTime.parse(json['refresh_expires_at'] as String),
  sessionId: json['session_id'] as String,
  user: Me.fromJson(json['user'] as Map<String, dynamic>),
);

Map<String, dynamic> _$TokenPairToJson(TokenPair instance) => <String, dynamic>{
  'access_token': instance.accessToken,
  'token_type': instance.tokenType,
  'expires_in': instance.expiresIn,
  'refresh_token': instance.refreshToken,
  'refresh_expires_at': instance.refreshExpiresAt.toIso8601String(),
  'session_id': instance.sessionId,
  'user': instance.user.toJson(),
};

AuthMethods _$AuthMethodsFromJson(Map<String, dynamic> json) => AuthMethods(
  methods: (json['methods'] as List<dynamic>).map((e) => e as String).toList(),
);

Map<String, dynamic> _$AuthMethodsToJson(AuthMethods instance) =>
    <String, dynamic>{'methods': instance.methods};

OtpSend _$OtpSendFromJson(Map<String, dynamic> json) =>
    OtpSend(phone: json['phone'] as String?, email: json['email'] as String?);

Map<String, dynamic> _$OtpSendToJson(OtpSend instance) => <String, dynamic>{
  'phone': ?instance.phone,
  'email': ?instance.email,
};

OtpSendAccepted _$OtpSendAcceptedFromJson(Map<String, dynamic> json) =>
    OtpSendAccepted(
      retryAfterSeconds: (json['retry_after_seconds'] as num?)?.toInt() ?? 120,
    );

Map<String, dynamic> _$OtpSendAcceptedToJson(OtpSendAccepted instance) =>
    <String, dynamic>{'retry_after_seconds': instance.retryAfterSeconds};

OtpVerify _$OtpVerifyFromJson(Map<String, dynamic> json) => OtpVerify(
  phone: json['phone'] as String?,
  email: json['email'] as String?,
  code: json['code'] as String,
  deviceName: json['device_name'] as String?,
);

Map<String, dynamic> _$OtpVerifyToJson(OtpVerify instance) => <String, dynamic>{
  'phone': ?instance.phone,
  'email': ?instance.email,
  'code': instance.code,
  'device_name': ?instance.deviceName,
};

RefreshRequest _$RefreshRequestFromJson(Map<String, dynamic> json) =>
    RefreshRequest(refreshToken: json['refresh_token'] as String);

Map<String, dynamic> _$RefreshRequestToJson(RefreshRequest instance) =>
    <String, dynamic>{'refresh_token': instance.refreshToken};

DeviceSession _$DeviceSessionFromJson(Map<String, dynamic> json) =>
    DeviceSession(
      id: json['id'] as String,
      deviceName: json['device_name'] as String?,
      userAgent: json['user_agent'] as String?,
      ip: json['ip'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      lastUsedAt: json['last_used_at'] == null
          ? null
          : DateTime.parse(json['last_used_at'] as String),
      current: json['current'] as bool,
    );

Map<String, dynamic> _$DeviceSessionToJson(DeviceSession instance) =>
    <String, dynamic>{
      'id': instance.id,
      'device_name': instance.deviceName,
      'user_agent': instance.userAgent,
      'ip': instance.ip,
      'created_at': instance.createdAt.toIso8601String(),
      'last_used_at': instance.lastUsedAt?.toIso8601String(),
      'current': instance.current,
    };

Invitation _$InvitationFromJson(Map<String, dynamic> json) => Invitation(
  id: json['id'] as String,
  phone: json['phone'] as String?,
  email: json['email'] as String?,
  spaceId: json['space_id'] as String,
  role: json['role'] as String,
  projectIds: (json['project_ids'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  status: json['status'] as String,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$InvitationToJson(Invitation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'phone': instance.phone,
      'email': instance.email,
      'space_id': instance.spaceId,
      'role': instance.role,
      'project_ids': instance.projectIds,
      'status': instance.status,
      'created_at': instance.createdAt?.toIso8601String(),
    };
