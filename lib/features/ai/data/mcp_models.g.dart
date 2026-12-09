// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mcp_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

McpToken _$McpTokenFromJson(Map<String, dynamic> json) => McpToken(
  id: json['id'] as String,
  name: json['name'] as String,
  prefix: json['prefix'] as String,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  lastUsedAt: json['last_used_at'] == null
      ? null
      : DateTime.parse(json['last_used_at'] as String),
  expiresAt: json['expires_at'] == null
      ? null
      : DateTime.parse(json['expires_at'] as String),
);

Map<String, dynamic> _$McpTokenToJson(McpToken instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'prefix': instance.prefix,
  'created_at': instance.createdAt?.toIso8601String(),
  'last_used_at': instance.lastUsedAt?.toIso8601String(),
  'expires_at': instance.expiresAt?.toIso8601String(),
};

McpTokenCreate _$McpTokenCreateFromJson(Map<String, dynamic> json) =>
    McpTokenCreate(
      name: json['name'] as String,
      expiresAt: json['expires_at'] == null
          ? null
          : DateTime.parse(json['expires_at'] as String),
    );

Map<String, dynamic> _$McpTokenCreateToJson(McpTokenCreate instance) =>
    <String, dynamic>{
      'name': instance.name,
      'expires_at': ?instance.expiresAt?.toIso8601String(),
    };
