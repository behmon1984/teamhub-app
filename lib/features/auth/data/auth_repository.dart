import 'dart:async';

import '../../../api/api_client.dart';
import '../../../api/api_exception.dart';
import '../../../api/endpoints.dart';
import '../../../api/models.dart';
import '../../../api/token_store.dart';
import 'refresh_lock.dart';

class AuthRepository {
  AuthRepository({
    required this._api,
    required this._tokens,
    DateTime Function()? now,
    RefreshLock? refreshLock,
  }) : _now = now ?? DateTime.now,
       _lock = refreshLock ?? createWebRefreshLock();

  final ApiClient _api;

  /// Cross-tab lock (web only; null on Android and in VM tests).
  final RefreshLock? _lock;
  final TokenStore _tokens;
  final DateTime Function() _now;

  final _sessionEnded = StreamController<void>.broadcast();
  Future<void>? _refreshInFlight;

  /// Fires when the refresh token was rejected and local tokens were cleared.
  Stream<void> get sessionEnded => _sessionEnded.stream;

  TokenStore get tokens => _tokens;

  /// Enabled login methods, most preferred first (may be empty).
  Future<List<AuthMethod>> authMethods() async {
    final result = await _api.sendFor(
      Endpoints.authMethods,
      AuthMethods.fromJson,
    );
    return result.known;
  }

  /// [identifier] is a normalised phone or email, according to [method].
  Future<OtpSendAccepted> sendOtp(AuthMethod method, String identifier) async {
    return _api.sendFor(
      Endpoints.otpSend,
      OtpSendAccepted.fromJson,
      data: OtpSend(
        phone: method == AuthMethod.phone ? identifier : null,
        email: method == AuthMethod.email ? identifier : null,
      ).toJson(),
    );
  }

  /// Verifies the code, persists the tokens and returns the signed-in user.
  Future<Me> verifyOtp(
    AuthMethod method,
    String identifier,
    String code, {
    String? deviceName,
  }) async {
    final pair = await _api.sendFor(
      Endpoints.otpVerify,
      TokenPair.fromJson,
      data: OtpVerify(
        phone: method == AuthMethod.phone ? identifier : null,
        email: method == AuthMethod.email ? identifier : null,
        code: code,
        deviceName: deviceName,
      ).toJson(),
    );
    await _tokens.save(pair, now: _now());
    return pair.user;
  }

  /// Rotates the tokens. Single-flight: concurrent callers (interceptor,
  /// realtime) share one request, because the refresh token is one-time use
  /// and reuse revokes the whole session family.
  ///
  /// 400/401 -> tokens cleared, [sessionEnded] fires, the error is rethrown.
  /// Network errors keep the tokens.
  Future<void> refresh() {
    return _refreshInFlight ??= _doRefresh().whenComplete(
      () => _refreshInFlight = null,
    );
  }

  Future<void> _doRefresh() async {
    final current = await _tokens.read();
    if (current == null) {
      throw const ApiException(
        status: 401,
        code: ErrorCode.unauthenticated,
        message: 'no session',
      );
    }
    final lock = _lock;
    if (lock == null) return _rotate(current);
    // Another tab may be refreshing right now. Wait for the lock, then re-read
    // the stored tokens: if they changed, that tab already rotated them and
    // reusing the old refresh token would revoke the whole session.
    await lock.run(() async {
      final stored = await _tokens.reload();
      if (stored == null) {
        throw const ApiException(
          status: 401,
          code: ErrorCode.unauthenticated,
          message: 'no session',
        );
      }
      if (stored.refreshToken != current.refreshToken) return;
      await _rotate(stored);
    });
  }

  Future<void> _rotate(StoredTokens current) async {
    try {
      final pair = await _api.sendFor(
        Endpoints.refresh,
        TokenPair.fromJson,
        data: RefreshRequest(refreshToken: current.refreshToken).toJson(),
      );
      await _tokens.save(pair, now: _now());
    } on ApiException catch (e) {
      if (e.isAuthFailure) {
        await expireSession();
      }
      rethrow;
    }
  }

  /// Clears local tokens and notifies listeners.
  Future<void> expireSession() async {
    await _tokens.clear();
    _sessionEnded.add(null);
  }

  /// Always clears local tokens, even if the call fails.
  Future<void> logout() async {
    try {
      await _api.send(Endpoints.logout);
    } on ApiException {
      // local sign-out must not depend on the server
    } finally {
      await _tokens.clear();
    }
  }

  Future<Me> me() => _api.sendFor(Endpoints.me, Me.fromJson);
}
