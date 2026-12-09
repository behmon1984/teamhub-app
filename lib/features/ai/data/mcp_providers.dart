import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_controller.dart';
import '../../auth/data/auth_providers.dart';
import 'mcp_models.dart';
import 'mcp_tokens_repository.dart';

/// API failures are shown with a retry button, not retried silently.
Duration? _noRetry(int retryCount, Object error) => null;

final mcpTokensRepositoryProvider = Provider<McpTokensRepository>(
  (ref) => McpTokensRepository(ref.watch(apiClientProvider)),
);

/// My MCP tokens (no secrets). Refresh after create / revoke with
/// `ref.invalidate(mcpTokensProvider)`.
final mcpTokensProvider = FutureProvider<List<McpToken>>((ref) {
  if (ref.watch(authControllerProvider) is! AuthSignedIn) {
    return const <McpToken>[];
  }
  return ref.watch(mcpTokensRepositoryProvider).list();
}, retry: _noRetry);
