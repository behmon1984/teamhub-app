import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamhub_app/app.dart';
import 'package:teamhub_app/features/auth/data/auth_providers.dart';
import 'package:teamhub_app/router.dart';
import 'package:teamhub_app/ui/l10n.dart';

import 'support/app_harness.dart';
import 'support/fakes.dart';
import 'support/spaces_fakes.dart';

Map<String, dynamic> _arb(String name) =>
    jsonDecode(File('lib/l10n/$name').readAsStringSync())
        as Map<String, dynamic>;

/// Message keys (not `@` metadata).
Set<String> _keys(Map<String, dynamic> arb) =>
    arb.keys.where((k) => !k.startsWith('@')).toSet();

/// Argument names of an ICU message: `{name}` or `{name, plural|select, ...}`.
/// Plural/select branch texts such as `m1{Farvardin}` are not arguments.
Set<String> _placeholders(String message) => RegExp(
  r'(?<![\w=])\{(\w+)(?=\}|, *(?:plural|select))',
).allMatches(message).map((m) => m.group(1)!).toSet();

Widget _shell(String initial) => ProviderScope(
  overrides: shellOverrides(
    adapter: FakeAdapter(
      (o) => o.path == '/v1/spaces'
          ? jsonBody(pageJson([spaceJson('s1', 'Space A')]))
          : jsonBody({'total': 0, 'channels': [], 'items': []}),
    ),
    realtime: FakeRealtime(),
  ),
  child: TeamHubApp(router: buildRouter(initialLocation: initial)),
);

TextDirection _direction(WidgetTester tester) =>
    Directionality.of(tester.element(find.byType(Scaffold).first));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('ARB files', () {
    final en = _arb('app_en.arb');
    final fa = _arb('app_fa.arb');

    test('have the same keys', () {
      expect(_keys(fa).difference(_keys(en)), isEmpty);
      expect(_keys(en).difference(_keys(fa)), isEmpty);
    });

    test('use the same placeholders, as declared in the template', () {
      for (final key in _keys(en)) {
        final used = _placeholders(en[key] as String);
        final meta = en['@$key'] as Map<String, dynamic>?;
        final declared =
            (meta?['placeholders'] as Map<String, dynamic>?)?.keys.toSet() ??
            <String>{};
        expect(declared, containsAll(used), reason: key);
        expect(_placeholders(fa[key] as String), used, reason: key);
      }
    });

    test('the placeholder parser sees plural arguments only', () {
      expect(_placeholders('{count, plural, =1{{n} day} other{{n} days}}'), {
        'count',
        'n',
      });
      expect(_placeholders('{m, select, m1{Tir} other{}}'), {'m'});
    });
  });

  group('resolveLocale', () {
    test('the user choice wins over the build default', () {
      expect(resolveLocale('en', buildDefault: 'fa'), englishLocale);
      expect(resolveLocale('fa', buildDefault: 'en'), persianLocale);
    });

    test('without a choice the build default applies', () {
      expect(resolveLocale(null, buildDefault: 'fa'), persianLocale);
      expect(resolveLocale(null, buildDefault: 'en'), englishLocale);
      expect(resolveLocale('de', buildDefault: 'fa'), persianLocale);
    });

    test('any other build default means English', () {
      for (final value in ['', 'de', 'FA', 'fa_IR']) {
        expect(
          resolveLocale(null, buildDefault: value),
          englishLocale,
          reason: value,
        );
      }
    });

    test('a build without the define defaults to English', () {
      expect(resolveLocale(null), englishLocale);
    });
  });

  group('saved language', () {
    test('is English when nothing is saved', () async {
      expect(await loadSavedLocale(), englishLocale);
    });

    test('is Persian when saved', () async {
      SharedPreferences.setMockInitialValues({localePrefsKey: 'fa'});
      expect(await loadSavedLocale(), persianLocale);
    });

    test('is written by the controller and sent to the server', () async {
      useLocale(englishLocale);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final api = container.read(apiClientProvider);
      expect(api.dio.options.headers['Accept-Language'], 'en');

      await container.read(localeProvider.notifier).set(persianLocale);

      expect(api.dio.options.headers['Accept-Language'], 'fa');
      expect(await loadSavedLocale(), persianLocale);
    });
  });

  testWidgets('the default language is English, left to right', (tester) async {
    useLocale(englishLocale);
    await tester.pumpWidget(_shell(AppRoutes.login));
    await tester.pumpAndSettle();

    expect(_direction(tester), TextDirection.ltr);
    expect(
      Localizations.localeOf(tester.element(find.byType(Scaffold).first)),
      englishLocale,
    );
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Mobile number'), findsOneWidget);
  });

  testTall('switching to Persian on the account screen applies at once', (
    tester,
  ) async {
    useLocale(englishLocale);
    final fake = FakeApp(
      (o) => o.path == '/v1/me'
          ? jsonBody(meJson())
          : jsonBody({'items': <Object>[]}),
    );
    // The account page inside the real app, so the full wiring is covered.
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: fake.container,
        child: TeamHubApp(
          router: buildRouter(initialLocation: AppRoutes.account),
        ),
      ),
    );
    await settle(tester);
    expect(_direction(tester), TextDirection.ltr);
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('فارسی'));
    await settle(tester);

    expect(_direction(tester), TextDirection.rtl);
    expect(find.text('حساب کاربری'), findsOneWidget);
    expect(find.text('مشخصات'), findsOneWidget);
    expect(find.text('Account'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(localePrefsKey), 'fa');

    await tester.tap(find.text('English'));
    await settle(tester);
    expect(_direction(tester), TextDirection.ltr);
    expect(find.text('Account'), findsOneWidget);

    await fake.teardown(tester);
  });
}
