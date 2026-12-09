import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/api/endpoints.dart';
import 'package:yaml/yaml.dart';

void main() {
  final spec = loadYaml(File('contract/openapi.yaml').readAsStringSync());
  final paths = spec['paths'] as YamlMap;

  test('every Endpoint exists in the contract with its method', () {
    expect(Endpoints.all, isNotEmpty);
    for (final e in Endpoints.all) {
      final item = paths[e.path];
      expect(item, isNotNull, reason: 'missing path ${e.path}');
      expect(
        (item as YamlMap).containsKey(e.method.toLowerCase()),
        isTrue,
        reason: 'missing method for $e',
      );
    }
  });

  test('requiresAuth matches the contract security', () {
    for (final e in Endpoints.all) {
      final op = (paths[e.path] as YamlMap)[e.method.toLowerCase()] as YamlMap;
      final security = op['security'];
      final isPublic = security is YamlList && security.isEmpty;
      expect(e.requiresAuth, !isPublic, reason: '$e');
    }
  });

  // The 1.1 endpoint is kept out of [Endpoints.all] while the vendored
  // contract is 1.0; this fails as soon as it is re-vendored.
  test('authMethods is checked once the contract has it', () {
    expect(
      Endpoints.all.contains(Endpoints.authMethods),
      paths.containsKey(Endpoints.authMethods.path),
    );
  });
}
