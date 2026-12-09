import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';

export '../l10n/app_localizations.dart';

/// UI language: English or Persian (default: see [resolveLocale]). Text direction follows
/// the locale through `MaterialApp`.
const englishLocale = Locale('en');
const persianLocale = Locale('fa');

AppLocalizations _current = lookupAppLocalizations(englishLocale);

/// Messages of the selected language, also usable outside the widget tree
/// (controllers, error mappers, formatters). Set by [LocaleController]; the app
/// rebuilds every widget after a change.
AppLocalizations get l10n => _current;

/// True when Persian formatting (Jalali dates, Persian digits) applies.
bool get isPersian => _current.localeName == persianLocale.languageCode;

/// Makes [locale] the language of [l10n].
void useLocale(Locale locale) {
  _current = lookupAppLocalizations(
    locale.languageCode == persianLocale.languageCode
        ? persianLocale
        : englishLocale,
  );
}

/// shared_preferences key of the language setting.
const localePrefsKey = 'language';

/// Language of a build for users who have not chosen one:
/// `--dart-define=TEAMHUB_DEFAULT_LOCALE=en|fa`.
const _buildDefaultLanguage = String.fromEnvironment(
  'TEAMHUB_DEFAULT_LOCALE',
  defaultValue: 'en',
);

/// The language to use: the [saved] choice of the user, else [buildDefault].
/// Anything other than `en` or `fa` counts as not chosen, and ends in English.
Locale resolveLocale(
  String? saved, {
  String buildDefault = _buildDefaultLanguage,
}) {
  final chosen = saved == 'en' || saved == 'fa' ? saved : buildDefault;
  return chosen == 'fa' ? persianLocale : englishLocale;
}

/// [resolveLocale] of what is saved on the device; the build default also
/// applies when storage is unavailable.
Future<Locale> loadSavedLocale() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return resolveLocale(prefs.getString(localePrefsKey));
  } catch (_) {
    return resolveLocale(null);
  }
}

/// The language at start-up; `main` overrides it with [loadSavedLocale].
/// Without an override it is the one [l10n] already uses (English unless
/// [useLocale] was called).
final initialLocaleProvider = Provider<Locale>(
  (ref) => isPersian ? persianLocale : englishLocale,
);

final localeProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

class LocaleController extends Notifier<Locale> {
  @override
  Locale build() {
    final locale = ref.watch(initialLocaleProvider);
    useLocale(locale);
    return locale;
  }

  Future<void> set(Locale locale) async {
    useLocale(locale);
    state = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(localePrefsKey, locale.languageCode);
  }
}
