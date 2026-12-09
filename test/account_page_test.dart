import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide testWidgets;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamhub_app/api/models.dart';
import 'package:teamhub_app/features/account/data/account_repository.dart';
import 'package:teamhub_app/features/account/ui/account_page.dart';
import 'package:teamhub_app/features/auth/data/auth_controller.dart';

import 'support/app_harness.dart';
import 'support/fakes.dart';

const _cur = '33333333-3333-3333-3333-333333333333';
const _other = '44444444-4444-4444-4444-444444444444';

Map<String, dynamic> _session(String id, String name, bool current) => {
  'id': id,
  'device_name': name,
  'created_at': '2030-01-01T00:00:00Z',
  'last_used_at': '2030-01-01T00:00:00Z',
  'current': current,
};

/// All tests here run on a tall surface (lazy list builds every child).
void testWidgets(String name, Future<void> Function(WidgetTester) body) =>
    testTall(name, body);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  FakeApp build({
    List<Map<String, dynamic>>? sessions,
    ResponseBody Function(RequestOptions)? sessionsOverride,
    Map<String, dynamic>? patchedMe,
  }) {
    late FakeApp fake;
    fake = FakeApp((o) {
      final key = '${o.method} ${o.path}';
      if (key == 'GET /v1/me') return jsonBody(meJson());
      if (key == 'PATCH /v1/me') {
        return jsonBody({...meJson(), ...?patchedMe, 'name': o.data['name']});
      }
      if (key == 'GET /v1/me/sessions') {
        if (sessionsOverride != null) return sessionsOverride(o);
        return jsonBody({'items': sessions ?? []});
      }
      if (key == 'DELETE /v1/me/sessions/$_other') {
        return ResponseBody.fromString('', 204);
      }
      if (key == 'POST /v1/auth/logout') {
        return ResponseBody.fromString('', 204);
      }
      return jsonBody(problem(404, 'not_found'), 404);
    });
    return fake;
  }

  testWidgets('shows profile and sessions; current marked', (tester) async {
    final fake = build(
      sessions: [
        _session(_cur, 'TeamHub Android', true),
        _session(_other, 'TeamHub Web', false),
      ],
    );
    await tester.pumpWidget(fake.app(const AccountPage()));
    await tester.pumpAndSettle();

    expect(find.text('۰۹۱۲۰۰۰۰۰۰۰'), findsOneWidget);
    expect(find.text('این دستگاه'), findsOneWidget);
    expect(find.byKey(const Key('revoke-$_cur')), findsNothing);
    expect(find.byKey(const Key('revoke-$_other')), findsOneWidget);
    await fake.teardown(tester);
  });

  testWidgets('revoke asks for confirmation, then DELETEs', (tester) async {
    final fake = build(
      sessions: [
        _session(_cur, 'TeamHub Android', true),
        _session(_other, 'TeamHub Web', false),
      ],
    );
    await tester.pumpWidget(fake.app(const AccountPage()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('revoke-$_other')));
    await tester.tap(find.byKey(const Key('revoke-$_other')));
    await tester.pumpAndSettle();

    // Cancel first: nothing is sent.
    await tester.tap(find.text('انصراف'));
    await tester.pumpAndSettle();
    expect(fake.adapter.requests.where((r) => r.method == 'DELETE'), isEmpty);

    await tester.tap(find.byKey(const Key('revoke-$_other')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-revoke')));
    await tester.pumpAndSettle();
    expect(fake.adapter.requests.where((r) => r.method == 'DELETE').length, 1);
    await fake.teardown(tester);
  });

  testWidgets('empty sessions state', (tester) async {
    final fake = build(sessions: []);
    await tester.pumpWidget(fake.app(const AccountPage()));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sessions-empty')), findsOneWidget);
    await fake.teardown(tester);
  });

  testWidgets('sessions error state with retry', (tester) async {
    var fail = true;
    final fake = build(
      sessionsOverride: (o) => fail
          ? jsonBody(problem(500, 'internal_error'), 500)
          : jsonBody({
              'items': [_session(_cur, 'TeamHub Android', true)],
            }),
    );
    await tester.pumpWidget(fake.app(const AccountPage()));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sessions-error')), findsOneWidget);
    fail = false;
    await tester.ensureVisible(find.byKey(const Key('sessions-retry')));
    await tester.tap(find.byKey(const Key('sessions-retry')));
    await tester.pumpAndSettle();
    expect(find.text('این دستگاه'), findsOneWidget);
    await fake.teardown(tester);
  });

  testWidgets('edit name -> PATCH /v1/me', (tester) async {
    final fake = build(sessions: []);
    await tester.pumpWidget(fake.app(const AccountPage()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('name-field')), 'علی');
    await tester.ensureVisible(find.byKey(const Key('save-profile')));
    await tester.tap(find.byKey(const Key('save-profile')));
    await tester.pumpAndSettle();
    final patch = fake.adapter.requests.firstWhere((r) => r.method == 'PATCH');
    expect(patch.data, {'name': 'علی'});
    await fake.teardown(tester);
  });

  testWidgets('email is read-only; a null phone is not shown', (tester) async {
    final fake = FakeApp((o) {
      if (o.path == '/v1/me') {
        return jsonBody({
          ...meJson(),
          'phone': null,
          'email': 'user@example.com',
        });
      }
      return jsonBody({'items': <Object>[]});
    });
    await tester.pumpWidget(fake.app(const AccountPage()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('me-phone')), findsNothing);
    expect(find.text('شمارهٔ موبایل'), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(const Key('me-email'))).data,
      'user@example.com',
    );
    expect(find.byKey(const Key('email-field')), findsNothing);

    await tester.tap(find.byKey(const Key('save-profile')));
    await tester.pumpAndSettle();
    final patch = fake.adapter.requests.firstWhere((r) => r.method == 'PATCH');
    expect(patch.data, {'name': 'Test'});
    await fake.teardown(tester);
  });

  testWidgets('saving the profile updates the Me in AuthSignedIn', (
    tester,
  ) async {
    final fake = build(sessions: []);
    await fake.tokens.save(
      TokenPair.fromJson(tokenJson('a', 'r')),
      now: DateTime.utc(2030),
    );
    fake.container.read(authControllerProvider); // restore -> signedIn
    await tester.pumpWidget(fake.app(const AccountPage()));
    await tester.pumpAndSettle();
    final before = fake.container.read(authControllerProvider);
    expect((before as AuthSignedIn).me.name, 'Test');
    await tester.enterText(find.byKey(const Key('name-field')), 'علی');
    await tester.ensureVisible(find.byKey(const Key('save-profile')));
    await tester.tap(find.byKey(const Key('save-profile')));
    await tester.pumpAndSettle();
    final after = fake.container.read(authControllerProvider);
    expect((after as AuthSignedIn).me.name, 'علی');
    await fake.teardown(tester);
  });

  testWidgets('theme switch persists the choice', (tester) async {
    final fake = build(sessions: []);
    await tester.pumpWidget(fake.app(const AccountPage()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('theme-switch')));
    await tester.tap(find.text('روشن'));
    await tester.pumpAndSettle();
    expect(fake.container.read(themeModeProvider), ThemeMode.light);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('theme_mode'), 'light');
    await fake.teardown(tester);
  });

  testWidgets('saved theme mode is loaded', (tester) async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'dark'});
    final fake = build(sessions: []);
    fake.container.read(themeModeProvider);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(fake.container.read(themeModeProvider), ThemeMode.dark);
  });

  testWidgets('logout signs out', (tester) async {
    final fake = build(sessions: []);
    await fake.tokens.save(
      TokenPair.fromJson(tokenJson('a', 'r')),
      now: DateTime.utc(2030),
    );
    fake.container.read(authControllerProvider); // restore -> signedIn
    await tester.pumpWidget(fake.app(const AccountPage()));
    await tester.pumpAndSettle();
    expect(fake.container.read(authControllerProvider), isA<AuthSignedIn>());
    await tester.ensureVisible(find.byKey(const Key('logout')));
    await tester.tap(find.byKey(const Key('logout')));
    await tester.pumpAndSettle();
    expect(fake.adapter.count('/v1/auth/logout'), 1);
    expect(fake.container.read(authControllerProvider), isA<AuthSignedOut>());
    expect(await fake.tokens.read(), isNull);
    await fake.teardown(tester);
  });
}
