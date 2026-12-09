import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/api/api_exception.dart';
import 'package:teamhub_app/api/endpoints.dart';
import 'package:teamhub_app/api/models.dart';

import 'support/fakes.dart';

void main() {
  Future<ApiException> fail(FakeHandler handler) async {
    final h = Harness(handler);
    try {
      await h.api.send(Endpoints.otpSend, data: {'phone': '09120000000'});
    } on ApiException catch (e) {
      return e;
    }
    fail_('expected ApiException');
    throw StateError('unreachable');
  }

  test(
    'contract error envelope -> ApiException with code and details',
    () async {
      final e = await fail(
        (o) async => jsonBody({
          ...problem(400, 'validation_error'),
          'detail': 'bad phone',
          'errors': [
            {'field': 'phone', 'message': 'invalid'},
          ],
        }, 400),
      );
      expect(e.status, 400);
      expect(e.code, ErrorCode.validationError);
      expect(e.message, 'bad phone');
      expect(e.details!.single.field, 'phone');
    },
  );

  test('429 otp_rate_limited', () async {
    final e = await fail(
      (o) async => jsonBody(problem(429, 'otp_rate_limited'), 429),
    );
    expect(e.code, ErrorCode.otpRateLimited);
    expect(e.status, 429);
  });

  test('unknown code -> ErrorCode.unknown', () async {
    final e = await fail((o) async => jsonBody(problem(418, 'brand_new'), 418));
    expect(e.code, ErrorCode.unknown);
  });

  test('non-envelope body -> unknown with status', () async {
    final e = await fail((o) async => ResponseBody.fromString('<html>', 502));
    expect(e.status, 502);
    expect(e.code, ErrorCode.unknown);
  });

  test('timeout -> network', () async {
    final e = await fail(
      (o) async => throw DioException.receiveTimeout(
        timeout: const Duration(seconds: 30),
        requestOptions: o,
      ),
    );
    expect(e.code, ErrorCode.network);
    expect(e.status, isNull);
  });

  test('connection error -> network', () async {
    final e = await fail(
      (o) async =>
          throw DioException.connectionError(requestOptions: o, reason: 'x'),
    );
    expect(e.isNetwork, isTrue);
  });
}

void fail_(String m) => throw TestFailure(m);
