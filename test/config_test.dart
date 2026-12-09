import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/config.dart';

void main() {
  test('a defined API URL wins in every build mode', () {
    for (final release in [true, false]) {
      expect(
        AppConfig.resolveApiBaseUrl('https://host.example', release: release),
        'https://host.example',
      );
    }
  });

  test('without a defined URL, non-release builds use localhost', () {
    expect(
      AppConfig.resolveApiBaseUrl('', release: false),
      'http://localhost:8000',
    );
  });

  test('without a defined URL, release builds have none', () {
    expect(AppConfig.resolveApiBaseUrl('', release: true), '');
  });

  test('wss URL is derived from https base', () {
    expect(
      AppConfig.wsUrlFor('https://api.example.com'),
      'wss://api.example.com/ws',
    );
  });

  test('ws URL is derived from http base with port', () {
    expect(
      AppConfig.wsUrlFor('http://localhost:8000'),
      'ws://localhost:8000/ws',
    );
  });

  test('trailing slash and path prefix are handled', () {
    expect(
      AppConfig.wsUrlFor('https://host.example/api/'),
      'wss://host.example/api/ws',
    );
  });
}
