import 'dart:io' show SocketException;

import 'package:dio/dio.dart';

import 'models.dart';

/// The only error type that leaves `lib/api`. Switch on [code], never on
/// [message].
class ApiException implements Exception {
  const ApiException({
    required this.status,
    required this.code,
    required this.message,
    this.details,
    this.retryAfterSeconds,
  });

  /// No HTTP response (offline, DNS, TLS, timeout, cancelled).
  const ApiException.network([this.message = 'network error'])
    : status = null,
      code = ErrorCode.network,
      details = null,
      retryAfterSeconds = null;

  /// HTTP status, null for [ErrorCode.network].
  final int? status;
  final ErrorCode code;
  final String message;

  /// Field errors of a `validation_error`.
  final List<FieldError>? details;

  /// `Retry-After` header (seconds) of a 429, when present.
  final int? retryAfterSeconds;

  bool get isNetwork => code == ErrorCode.network;

  /// Credentials are definitively unusable (not a transient failure).
  bool get isAuthFailure => status == 400 || status == 401;

  /// Maps anything dio throws. Never returns the raw [DioException].
  static ApiException fromDio(DioException e) {
    final inner = e.error;
    if (inner is ApiException) return inner;

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
      case DioExceptionType.transformTimeout:
        return ApiException.network(e.type.name);
      case DioExceptionType.badResponse:
        return _fromResponse(e.response);
      case DioExceptionType.unknown:
        if (e.response != null) return _fromResponse(e.response);
        if (inner is SocketException) {
          return ApiException.network(inner.message);
        }
        return ApiException.network(inner?.runtimeType.toString() ?? 'unknown');
    }
  }

  static ApiException _fromResponse(Response<dynamic>? r) {
    final status = r?.statusCode;
    final body = r?.data;
    final retryAfter = int.tryParse(r?.headers.value('retry-after') ?? '');
    if (body is Map<String, dynamic>) {
      try {
        final err = ApiError.fromJson(body);
        return ApiException(
          status: status ?? err.status,
          code: err.code ?? ErrorCode.unknown,
          message: err.detail ?? err.title ?? 'HTTP $status',
          details: err.errors,
          retryAfterSeconds: retryAfter,
        );
      } on Object {
        // fall through to the generic mapping
      }
    }
    return ApiException(
      status: status,
      code: ErrorCode.unknown,
      message: r?.statusMessage ?? 'HTTP $status',
      retryAfterSeconds: retryAfter,
    );
  }

  @override
  String toString() => 'ApiException($status, ${code.name}, $message)';
}
