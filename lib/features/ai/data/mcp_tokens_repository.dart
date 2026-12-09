import '../../../api/api_client.dart';
import '../../../api/endpoints.dart';
import '../../../api/pagination.dart';
import 'mcp_models.dart';

/// MCP tokens of the signed-in user. Every failure is an `ApiException`.
class McpTokensRepository {
  McpTokensRepository(this._api, {this.pageSize = 100});

  final ApiClient _api;

  /// `limit` sent with every list call (contract: 1..100).
  final int pageSize;

  /// All my tokens, following `next_cursor` to the end.
  Future<List<McpToken>> list() {
    return fetchAllPages<McpToken>((cursor) async {
      return _api.sendFor(
        Endpoints.mcpTokens,
        (json) => CursorPage.fromJson(json, McpToken.fromJson),
        query: <String, dynamic>{'limit': pageSize, 'cursor': ?cursor},
      );
    });
  }

  /// Creates a token. The returned [McpTokenCreated.secret] is shown once.
  Future<McpTokenCreated> create(McpTokenCreate input) {
    return _api.sendFor(
      Endpoints.createMcpToken,
      McpTokenCreated.fromJson,
      data: input.toJson(),
    );
  }

  /// Revokes a token (204).
  Future<void> revoke(String tokenId) async {
    await _api.send(
      Endpoints.revokeMcpToken,
      pathParams: {'token_id': tokenId},
    );
  }
}
