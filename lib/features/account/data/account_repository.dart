import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../api/api_client.dart';
import '../../../api/endpoints.dart';
import '../../../api/models.dart';
import '../../auth/data/auth_providers.dart';

class AccountRepository {
  AccountRepository(this._api);

  final ApiClient _api;

  Future<Me> getMe() => _api.sendFor(Endpoints.me, Me.fromJson);

  Future<Me> updateMe(MePatch patch) =>
      _api.sendFor(Endpoints.updateMe, Me.fromJson, data: patch.toJson());

  Future<List<DeviceSession>> listSessions() => _api.sendFor(
    Endpoints.listSessions,
    (json) => (json['items'] as List<dynamic>)
        .map((e) => DeviceSession.fromJson(e as Map<String, dynamic>))
        .toList(),
  );

  Future<void> revokeSession(String id) async {
    await _api.send(Endpoints.revokeSession, pathParams: {'session_id': id});
  }
}

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => AccountRepository(ref.watch(apiClientProvider)),
);

final meProvider = FutureProvider.autoDispose<Me>(
  (ref) => ref.watch(accountRepositoryProvider).getMe(),
);

final sessionsProvider = FutureProvider.autoDispose<List<DeviceSession>>(
  (ref) => ref.watch(accountRepositoryProvider).listSessions(),
);

/// Theme mode, persisted locally (the ONE preference kept in
/// shared_preferences).
final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

class ThemeModeController extends Notifier<ThemeMode> {
  static const prefsKey = 'theme_mode';

  @override
  ThemeMode build() {
    _load();
    return ThemeMode.system;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(prefsKey);
    final mode = ThemeMode.values.where((m) => m.name == saved).firstOrNull;
    if (mode != null && ref.mounted) state = mode;
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefsKey, mode.name);
  }
}
