import 'package:flutter/foundation.dart' show kReleaseMode;

/// Build-time configuration.
///
/// Point a build at your server with
/// `--dart-define=TEAMHUB_API_URL=https://host`.
abstract final class AppConfig {
  /// Used by non-release builds when `TEAMHUB_API_URL` is not set.
  static const String localApiBaseUrl = 'http://localhost:8000';

  /// Empty in a release build made without `TEAMHUB_API_URL`; `main` then shows
  /// an error screen instead of the app.
  static final String apiBaseUrl = resolveApiBaseUrl(
    const String.fromEnvironment('TEAMHUB_API_URL'),
    release: kReleaseMode,
  );

  static String resolveApiBaseUrl(String defined, {required bool release}) {
    if (defined.isNotEmpty) return defined;
    return release ? '' : localApiBaseUrl;
  }

  /// WebSocket URL derived from [apiBaseUrl]: `https` -> `wss`, `http` -> `ws`,
  /// path `/ws`.
  static String get wsUrl => wsUrlFor(apiBaseUrl);

  static String wsUrlFor(String baseUrl) {
    final uri = Uri.parse(baseUrl);
    final scheme = uri.scheme == 'http' ? 'ws' : 'wss';
    final basePath = uri.path.endsWith('/')
        ? uri.path.substring(0, uri.path.length - 1)
        : uri.path;
    return uri.replace(scheme: scheme, path: '$basePath/ws').toString();
  }
}
