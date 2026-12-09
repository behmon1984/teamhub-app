import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:teamhub_app/api/api_client.dart';
import 'package:teamhub_app/api/auth_interceptor.dart';
import 'package:teamhub_app/api/models.dart';
import 'package:teamhub_app/api/token_store.dart';
import 'package:teamhub_app/features/auth/data/auth_repository.dart';

typedef FakeHandler = FutureOr<ResponseBody> Function(RequestOptions o);

class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);

  FakeHandler handler;
  final requests = <RequestOptions>[];

  int count(String path) => requests.where((r) => r.path == path).length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonBody(Object body, [int status = 200]) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

Map<String, dynamic> meJson() => {
  'id': '11111111-1111-1111-1111-111111111111',
  'phone': '09120000000',
  'name': 'Test',
  'is_superadmin': false,
};

Map<String, dynamic> tokenJson(
  String access,
  String refresh, {
  int exp = 900,
}) => {
  'access_token': access,
  'token_type': 'Bearer',
  'expires_in': exp,
  'refresh_token': refresh,
  'refresh_expires_at': '2099-01-01T00:00:00Z',
  'session_id': '22222222-2222-2222-2222-222222222222',
  'user': meJson(),
};

Map<String, dynamic> problem(int status, String code) => {
  'type': 'about:blank',
  'title': 'err',
  'status': status,
  'code': code,
  'request_id': 'r1',
};

class Harness {
  Harness(FakeHandler handler, {DateTime? now})
    : clock = now ?? DateTime.utc(2030, 1, 1),
      adapter = FakeAdapter(handler),
      tokens = TokenStore.memory(),
      api = ApiClient(baseUrl: 'https://api.test') {
    api.dio.httpClientAdapter = adapter;
    repo = AuthRepository(api: api, tokens: tokens, now: () => clock);
    api.dio.interceptors.add(
      AuthInterceptor(
        dio: api.dio,
        tokens: tokens,
        refresh: repo.refresh,
        now: () => clock,
      ),
    );
  }

  DateTime clock;
  final FakeAdapter adapter;
  final TokenStore tokens;
  final ApiClient api;
  late final AuthRepository repo;

  Future<void> signIn(String access, String refresh, {int exp = 900}) =>
      tokens.save(
        TokenPair.fromJson(tokenJson(access, refresh, exp: exp)),
        now: clock,
      );
}
