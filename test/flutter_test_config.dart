import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/ui/l10n.dart';

/// Applies to every test file. The suite was written against the Persian UI,
/// so each test starts in Persian; tests of English call
/// `useLocale(englishLocale)`.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  setUp(() => useLocale(persianLocale));
  useLocale(persianLocale);
  await testMain();
}
