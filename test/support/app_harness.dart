import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/api/api_client.dart';
import 'package:teamhub_app/api/token_store.dart';
import 'package:teamhub_app/features/auth/data/auth_providers.dart';
import 'package:teamhub_app/ui/l10n.dart';
import 'package:teamhub_app/ui/theme.dart';

import 'fakes.dart';

/// testWidgets on a tall surface so lazy lists build every child.
void testTall(String name, Future<void> Function(WidgetTester) body) {
  testWidgets(name, (tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await body(tester);
  });
}

/// Lets fake-adapter requests complete (a few short frames).
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 10));
  }
}

/// Provider overrides wired to a [FakeAdapter] (no network).
class FakeApp {
  FakeApp(FakeHandler handler)
    : adapter = FakeAdapter(handler),
      tokens = TokenStore.memory(),
      api = ApiClient(baseUrl: 'https://api.test') {
    api.dio.httpClientAdapter = adapter;
  }

  final FakeAdapter adapter;
  final TokenStore tokens;
  final ApiClient api;

  late final container = ProviderContainer(
    overrides: [
      apiClientProvider.overrideWithValue(api),
      tokenStoreProvider.overrideWithValue(tokens),
    ],
  );

  /// [home] inside a Persian RTL MaterialApp with the dark theme.
  Widget app(Widget home, {ThemeData? theme}) => UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      theme: theme ?? AppTheme.dark,
      locale: persianLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: home,
    ),
  );

  Future<void> teardown(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    container.dispose(); // cancels the login countdown timer
    await tester.pump();
  }
}
