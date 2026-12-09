import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/api/api_client.dart';
import 'package:teamhub_app/api/api_exception.dart';
import 'package:teamhub_app/features/ai/data/mcp_models.dart';
import 'package:teamhub_app/features/ai/data/mcp_tokens_repository.dart';

import '../../support/fakes.dart';

Map<String, dynamic> tokenJson(String id, {String? lastUsed}) => {
  'id': id,
  'name': 'claude-desktop',
  'prefix': 'mcp_ab12',
  'created_at': '2030-01-01T10:00:00Z',
  'last_used_at': lastUsed,
  'expires_at': null,
};

void main() {
  late FakeAdapter adapter;
  late McpTokensRepository repo;

  void useHandler(FakeHandler handler) {
    adapter = FakeAdapter(handler);
    final api = ApiClient(baseUrl: 'https://api.test')
      ..dio.httpClientAdapter = adapter;
    repo = McpTokensRepository(api);
  }

  test('list follows next_cursor to the end', () async {
    useHandler((o) {
      if (o.queryParameters['cursor'] == null) {
        return jsonBody({
          'items': [tokenJson('t1')],
          'next_cursor': 'c2',
        });
      }
      return jsonBody({
        'items': [tokenJson('t2', lastUsed: '2030-01-02T10:00:00Z')],
        'next_cursor': null,
      });
    });

    final tokens = await repo.list();

    expect(tokens.map((t) => t.id), ['t1', 't2']);
    expect(tokens.last.lastUsedAt, DateTime.utc(2030, 1, 2, 10));
    expect(tokens.first.lastUsedAt, isNull);
    expect(adapter.requests.first.path, '/v1/me/mcp-tokens');
    expect(adapter.requests.first.method, 'GET');
  });

  test('create posts the body without expires_at when there is none', () async {
    useHandler(
      (o) => jsonBody({...tokenJson('t1'), 'token': 'mcp_SECRET'}, 201),
    );

    final created = await repo.create(
      const McpTokenCreate(name: 'claude-desktop'),
    );

    final sent = adapter.requests.single;
    expect(sent.method, 'POST');
    expect(sent.path, '/v1/me/mcp-tokens');
    expect(sent.data, {'name': 'claude-desktop'});
    expect(created.secret, 'mcp_SECRET');
    expect(created.token.id, 't1');
  });

  test('create sends expires_at when given', () async {
    useHandler((o) => jsonBody({...tokenJson('t1'), 'token': 'x'}, 201));
    final when = DateTime.utc(2031, 1, 1);

    await repo.create(McpTokenCreate(name: 'n', expiresAt: when));

    expect(
      (adapter.requests.single.data as Map)['expires_at'],
      when.toIso8601String(),
    );
  });

  test('the secret is not part of toString', () async {
    useHandler(
      (o) => jsonBody({...tokenJson('t1'), 'token': 'mcp_TOPSECRET'}, 201),
    );
    final created = await repo.create(const McpTokenCreate(name: 'n'));
    expect(created.toString(), isNot(contains('mcp_TOPSECRET')));
  });

  test('revoke sends DELETE on the token path and accepts 204', () async {
    useHandler((o) => ResponseBody.fromString('', 204));

    await repo.revoke('t1');

    final sent = adapter.requests.single;
    expect(sent.method, 'DELETE');
    expect(sent.path, '/v1/me/mcp-tokens/t1');
  });

  test('a 404 on revoke surfaces as ApiException', () async {
    useHandler((o) => jsonBody(problem(404, 'not_found'), 404));
    await expectLater(
      repo.revoke('gone'),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 404)),
    );
  });
}
