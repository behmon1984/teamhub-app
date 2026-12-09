import 'package:dio/dio.dart';

import 'api_client.dart';
import 'api_exception.dart';
import 'token_store.dart';

const _kRetriedExtra = 'authRetried';

/// Adds the bearer token, refreshes proactively (<60 s left) and on a 401
/// does ONE shared refresh, then retries the original request once.
///
/// [refresh] must be single-flight (AuthRepository.refresh is): the refresh
/// token is one-time use, two parallel refreshes would revoke the session.
/// Tokens are never logged.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.dio,
    required this.tokens,
    required this.refresh,
    DateTime Function()? now,
    this.refreshMargin = const Duration(seconds: 60),
  }) : _now = now ?? DateTime.now;

  final Dio dio;
  final TokenStore tokens;
  final Future<void> Function() refresh;
  final Duration refreshMargin;
  final DateTime Function() _now;

  static bool _requiresAuth(RequestOptions o) =>
      o.extra[kRequiresAuthExtra] != false;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_requiresAuth(options)) return handler.next(options);
    try {
      var t = await tokens.read();
      if (t != null && t.accessExpiresAt.difference(_now()) <= refreshMargin) {
        try {
          await refresh();
        } on ApiException catch (e) {
          // Credentials dead: fail. Transient (network): try the old token.
          if (e.isAuthFailure) {
            return handler.reject(_wrap(options, e));
          }
        }
        t = await tokens.read();
      }
      if (t != null) {
        options.headers['Authorization'] = 'Bearer ${t.accessToken}';
      }
      handler.next(options);
    } on Object catch (e) {
      handler.reject(
        _wrap(options, ApiException.network(e.runtimeType.toString())),
      );
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final o = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        !_requiresAuth(o) ||
        o.extra[_kRetriedExtra] == true) {
      return handler.next(err);
    }
    try {
      final sent = (o.headers['Authorization'] as String?)?.replaceFirst(
        'Bearer ',
        '',
      );
      final current = await tokens.read();
      // Someone else already refreshed since this request was sent: just retry.
      if (current == null || current.accessToken == sent) {
        await refresh();
      }
      final fresh = await tokens.read();
      if (fresh == null) return handler.next(err);
      final retry = o.copyWith(
        headers: {...o.headers, 'Authorization': 'Bearer ${fresh.accessToken}'},
        extra: {...o.extra, _kRetriedExtra: true},
      );
      handler.resolve(await dio.fetch<dynamic>(retry));
    } on DioException catch (e) {
      handler.reject(e);
    } on ApiException catch (e) {
      handler.reject(_wrap(o, e));
    } on Object catch (e) {
      handler.reject(_wrap(o, ApiException.network(e.runtimeType.toString())));
    }
  }

  DioException _wrap(RequestOptions o, ApiException e) =>
      DioException(requestOptions: o, error: e, type: DioExceptionType.unknown);
}
