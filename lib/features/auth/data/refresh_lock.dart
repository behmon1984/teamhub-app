import 'refresh_lock_stub.dart'
    if (dart.library.js_interop) 'refresh_lock_web.dart'
    as impl;

/// Cross-tab mutual exclusion for the token refresh (web only).
///
/// The refresh token is one-time use and reuse revokes the whole session
/// family, so two tabs must never refresh at the same time.
abstract class RefreshLock {
  /// Runs [body] while holding the lock; other holders wait their turn.
  Future<T> run<T>(Future<T> Function() body);
}

/// The browser lock (Web Locks API) on web; null elsewhere (Android keeps the
/// plain in-process single-flight).
RefreshLock? createWebRefreshLock() => impl.createWebRefreshLock();
