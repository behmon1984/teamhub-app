import '../../../config.dart';
import '../../../ui/l10n.dart';

/// Connection facts of the TeamHub MCP server, copied from the contract's
/// `x-mcp` extension (`contract/openapi.yaml`). `test/features/ai/mcp_info_test.dart`
/// fails if these drift from the contract.
abstract final class McpInfo {
  /// `x-mcp.path`: appended to the API base URL.
  static const path = '/mcp';

  /// `x-mcp.transport`.
  static const transport = 'Streamable HTTP';

  /// `x-mcp.auth`: bearer MCP token, sent in the Authorization header.
  static const authHeaderName = 'Authorization';
  static const authScheme = 'Bearer';

  /// Full server URL for the current build (`--dart-define=TEAMHUB_API_URL`).
  static String get url {
    final base = AppConfig.apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    return '$base$path';
  }

  /// The header line to paste into a client, with a placeholder for the token.
  /// Never contains a real token.
  static String get headerTemplate =>
      '$authHeaderName: $authScheme <${l10n.mcpTokenPlaceholder}>';

  /// `x-mcp.tools` (names as the server exposes them).
  static const tools = <String>[
    'list_projects',
    'get_progress',
    'list_messages',
    'post_message',
    'reply',
    'list_bug_reports',
    'create_task_from_message',
    'assign_task',
    'update_status',
    'weekly_digest',
  ];

  /// `x-mcp.write_tools`: annotated as non-read-only by the server.
  static const writeTools = <String>{
    'post_message',
    'reply',
    'create_task_from_message',
    'assign_task',
    'update_status',
  };
}
