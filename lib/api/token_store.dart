import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'models.dart';

/// Tokens of the current session.
class StoredTokens {
  const StoredTokens({
    required this.accessToken,
    required this.accessExpiresAt,
    required this.refreshToken,
    required this.refreshExpiresAt,
    required this.sessionId,
  });

  final String accessToken;
  final DateTime accessExpiresAt;
  final String refreshToken;
  final DateTime refreshExpiresAt;
  final String sessionId;
}

/// Minimal async key/value surface so tests can swap the backend.
abstract class KeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class MemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> _data = {};

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;

  @override
  Future<void> delete(String key) async => _data.remove(key);
}

class SecureKeyValueStore implements KeyValueStore {
  SecureKeyValueStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// Persists the session tokens. Reads are served from an in-memory cache after
/// the first load so interceptors can check expiry cheaply.
///
/// NOTE: on web, flutter_secure_storage ends up in browser storage
/// (localStorage, WebCrypto-wrapped but readable by script on this origin).
/// This is accepted for this internal tool.
class TokenStore {
  TokenStore([KeyValueStore? backend]) : _kv = backend ?? SecureKeyValueStore();

  /// In-memory only (tests).
  TokenStore.memory() : _kv = MemoryKeyValueStore();

  static const _kAccess = 'access_token';
  static const _kAccessExp = 'access_expires_at';
  static const _kRefresh = 'refresh_token';
  static const _kRefreshExp = 'refresh_expires_at';
  static const _kSession = 'session_id';

  final KeyValueStore _kv;
  StoredTokens? _cache;
  bool _loaded = false;

  /// Re-reads the persisted tokens, bypassing the cache (another browser tab
  /// may have rotated them).
  Future<StoredTokens?> reload() {
    _loaded = false;
    _cache = null;
    return read();
  }

  Future<StoredTokens?> read() async {
    if (_loaded) return _cache;
    try {
      final access = await _kv.read(_kAccess);
      final accessExp = await _kv.read(_kAccessExp);
      final refresh = await _kv.read(_kRefresh);
      final refreshExp = await _kv.read(_kRefreshExp);
      final session = await _kv.read(_kSession);
      final aExp = accessExp == null ? null : DateTime.tryParse(accessExp);
      final rExp = refreshExp == null ? null : DateTime.tryParse(refreshExp);
      if (access != null &&
          refresh != null &&
          session != null &&
          aExp != null &&
          rExp != null) {
        _cache = StoredTokens(
          accessToken: access,
          accessExpiresAt: aExp,
          refreshToken: refresh,
          refreshExpiresAt: rExp,
          sessionId: session,
        );
      }
    } on Object {
      _cache = null;
    }
    _loaded = true;
    return _cache;
  }

  Future<void> save(TokenPair pair, {required DateTime now}) async {
    final t = StoredTokens(
      accessToken: pair.accessToken,
      accessExpiresAt: now.add(Duration(seconds: pair.expiresIn)),
      refreshToken: pair.refreshToken,
      refreshExpiresAt: pair.refreshExpiresAt,
      sessionId: pair.sessionId,
    );
    _cache = t;
    _loaded = true;
    await _kv.write(_kAccess, t.accessToken);
    await _kv.write(_kAccessExp, t.accessExpiresAt.toUtc().toIso8601String());
    await _kv.write(_kRefresh, t.refreshToken);
    await _kv.write(_kRefreshExp, t.refreshExpiresAt.toUtc().toIso8601String());
    await _kv.write(_kSession, t.sessionId);
  }

  Future<void> clear() async {
    _cache = null;
    _loaded = true;
    for (final k in [
      _kAccess,
      _kAccessExp,
      _kRefresh,
      _kRefreshExp,
      _kSession,
    ]) {
      try {
        await _kv.delete(k);
      } on Object {
        // best effort; the cache is already cleared
      }
    }
  }
}
