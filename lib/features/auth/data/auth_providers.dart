import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../api/api_client.dart';
import '../../../api/auth_interceptor.dart';
import '../../../api/realtime/realtime_client.dart';
import '../../../api/token_store.dart';
import '../../../config.dart';
import '../../../ui/l10n.dart';
import 'auth_controller.dart';
import 'auth_repository.dart';

final tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore());

final apiClientProvider = Provider<ApiClient>((ref) {
  final api = ApiClient();
  // The server is told the UI language; the client is not recreated.
  ref.listen(
    localeProvider,
    (_, locale) =>
        api.dio.options.headers['Accept-Language'] = locale.languageCode,
    fireImmediately: true,
  );
  return api;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final api = ref.watch(apiClientProvider);
  final tokens = ref.watch(tokenStoreProvider);
  final repo = AuthRepository(api: api, tokens: tokens);
  api.dio.interceptors.add(
    AuthInterceptor(dio: api.dio, tokens: tokens, refresh: repo.refresh),
  );
  return repo;
});

/// Runs while signed in, stops on sign-out.
final realtimeClientProvider = Provider<RealtimeClient>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  final client = RealtimeClient(
    url: Uri.parse(AppConfig.wsUrl),
    accessToken: () async => (await repo.tokens.read())?.accessToken,
    refresh: repo.refresh,
  );
  ref.listen<AuthState>(authControllerProvider, (_, next) {
    if (next is AuthSignedIn) {
      client.start();
    } else {
      client.stop();
    }
  }, fireImmediately: true);
  ref.onDispose(client.dispose);
  return client;
});
