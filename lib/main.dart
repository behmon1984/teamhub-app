import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'config.dart';
import 'ui/l10n.dart';
import 'ui/missing_api_url.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Read before the first frame: no flash of the wrong language.
  final locale = await loadSavedLocale();
  if (AppConfig.apiBaseUrl.isEmpty) {
    runApp(MissingApiUrlApp(locale: locale));
    return;
  }
  runApp(
    ProviderScope(
      overrides: [initialLocaleProvider.overrideWithValue(locale)],
      child: const TeamHubApp(),
    ),
  );
}
