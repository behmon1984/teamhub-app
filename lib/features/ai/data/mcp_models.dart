// Wire models for MCP tokens (`/v1/me/mcp-tokens`). Field names on the wire
// are exactly the contract's (snake_case); Dart names are camelCase.
import 'package:json_annotation/json_annotation.dart';

part 'mcp_models.g.dart';

/// `components.schemas.McpToken`. Never carries the secret.
@JsonSerializable(fieldRename: FieldRename.snake)
class McpToken {
  const McpToken({
    required this.id,
    required this.name,
    required this.prefix,
    this.createdAt,
    this.lastUsedAt,
    this.expiresAt,
  });

  factory McpToken.fromJson(Map<String, dynamic> json) =>
      _$McpTokenFromJson(json);

  final String id;
  final String name;

  /// First characters of the token, for recognition.
  final String prefix;
  final DateTime? createdAt;
  final DateTime? lastUsedAt;
  final DateTime? expiresAt;

  Map<String, dynamic> toJson() => _$McpTokenToJson(this);
}

/// `components.schemas.McpTokenCreate` (request body of POST).
@JsonSerializable(fieldRename: FieldRename.snake, includeIfNull: false)
class McpTokenCreate {
  const McpTokenCreate({required this.name, this.expiresAt});

  factory McpTokenCreate.fromJson(Map<String, dynamic> json) =>
      _$McpTokenCreateFromJson(json);

  /// 1..80 characters.
  final String name;
  final DateTime? expiresAt;

  Map<String, dynamic> toJson() => _$McpTokenCreateToJson(this);
}

/// `components.schemas.McpTokenCreated`: the token metadata plus the plaintext
/// [secret], which the server returns exactly once. Hand-written because the
/// contract builds it with `allOf`.
class McpTokenCreated {
  const McpTokenCreated({required this.token, required this.secret});

  factory McpTokenCreated.fromJson(Map<String, dynamic> json) =>
      McpTokenCreated(
        token: McpToken.fromJson(json),
        secret: json['token'] as String,
      );

  final McpToken token;

  /// The plaintext bearer token. Keep it in memory only for the one dialog
  /// that shows it; never log, persist or put it in provider state.
  final String secret;

  /// Deliberately omits [secret].
  @override
  String toString() => 'McpTokenCreated(id: ${token.id})';
}
