import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/api/api_exception.dart';
import 'package:teamhub_app/api/models.dart';
import 'package:teamhub_app/features/auth/data/auth_controller.dart';
import 'package:teamhub_app/features/auth/ui/login_page.dart';
import 'package:teamhub_app/ui/theme.dart';

import 'support/app_harness.dart';
import 'support/fakes.dart';

ResponseBody _limited(
  String code, {
  String? retryAfter,
}) => ResponseBody.fromString(
  '{"type":"about:blank","title":"x","status":429,"code":"$code","request_id":"r"}',
  429,
  headers: {
    Headers.contentTypeHeader: ['application/problem+json'],
    'retry-after': ?(retryAfter == null ? null : [retryAfter]),
  },
);

void main() {
  testWidgets('phone step -> code step -> signed in', (tester) async {
    Map<String, dynamic>? verifyBody;
    final fake = FakeApp((o) {
      if (o.path == '/v1/auth/otp/send') {
        return jsonBody({'retry_after_seconds': 30}, 202);
      }
      if (o.path == '/v1/auth/otp/verify') {
        verifyBody = o.data as Map<String, dynamic>;
        return jsonBody(tokenJson('a', 'r'));
      }
      return jsonBody(problem(404, 'not_found'), 404);
    });
    await tester.pumpWidget(fake.app(const LoginPage()));
    await settle(tester);

    expect(find.text('ورود فقط با دعوت مدیر ممکن است'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('phone-field')), '۰۹۱۲۱۲۳۴۵۶۷');
    await tester.tap(find.byKey(const Key('login-submit')));
    await settle(tester);
    await settle(tester);

    final send = fake.adapter.requests.firstWhere(
      (r) => r.path == '/v1/auth/otp/send',
    );
    expect(send.data, {'phone': '09121234567'});
    expect(find.byKey(const Key('code-field')), findsOneWidget);
    // Client-side cooldown (not retry_after_seconds), resend disabled.
    expect(find.textContaining('ارسال دوباره (۶۰)'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('ارسال دوباره (۵۹)'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('code-field')), '۱۲۳۴۵۶');
    await tester.tap(find.byKey(const Key('login-submit')));
    await settle(tester);
    await settle(tester);

    expect(verifyBody, {
      'phone': '09121234567',
      'code': '123456',
      'device_name': isA<String>(),
    });
    expect(verifyBody!['device_name'], anyOf('TeamHub Android', 'TeamHub Web'));
    expect(fake.container.read(authControllerProvider), isA<AuthSignedIn>());
    await fake.teardown(tester);
  });

  testWidgets('wrong code shows Persian message', (tester) async {
    final fake = FakeApp((o) {
      if (o.path == '/v1/auth/otp/send') {
        return jsonBody({'retry_after_seconds': 2}, 202);
      }
      return jsonBody(problem(400, 'otp_invalid'), 400);
    });
    await tester.pumpWidget(fake.app(const LoginPage()));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('phone-field')), '09121234567');
    await tester.tap(find.byKey(const Key('login-submit')));
    await settle(tester);
    await settle(tester);
    await tester.enterText(find.byKey(const Key('code-field')), '1111');
    await tester.tap(find.byKey(const Key('login-submit')));
    await settle(tester);
    await settle(tester);
    expect(find.text('کد واردشده نادرست است.'), findsOneWidget);
    expect(
      fake.container.read(authControllerProvider),
      isNot(isA<AuthSignedIn>()),
    );

    // Countdown ends -> resend enabled; change phone returns to step 1.
    await tester.pump(const Duration(seconds: 61));
    final resend = tester.widget<TextButton>(find.byKey(const Key('resend')));
    expect(resend.onPressed, isNotNull);
    await tester.tap(find.byKey(const Key('change-identifier')));
    await settle(tester);
    expect(find.byKey(const Key('phone-field')), findsOneWidget);
    await fake.teardown(tester);
  });

  testWidgets('otp/send with a {"message"} body still reaches the code step '
      'with the 60 s resend cooldown', (tester) async {
    final fake = FakeApp((o) {
      if (o.path == '/v1/auth/otp/send') {
        return jsonBody({'message': 'sent'}, 202);
      }
      return jsonBody(problem(404, 'not_found'), 404);
    });
    await tester.pumpWidget(fake.app(const LoginPage()));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('phone-field')), '09121234567');
    await tester.tap(find.byKey(const Key('login-submit')));
    await settle(tester);
    await settle(tester);

    expect(find.byKey(const Key('code-field')), findsOneWidget);
    expect(find.textContaining('ارسال دوباره (۶۰)'), findsOneWidget);
    await fake.teardown(tester);
  });

  testWidgets(
    'malformed verify response shows an error and stops the spinner',
    (tester) async {
      final fake = FakeApp((o) {
        if (o.path == '/v1/auth/otp/send') {
          return jsonBody({'retry_after_seconds': 2}, 202);
        }
        // TokenPair without session_id / refresh_expires_at.
        return jsonBody({'access_token': 'a', 'refresh_token': 'r'});
      });
      await tester.pumpWidget(fake.app(const LoginPage()));
      await settle(tester);
      await tester.enterText(
        find.byKey(const Key('phone-field')),
        '09121234567',
      );
      await tester.tap(find.byKey(const Key('login-submit')));
      await settle(tester);
      await settle(tester);
      await tester.enterText(find.byKey(const Key('code-field')), '123456');
      await tester.tap(find.byKey(const Key('login-submit')));
      await settle(tester);
      await settle(tester);

      expect(find.byKey(const Key('login-error')), findsOneWidget);
      final btn = tester.widget<FilledButton>(
        find.byKey(const Key('login-submit')),
      );
      expect(btn.onPressed, isNotNull);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(
        fake.container.read(authControllerProvider),
        isNot(isA<AuthSignedIn>()),
      );
      await fake.teardown(tester);
    },
  );

  testWidgets('invalid phone is rejected locally (no request)', (tester) async {
    final fake = FakeApp((o) => jsonBody({}, 500));
    await tester.pumpWidget(fake.app(const LoginPage()));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('phone-field')), '0912');
    await tester.tap(find.byKey(const Key('login-submit')));
    await settle(tester);
    expect(find.byKey(const Key('login-error')), findsOneWidget);
    expect(fake.adapter.count('/v1/auth/otp/send'), 0);
    await fake.teardown(tester);
  });

  testWidgets('429 disables the button until Retry-After passes', (
    tester,
  ) async {
    final fake = FakeApp((o) => _limited('otp_rate_limited', retryAfter: '3'));
    await tester.pumpWidget(fake.app(const LoginPage()));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('phone-field')), '09121234567');
    await tester.tap(find.byKey(const Key('login-submit')));
    await settle(tester);
    await settle(tester);

    expect(find.textContaining('۳ ثانیه'), findsWidgets);
    var btn = tester.widget<FilledButton>(
      find.byKey(const Key('login-submit')),
    );
    expect(btn.onPressed, isNull);

    await tester.pump(const Duration(seconds: 3));
    btn = tester.widget<FilledButton>(find.byKey(const Key('login-submit')));
    expect(btn.onPressed, isNotNull);
    await fake.teardown(tester);
  });

  testWidgets('network error message', (tester) async {
    final fake = FakeApp(
      (o) => throw DioException.connectionError(requestOptions: o, reason: 'x'),
    );
    await tester.pumpWidget(fake.app(const LoginPage()));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('phone-field')), '09121234567');
    await tester.tap(find.byKey(const Key('login-submit')));
    await settle(tester);
    await settle(tester);
    expect(find.text('اتصال به اینترنت برقرار نیست.'), findsOneWidget);
    await fake.teardown(tester);
  });

  test('ApiException carries Retry-After', () {
    const e = ApiException(
      status: 429,
      code: ErrorCode.rateLimited,
      message: 'm',
      retryAfterSeconds: 12,
    );
    expect(e.retryAfterSeconds, 12);
  });

  testWidgets('renders in light theme too', (tester) async {
    final fake = FakeApp((o) => jsonBody({}, 500));
    await tester.pumpWidget(fake.app(const LoginPage(), theme: AppTheme.light));
    await settle(tester);
    expect(find.byKey(const Key('phone-field')), findsOneWidget);
    await fake.teardown(tester);
  });
}
