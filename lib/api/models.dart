// Wire models for the auth/session part of the contract. Field names on the
// wire are exactly the contract's (snake_case); Dart names are camelCase.
import 'package:json_annotation/json_annotation.dart';

part 'models.g.dart';

/// `components.schemas.ErrorCode`, plus two client-side values:
/// [unknown] (a code this client does not know) and [network] (no HTTP
/// response at all: offline, DNS, TLS, timeout).
@JsonEnum(fieldRename: FieldRename.snake)
enum ErrorCode {
  validationError,
  unauthenticated,
  tokenExpired,
  tokenReused,
  forbiddenRole,
  notFound,
  conflict,
  otpRateLimited,
  otpInvalid,
  otpExpired,
  rateLimited,
  payloadTooLarge,
  unsupportedMediaType,
  planeUnavailable,
  planeRejected,
  voiceTooLong,
  sttUnavailable,
  invitationInvalid,
  internalError,
  authMethodDisabled,
  otpAttemptsExceeded,
  otpProviderUnavailable,
  emailChangeNotAllowed,
  notAuthenticated,
  invalidToken,
  refreshInvalid,
  refreshReused,
  invalidWorkerToken,
  badRequest,
  emptyFile,
  methodNotAllowed,
  httpError,
  databaseUnavailable,
  unknown,
  network,
}

/// One entry of `Problem.errors` (field validation errors).
@JsonSerializable()
class FieldError {
  const FieldError({required this.field, required this.message});

  factory FieldError.fromJson(Map<String, dynamic> json) =>
      _$FieldErrorFromJson(json);

  final String field;
  final String message;

  Map<String, dynamic> toJson() => _$FieldErrorToJson(this);
}

/// `components.schemas.Problem` (RFC 9457). Everything is nullable here so a
/// non-conforming body (proxy error page, ...) still parses.
@JsonSerializable(fieldRename: FieldRename.snake)
class ApiError {
  const ApiError({
    this.type,
    this.title,
    this.status,
    this.detail,
    this.code,
    this.requestId,
    this.errors,
  });

  factory ApiError.fromJson(Map<String, dynamic> json) =>
      _$ApiErrorFromJson(json);

  final String? type;
  final String? title;
  final int? status;
  final String? detail;
  @JsonKey(unknownEnumValue: ErrorCode.unknown)
  final ErrorCode? code;
  final String? requestId;
  final List<FieldError>? errors;

  Map<String, dynamic> toJson() => _$ApiErrorToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class NotificationPrefs {
  const NotificationPrefs({this.inApp, this.email, this.webPush, this.events});

  factory NotificationPrefs.fromJson(Map<String, dynamic> json) =>
      _$NotificationPrefsFromJson(json);

  final bool? inApp;
  final bool? email;
  final bool? webPush;
  final List<String>? events;

  Map<String, dynamic> toJson() => _$NotificationPrefsToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class Me {
  const Me({
    required this.id,
    required this.phone,
    required this.name,
    this.email,
    required this.isSuperadmin,
    this.notificationPrefs,
    this.createdAt,
  });

  factory Me.fromJson(Map<String, dynamic> json) => _$MeFromJson(json);

  final String id;

  /// Null for a user who signs in by email only.
  final String? phone;
  final String name;
  final String? email;
  final bool isSuperadmin;
  final NotificationPrefs? notificationPrefs;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => _$MeToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class TokenPair {
  const TokenPair({
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
    required this.refreshToken,
    required this.refreshExpiresAt,
    required this.sessionId,
    required this.user,
  });

  factory TokenPair.fromJson(Map<String, dynamic> json) =>
      _$TokenPairFromJson(json);

  final String accessToken;
  final String tokenType;

  /// Access token lifetime in seconds.
  final int expiresIn;
  final String refreshToken;
  final DateTime refreshExpiresAt;
  final String sessionId;
  final Me user;

  Map<String, dynamic> toJson() => _$TokenPairToJson(this);
}

/// A login method of `components.schemas.AuthMethods`.
enum AuthMethod { email, phone }

/// `components.schemas.AuthMethods` (`GET /v1/auth/methods`).
@JsonSerializable()
class AuthMethods {
  const AuthMethods({required this.methods});

  factory AuthMethods.fromJson(Map<String, dynamic> json) =>
      _$AuthMethodsFromJson(json);

  /// Wire values, most preferred first.
  final List<String> methods;

  /// The methods this client knows, in server order.
  List<AuthMethod> get known => [
    for (final name in methods) ?AuthMethod.values.asNameMap()[name],
  ];

  Map<String, dynamic> toJson() => _$AuthMethodsToJson(this);
}

/// Exactly one of [phone] or [email].
@JsonSerializable(includeIfNull: false)
class OtpSend {
  const OtpSend({this.phone, this.email})
    : assert((phone == null) != (email == null));

  factory OtpSend.fromJson(Map<String, dynamic> json) =>
      _$OtpSendFromJson(json);

  final String? phone;
  final String? email;

  Map<String, dynamic> toJson() => _$OtpSendToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class OtpSendAccepted {
  const OtpSendAccepted({this.retryAfterSeconds = defaultRetryAfterSeconds});

  factory OtpSendAccepted.fromJson(Map<String, dynamic> json) =>
      _$OtpSendAcceptedFromJson(json);

  /// Used when the server omits `retry_after_seconds` (transition tolerance).
  static const defaultRetryAfterSeconds = 120;

  /// Lifetime of the sent code in seconds. NOT a resend cooldown.
  @JsonKey(defaultValue: defaultRetryAfterSeconds)
  final int retryAfterSeconds;

  Map<String, dynamic> toJson() => _$OtpSendAcceptedToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, includeIfNull: false)
class OtpVerify {
  /// Exactly one of [phone] or [email].
  const OtpVerify({this.phone, this.email, required this.code, this.deviceName})
    : assert((phone == null) != (email == null));

  factory OtpVerify.fromJson(Map<String, dynamic> json) =>
      _$OtpVerifyFromJson(json);

  final String? phone;
  final String? email;
  final String code;
  final String? deviceName;

  Map<String, dynamic> toJson() => _$OtpVerifyToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class RefreshRequest {
  const RefreshRequest({required this.refreshToken});

  factory RefreshRequest.fromJson(Map<String, dynamic> json) =>
      _$RefreshRequestFromJson(json);

  final String refreshToken;

  Map<String, dynamic> toJson() => _$RefreshRequestToJson(this);
}

/// `components.schemas.Session` (one device session of the caller).
@JsonSerializable(fieldRename: FieldRename.snake)
class DeviceSession {
  const DeviceSession({
    required this.id,
    this.deviceName,
    this.userAgent,
    this.ip,
    required this.createdAt,
    this.lastUsedAt,
    required this.current,
  });

  factory DeviceSession.fromJson(Map<String, dynamic> json) =>
      _$DeviceSessionFromJson(json);

  final String id;
  final String? deviceName;
  final String? userAgent;
  final String? ip;
  final DateTime createdAt;
  final DateTime? lastUsedAt;
  final bool current;

  Map<String, dynamic> toJson() => _$DeviceSessionToJson(this);
}

/// `components.schemas.MePatch`. Only the fields that are set are sent. The
/// email is a sign-in credential and cannot be changed here.
class MePatch {
  const MePatch({this.name});

  final String? name;

  Map<String, dynamic> toJson() => {if (name != null) 'name': name};
}

/// `components.schemas.Invitation`: exactly one of [phone] or [email] is set.
@JsonSerializable(fieldRename: FieldRename.snake)
class Invitation {
  const Invitation({
    required this.id,
    this.phone,
    this.email,
    required this.spaceId,
    required this.role,
    this.projectIds,
    required this.status,
    this.createdAt,
  });

  factory Invitation.fromJson(Map<String, dynamic> json) =>
      _$InvitationFromJson(json);

  final String id;
  final String? phone;
  final String? email;
  final String spaceId;

  /// `admin`, `member` or `viewer`.
  final String role;
  final List<String>? projectIds;

  /// `pending`, `accepted` or `revoked`.
  final String status;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => _$InvitationToJson(this);
}
