import 'l10n.dart';

/// Shell strings in the selected language.
abstract final class Strings {
  static String get appName => l10n.appName;

  static String get tabProgress => l10n.tabProgress;
  static String get tabMessages => l10n.tabMessages;
  static String get tabBug => l10n.tabBug;
  static String get tabAi => l10n.tabAi;

  static String get loginTitle => l10n.loginTitle;
  static String get comingSoon => l10n.comingSoon;
}
