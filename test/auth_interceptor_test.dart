import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/api/api_exception.dart';
import 'package:teamhub_app/api/endpoints.dart';
import 'package:teamhub_app/api/models.dart';

import 'support/fakes.dart';

void main() {
  test(
    '3 concurrent 401s -> exactly one refresh, all retried and succeed',
    () async {
      late Harness h;
      var refreshes = 0;
      h = Harness((o) async {
        if (o.path == '/v1/auth/refresh') {
          refreshes++;
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return jsonBody(tokenJson('new-access', 'new-refresh'));
        }
        if (o.headers['Authorization'] == 'Bearer new-access') {
          return jsonBody(meJson());
        }
        return jsonBody(problem(401, 'token_expired'), 401);
      });
      await h.signIn('old-access', 'old-refresh');

      final results = await Future.wait([
        h.api.sendForJson(Endpoints.me),
        h.api.sendForJson(Endpoints.me),
        h.api.sendForJson(Endpoints.me),
      ]);

      expect(results, hasLength(3));
      expect(refreshes, 1);
      // the single refresh used the stored refresh token
      final refreshReq = h.adapter.requests.firstWhere(
        (r) => r.path == '/v1/auth/refresh',
      );
      expect(refreshReq.data, {'refresh_token': 'old-refresh'});
      expect((await h.tokens.read())!.refreshToken, 'new-refresh');
    },
  );

  test('refresh 401 -> tokens cleared, sessionEnded fires', () async {
    final h = Harness((o) async {
      if (o.path == '/v1/auth/refresh') {
        return jsonBody(problem(401, 'token_reused'), 401);
      }
      return jsonBody(problem(401, 'token_expired'), 401);
    });
    await h.signIn('a', 'r');
    final ended = h.repo.sessionEnded.first;

    await expectLater(
      h.api.send(Endpoints.me),
      throwsA(
        isA<ApiException>().having(
          (e) => e.code,
          'code',
          ErrorCode.tokenReused,
        ),
      ),
    );
    await ended.timeout(const Duration(seconds: 1));
    expect(await h.tokens.read(), isNull);
  });

  test('proactive refresh when access expires within 60 s', () async {
    final h = Harness((o) async {
      if (o.path == '/v1/auth/refresh') {
        return jsonBody(tokenJson('fresh', 'r2'));
      }
      return jsonBody(meJson());
    });
    await h.signIn('soon', 'r1', exp: 30);

    await h.api.send(Endpoints.me);

    expect(h.adapter.count('/v1/auth/refresh'), 1);
    final me = h.adapter.requests.last;
    expect(me.path, '/v1/me');
    expect(me.headers['Authorization'], 'Bearer fresh');
    // no 401 round-trip happened
    expect(h.adapter.count('/v1/me'), 1);
  });

  test('no refresh while the token is comfortably valid', () async {
    final h = Harness((o) async => jsonBody(meJson()));
    await h.signIn('ok', 'r1', exp: 900);
    await h.api.send(Endpoints.me);
    expect(h.adapter.count('/v1/auth/refresh'), 0);
    expect(h.adapter.requests.single.headers['Authorization'], 'Bearer ok');
  });

  test('auth endpoints get no Authorization header; logout does', () async {
    final h = Harness((o) async {
      if (o.path == '/v1/auth/otp/send') {
        return jsonBody({'retry_after_seconds': 120}, 202);
      }
      if (o.path == '/v1/auth/logout') return ResponseBody.fromString('', 204);
      return jsonBody(tokenJson('a', 'r'));
    });
    await h.signIn('tok', 'r', exp: 900);

    await h.repo.sendOtp(AuthMethod.phone, '09120000000');
    await h.repo.verifyOtp(
      AuthMethod.phone,
      '09120000000',
      '123456',
      deviceName: 'x',
    );
    await h.repo.refresh();
    await h.repo.logout();

    for (final r in h.adapter.requests) {
      if (r.path == '/v1/auth/logout') {
        expect(r.headers['Authorization'], startsWith('Bearer '));
      } else {
        expect(r.headers.containsKey('Authorization'), isFalse, reason: r.path);
      }
    }
    expect(await h.tokens.read(), isNull);
  });

  test('logout clears tokens even if the call fails', () async {
    final h = Harness(
      (o) async => throw DioException.connectionTimeout(
        timeout: const Duration(seconds: 1),
        requestOptions: o,
      ),
    );
    await h.signIn('tok', 'r');
    await h.repo.logout();
    expect(await h.tokens.read(), isNull);
  });

  test('network failure during refresh keeps the tokens', () async {
    final h = Harness((o) async {
      if (o.path == '/v1/auth/refresh') {
        throw DioException.connectionError(requestOptions: o, reason: 'down');
      }
      return jsonBody(problem(401, 'token_expired'), 401);
    });
    await h.signIn('a', 'r');
    await expectLater(
      h.api.send(Endpoints.me),
      throwsA(isA<ApiException>().having((e) => e.isNetwork, 'network', true)),
    );
    expect(await h.tokens.read(), isNotNull);
  });
}
