import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/features/ai/data/mcp_info.dart';
import 'package:yaml/yaml.dart';

/// [McpInfo] is a copy of the contract's `x-mcp` extension; this fails when
/// the two drift apart.
void main() {
  final spec = loadYaml(File('contract/openapi.yaml').readAsStringSync());
  final xMcp = (spec as YamlMap)['x-mcp'] as YamlMap;

  test('path, transport and auth match x-mcp', () {
    expect(McpInfo.path, xMcp['path']);
    expect(McpInfo.transport, xMcp['transport']);
    expect(xMcp['auth'] as String, contains(McpInfo.authScheme));
    expect(McpInfo.authHeaderName, 'Authorization');
  });

  test('tools and write tools match x-mcp', () {
    expect(McpInfo.tools, [...(xMcp['tools'] as YamlList).cast<String>()]);
    expect(
      McpInfo.writeTools,
      (xMcp['write_tools'] as YamlList).cast<String>().toSet(),
    );
  });

  test('url is the API base url plus the MCP path, without a double slash', () {
    expect(McpInfo.url, endsWith('/mcp'));
    expect(McpInfo.url.contains('//mcp'), isFalse);
  });

  test('header template never contains a real token', () {
    expect(McpInfo.headerTemplate, 'Authorization: Bearer <توکن>');
  });
}
