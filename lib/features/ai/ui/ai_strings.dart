import '../../../ui/l10n.dart';

/// Strings of the AI / MCP screen.
abstract final class AiStrings {
  static String get subtitle => l10n.aiSubtitle;

  static String get howToTitle => l10n.aiHowToTitle;
  static String get serverUrl => l10n.aiServerUrl;
  static String get transport => l10n.aiTransport;
  static String get authHeader => l10n.aiAuthHeader;
  static String get copyUrl => l10n.aiCopyUrl;
  static String get copyHeader => l10n.aiCopyHeader;
  static String get copied => l10n.aiCopied;
  static String get toolsTitle => l10n.aiToolsTitle;
  static String get writeToolsNote => l10n.aiWriteToolsNote;
  static String get stepsTitle => l10n.aiStepsTitle;
  static String get step1 => l10n.aiStep1;
  static String get step2 => l10n.aiStep2;
  static String get step3 => l10n.aiStep3;
  static String get step4 => l10n.aiStep4;

  static String get tokensTitle => l10n.aiTokensTitle;
  static String get newToken => l10n.aiNewToken;
  static String get noTokens => l10n.aiNoTokens;
  static String get tokenPrefix => l10n.aiTokenPrefix;
  static String get createdAt => l10n.aiCreatedAt;
  static String get lastUsed => l10n.aiLastUsed;
  static String get neverUsed => l10n.aiNeverUsed;
  static String get expiresAt => l10n.aiExpiresAt;
  static String get noExpiry => l10n.aiNoExpiry;
  static String get revoke => l10n.aiRevoke;
  static String get revokeTitle => l10n.aiRevokeTitle;
  static String get revokeConfirm => l10n.aiRevokeConfirm;
  static String get revoked => l10n.aiRevoked;
  static String get cancel => l10n.aiCancel;
  static String get create => l10n.aiCreate;
  static String get close => l10n.aiClose;

  static String get tokenNameLabel => l10n.aiTokenNameLabel;
  static String get tokenNameHint => l10n.aiTokenNameHint;
  static String get tokenNameRequired => l10n.aiTokenNameRequired;
  static String get expiryLabel => l10n.aiExpiryLabel;
  static String get expiry30 => l10n.aiExpiry30;
  static String get expiry90 => l10n.aiExpiry90;
  static String get expiry365 => l10n.aiExpiry365;

  static String get tokenCreatedTitle => l10n.aiTokenCreatedTitle;
  static String get secretWarning => l10n.aiSecretWarning;
  static String get copyToken => l10n.aiCopyToken;
}
