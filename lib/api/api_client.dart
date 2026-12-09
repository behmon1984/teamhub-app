import 'package:dio/dio.dart';

import '../config.dart';
import 'api_exception.dart';
import 'endpoints.dart';
import 'models.dart';

/// Extra key read by the auth interceptor.
const kRequiresAuthExtra = 'requiresAuth';

/// dio wrapper. All calls go through [send]; only [ApiException] escapes.
class ApiClient {
  ApiClient({String? baseUrl, Dio? dio})
    : dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: baseUrl ?? AppConfig.apiBaseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 30),
              contentType: Headers.jsonContentType,
              responseType: ResponseType.json,
              headers: {
                'Accept': 'application/json, application/problem+json',
                'Accept-Language': 'en',
              },
            ),
          );

  /// Exposed for interceptor registration and tests (`httpClientAdapter`).
  final Dio dio;

  Future<Response<dynamic>> send(
    Endpoint endpoint, {
    Map<String, String> pathParams = const {},
    Map<String, dynamic>? query,
    Object? data,
  }) async {
    try {
      return await dio.request<dynamic>(
        endpoint.resolve(pathParams),
        data: data,
        queryParameters: query,
        options: Options(
          method: endpoint.method,
          extra: {kRequiresAuthExtra: endpoint.requiresAuth},
        ),
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// [send] and cast the body to a JSON object.
  Future<Map<String, dynamic>> sendForJson(
    Endpoint endpoint, {
    Map<String, String> pathParams = const {},
    Map<String, dynamic>? query,
    Object? data,
  }) async {
    final r = await send(
      endpoint,
      pathParams: pathParams,
      query: query,
      data: data,
    );
    final body = r.data;
    if (body is Map<String, dynamic>) return body;
    throw ApiException(
      status: r.statusCode,
      code: ErrorCode.unknown,
      message: kInvalidResponseMessage,
    );
  }

  /// [sendForJson] and parse the body with [parse]. A parse failure
  /// (TypeError, FormatException, CheckedFromJsonException, ...) becomes an
  /// [ApiException] with [ErrorCode.unknown]; raw parse errors never escape.
  Future<T> sendFor<T>(
    Endpoint endpoint,
    T Function(Map<String, dynamic> json) parse, {
    Map<String, String> pathParams = const {},
    Map<String, dynamic>? query,
    Object? data,
  }) async {
    final json = await sendForJson(
      endpoint,
      pathParams: pathParams,
      query: query,
      data: data,
    );
    return guardParse(() => parse(json));
  }
}

/// Diagnostic message of an unparseable server response. Never shown: the UI
/// maps errors by code.
const kInvalidResponseMessage = 'Invalid response from server';

/// Runs [parse]; any thrown error other than [ApiException] is mapped to an
/// [ApiException] ([ErrorCode.unknown]).
T guardParse<T>(T Function() parse) {
  try {
    return parse();
  } on ApiException {
    rethrow;
  } on Object {
    throw const ApiException(
      status: null,
      code: ErrorCode.unknown,
      message: kInvalidResponseMessage,
    );
  }
}
