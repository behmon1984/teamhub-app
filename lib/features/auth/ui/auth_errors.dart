import '../../../api/api_exception.dart';
import '../../../api/models.dart';
import '../../../ui/format.dart';
import '../../../ui/l10n.dart';

/// User-facing message for an [ApiException]. Switches on the code, never on
/// the server's text.
String apiErrorMessage(ApiException e) {
  switch (e.code) {
    case ErrorCode.otpInvalid:
      return l10n.authOtpInvalid;
    case ErrorCode.otpExpired:
      return l10n.authOtpExpired;
    case ErrorCode.invitationInvalid:
      return l10n.authInvitationInvalid;
    case ErrorCode.authMethodDisabled:
      return l10n.authMethodDisabled;
    case ErrorCode.otpAttemptsExceeded:
      return l10n.authAttemptsExceeded;
    case ErrorCode.otpProviderUnavailable:
      return l10n.authProviderUnavailable;
    case ErrorCode.emailChangeNotAllowed:
      return l10n.authEmailChangeNotAllowed;
    case ErrorCode.otpRateLimited:
    case ErrorCode.rateLimited:
      final s = e.retryAfterSeconds;
      return s == null
          ? l10n.authRateLimited
          : l10n.authRateLimitedSeconds(s, localizeDigits(s));
    case ErrorCode.validationError:
      return l10n.authValidation;
    case ErrorCode.notFound:
      return l10n.authNotFound;
    case ErrorCode.unauthenticated:
    case ErrorCode.tokenExpired:
    case ErrorCode.tokenReused:
    case ErrorCode.notAuthenticated:
    case ErrorCode.invalidToken:
    case ErrorCode.refreshInvalid:
    case ErrorCode.refreshReused:
      return l10n.authSessionInvalid;
    case ErrorCode.forbiddenRole:
      return l10n.authForbidden;
    case ErrorCode.network:
      return l10n.authNetwork;
    default:
      return l10n.unexpectedErrorRetry;
  }
}
