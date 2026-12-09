import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/api/api_client.dart';
import 'package:teamhub_app/api/models.dart';
import 'package:teamhub_app/api/token_store.dart';
import 'package:teamhub_app/features/auth/data/auth_repository.dart';
import 'package:teamhub_app/features/auth/data/refresh_lock.dart';

import 'support/fakes.dart';

/// In-process stand-in for the browser lock: one holder at a time.
class FakeLock implements RefreshLock {
  Future<void> _tail = Future.value();

  @override
  Future<T> run<T>(Future<T> Function() body) {
    final result = _tail.then((_) => body());
    _tail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}

void main() {
  final now = DateTime.utc(2030, 1, 1);

  /// Two "tabs": own cache + own repository, one shared storage and lock.
  Future<
    ({
      AuthRepository a,
      AuthRepository b,
      TokenStore tokensA,
      TokenStore tokensB,
      FakeAdapter adapter,
    })
  >
  twoTabs() async {
    final kv = MemoryKeyValueStore();
    final lock = FakeLock();
    final adapter = FakeAdapter((o) async {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      return jsonBody(tokenJson('new-access', 'new-refresh'));
    });
    AuthRepository tab(TokenStore t) {
      final api = ApiClient(baseUrl: 'https://api.test')
        ..dio.httpClientAdapter = adapter;
      return AuthRepository(
        api: api,
        tokens: t,
        now: () => now,
        refreshLock: lock,
      );
    }

    final ta = TokenStore(kv);
    final tb = TokenStore(kv);
    await ta.save(TokenPair.fromJson(tokenJson('old-a', 'old-r')), now: now);
    await ta.read();
    await tb.read(); // both tabs cache the old tokens
    return (a: tab(ta), b: tab(tb), tokensA: ta, tokensB: tb, adapter: adapter);
  }

  test('second tab skips the refresh when the first already rotated', () async {
    final t = await twoTabs();
    await Future.wait([t.a.refresh(), t.b.refresh()]);

    expect(t.adapter.count('/v1/auth/refresh'), 1);
    expect((await t.tokensA.read())!.refreshToken, 'new-refresh');
    // tab B never called the network but now holds the rotated tokens
    expect((await t.tokensB.read())!.refreshToken, 'new-refresh');
    expect((await t.tokensB.read())!.accessToken, 'new-access');
  });

  test('a lone tab still refreshes through the lock', () async {
    final t = await twoTabs();
    await t.a.refresh();
    expect(t.adapter.count('/v1/auth/refresh'), 1);
    expect(t.adapter.requests.single.data, {'refresh_token': 'old-r'});
  });

  test(
    'tokens cleared by another tab -> unauthenticated, no request',
    () async {
      final t = await twoTabs();
      await t.tokensA.clear(); // shared storage now empty
      await expectLater(t.b.refresh(), throwsA(anything));
      expect(t.adapter.count('/v1/auth/refresh'), 0);
    },
  );
}
