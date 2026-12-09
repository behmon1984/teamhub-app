import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/api/api_exception.dart';
import 'package:teamhub_app/api/models.dart';
import 'package:teamhub_app/features/auth/data/auth_controller.dart';
import 'package:teamhub_app/features/auth/data/phone_input.dart';
import 'package:teamhub_app/features/auth/ui/auth_errors.dart';
import 'package:teamhub_app/features/auth/ui/login_page.dart';
import 'package:teamhub_app/features/spaces/data/models.dart';

import 'support/app_harness.dart';
import 'support/fakes.dart';

const _email = Key('email-field');
const _phone = Key('phone-field');
const _switch = Key('method-switch');

/// A server with [methods] enabled (null: no such endpoint) that accepts any
/// code.
FakeApp _server(List<String>? methods) => FakeApp((o) {
  if (o.path == '/v1/auth/methods' && methods != null) {
    return jsonBody({'methods': methods});
  }
  if (o.path == '/v1/auth/otp/send') {
    return jsonBody({'retry_after_seconds': 600}, 202);
  }
  if (o.path == '/v1/auth/otp/verify') {
    return jsonBody({
      ...tokenJson('a', 'r'),
      'user': {...meJson(), 'phone': null, 'email': 'user@example.com'},
    });
  }
  return jsonBody(problem(404, 'not_found'), 404);
});

Future<void> _open(WidgetTester tester, FakeApp fake) async {
  await tester.pumpWidget(fake.app(const LoginPage()));
  await settle(tester);
}

Future<void> _submit(WidgetTester tester, Key field, String text) async {
  await tester.enterText(find.byKey(field), text);
  await tester.tap(find.byKey(const Key('login-submit')));
  await settle(tester);
  await settle(tester);
}

Object? _body(FakeApp fake, String path) =>
    fake.adapter.requests.lastWhere((RequestOptions r) => r.path == path).data;

void main() {
  testWidgets('both methods: server order, first one selected', (tester) async {
    final fake = _server(['email', 'phone']);
    await _open(tester, fake);

    final button = tester.widget<SegmentedButton<AuthMethod>>(
      find.byKey(_switch),
    );
    expect(button.segments.map((s) => s.value), [
      AuthMethod.email,
      AuthMethod.phone,
    ]);
    expect(button.selected, {AuthMethod.email});
    expect(find.byKey(_email), findsOneWidget);
    expect(find.byKey(_phone), findsNothing);

    await tester.tap(find.byKey(const Key('method-phone')));
    await settle(tester);
    expect(find.byKey(_phone), findsOneWidget);
    expect(find.byKey(_email), findsNothing);
    await fake.teardown(tester);
  });

  testWidgets('both methods, phone first', (tester) async {
    final fake = _server(['phone', 'email']);
    await _open(tester, fake);
    expect(find.byKey(_switch), findsOneWidget);
    expect(find.byKey(_phone), findsOneWidget);
    await fake.teardown(tester);
  });

  testWidgets('email only: no switch', (tester) async {
    final fake = _server(['email']);
    await _open(tester, fake);
    expect(find.byKey(_email), findsOneWidget);
    expect(find.byKey(_phone), findsNothing);
    expect(find.byKey(_switch), findsNothing);
    await fake.teardown(tester);
  });

  testWidgets('phone only: no switch', (tester) async {
    final fake = _server(['phone']);
    await _open(tester, fake);
    expect(find.byKey(_phone), findsOneWidget);
    expect(find.byKey(_email), findsNothing);
    expect(find.byKey(_switch), findsNothing);
    await fake.teardown(tester);
  });

  testWidgets('endpoint error falls back to phone', (tester) async {
    final fake = _server(null);
    await _open(tester, fake);
    expect(find.byKey(_phone), findsOneWidget);
    expect(find.byKey(_switch), findsNothing);
    await fake.teardown(tester);
  });

  testWidgets('email: bodies, inbox hint, 60 s cooldown, sign in', (
    tester,
  ) async {
    final fake = _server(['email', 'phone']);
    await _open(tester, fake);
    await _submit(tester, _email, '  User@Example.COM ');

    expect(_body(fake, '/v1/auth/otp/send'), {'email': 'user@example.com'});
    expect(find.textContaining('user@example.com'), findsOneWidget);
    expect(find.textContaining('Spam'), findsOneWidget);
    expect(find.textContaining('ارسال دوباره (۶۰)'), findsOneWidget);
    await tester.pump(const Duration(seconds: 61));
    await tester.tap(find.byKey(const Key('resend')));
    await settle(tester);
    expect(fake.adapter.count('/v1/auth/otp/send'), 2);
    expect(_body(fake, '/v1/auth/otp/send'), {'email': 'user@example.com'});

    await _submit(tester, const Key('code-field'), '123456');
    expect(_body(fake, '/v1/auth/otp/verify'), {
      'email': 'user@example.com',
      'code': '123456',
      'device_name': isA<String>(),
    });
    final state = fake.container.read(authControllerProvider);
    expect((state as AuthSignedIn).me.phone, isNull);
    await fake.teardown(tester);
  });

  testWidgets('phone: send and verify bodies carry only the phone', (
    tester,
  ) async {
    final fake = _server(['email', 'phone']);
    await _open(tester, fake);
    await tester.tap(find.byKey(const Key('method-phone')));
    await settle(tester);
    await _submit(tester, _phone, '09121234567');
    expect(_body(fake, '/v1/auth/otp/send'), {'phone': '09121234567'});
    expect(find.textContaining('Spam'), findsNothing);

    await _submit(tester, const Key('code-field'), '123456');
    expect(_body(fake, '/v1/auth/otp/verify'), {
      'phone': '09121234567',
      'code': '123456',
      'device_name': isA<String>(),
    });
    await fake.teardown(tester);
  });

  testWidgets('invalid email is rejected locally', (tester) async {
    final fake = _server(['email']);
    await _open(tester, fake);
    await _submit(tester, _email, 'user@example');
    expect(find.byKey(const Key('login-error')), findsOneWidget);
    expect(fake.adapter.count('/v1/auth/otp/send'), 0);
    await fake.teardown(tester);
  });

  testWidgets('auth_method_disabled reloads the methods', (tester) async {
    var methods = ['email', 'phone'];
    final fake = FakeApp((o) {
      if (o.path == '/v1/auth/methods') return jsonBody({'methods': methods});
      methods = ['phone'];
      return jsonBody(problem(422, 'auth_method_disabled'), 422);
    });
    await _open(tester, fake);
    await _submit(tester, _email, 'user@example.com');

    expect(find.byKey(_phone), findsOneWidget);
    expect(find.byKey(_switch), findsNothing);
    expect(find.text('این روش ورود در حال حاضر غیرفعال است.'), findsOneWidget);
    await fake.teardown(tester);
  });

  test('normalizeEmail', () {
    expect(normalizeEmail(' A.B@Example.Com '), 'a.b@example.com');
    for (final bad in ['', 'a', 'a@b', '@b.c', 'a b@c.d', 'a@@b.c']) {
      expect(normalizeEmail(bad), isNull, reason: bad);
    }
  });

  test('new error codes have their own message; unknown is generic', () {
    String message(String code) => apiErrorMessage(
      ApiException(
        status: 400,
        code: ApiError.fromJson({'code': code}).code!,
        message: 'm',
      ),
    );
    final generic = message('something_new');
    expect(generic, 'خطای غیرمنتظره رخ داد. دوباره تلاش کنید.');
    for (final code in [
      'auth_method_disabled',
      'otp_attempts_exceeded',
      'otp_provider_unavailable',
      'email_change_not_allowed',
    ]) {
      expect(message(code), isNot(generic), reason: code);
    }
  });

  test('email-only user, member and invitation parse', () {
    final me = Me.fromJson({
      ...meJson(),
      'phone': null,
      'email': 'user@example.com',
    });
    expect(me.phone, isNull);
    expect(me.email, 'user@example.com');

    final member = Member.fromJson({
      'user_id': 'u',
      'name': 'n',
      'phone': null,
      'email': 'user@example.com',
      'role': 'member',
    });
    expect(member.phone, isNull);
    expect(member.email, 'user@example.com');

    final invitation = Invitation.fromJson({
      'id': 'i',
      'phone': null,
      'email': 'user@example.com',
      'space_id': 's',
      'role': 'member',
      'status': 'pending',
    });
    expect(invitation.phone, isNull);
    expect(invitation.email, 'user@example.com');
  });
}
