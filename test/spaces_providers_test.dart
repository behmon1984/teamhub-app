import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/features/spaces/data/spaces_providers.dart';

import 'support/fakes.dart';
import 'support/spaces_fakes.dart';

const _s1 = '00000000-0000-0000-0000-000000000001';
const _s2 = '00000000-0000-0000-0000-000000000002';

ProviderContainer _container(
  FakeAdapter a, {
  MemorySpaceStore? store,
  FakeRealtime? rt,
}) {
  final c = ProviderContainer(
    overrides: shellOverrides(
      adapter: a,
      realtime: rt ?? FakeRealtime(),
      store: store,
    ),
  );
  addTearDown(c.dispose);
  return c;
}

FakeAdapter _spaces(List<Map<String, dynamic>> spaces) => FakeAdapter(
  (o) => o.path == '/v1/spaces'
      ? jsonBody(pageJson(spaces))
      : jsonBody({'total': 2, 'channels': []}),
);

void main() {
  test('defaults to the first space', () async {
    final c = _container(_spaces([spaceJson(_s1, 'الف'), spaceJson(_s2, 'ب')]));
    expect((await c.read(currentSpaceProvider.future))?.id, _s1);
  });

  test('uses the stored id when still listed', () async {
    final c = _container(
      _spaces([spaceJson(_s1, 'الف'), spaceJson(_s2, 'ب')]),
      store: MemorySpaceStore(_s2),
    );
    expect((await c.read(currentSpaceProvider.future))?.id, _s2);
  });

  test('stored id no longer returned -> first space', () async {
    final c = _container(
      _spaces([spaceJson(_s1, 'الف')]),
      store: MemorySpaceStore('gone'),
    );
    expect((await c.read(currentSpaceProvider.future))?.id, _s1);
  });

  test('no spaces -> null', () async {
    final c = _container(_spaces([]));
    expect(await c.read(currentSpaceProvider.future), isNull);
  });

  test('select persists and updates', () async {
    final store = MemorySpaceStore();
    final c = _container(
      _spaces([spaceJson(_s1, 'الف'), spaceJson(_s2, 'ب')]),
      store: store,
    );
    final spaces = await c.read(spacesProvider.future);
    await c.read(currentSpaceProvider.future);
    await c.read(currentSpaceProvider.notifier).select(spaces[1]);
    expect(store.id, _s2);
    expect(c.read(currentSpaceProvider).value?.id, _s2);
  });

  test('API failure is an error state, not retried', () async {
    final a = FakeAdapter((o) => jsonBody(problem(500, 'internal_error'), 500));
    final c = _container(a);
    await expectLater(c.read(currentSpaceProvider.future), throwsA(anything));
    expect(a.count('/v1/spaces'), 1);
  });

  test('projects / members / project members providers', () async {
    final a = FakeAdapter(
      (o) => jsonBody(
        o.path.endsWith('/projects')
            ? pageJson([
                {'id': 'p1', 'space_id': _s1, 'name': 'P'},
              ])
            : pageJson([
                {'user_id': 'u', 'name': 'N', 'role': 'viewer'},
              ]),
      ),
    );
    final c = _container(a);
    expect((await c.read(projectsProvider(_s1).future)).single.id, 'p1');
    expect((await c.read(membersProvider(_s1).future)).single.userId, 'u');
    expect((await c.read(projectMembersProvider('p1').future)).length, 1);
    // refresh refetches
    await c.refresh(projectsProvider(_s1).future);
    expect(a.count('/v1/spaces/$_s1/projects'), 2);
  });

  group('unread sync', () {
    test('refetches on events, resync; ignores other events', () async {
      final rt = FakeRealtime();
      final a = _spaces([spaceJson(_s1, 'الف')]);
      final c = _container(a, rt: rt);
      c.listen(unreadSyncProvider, (_, _) {});
      c.listen(unreadProvider, (_, _) {});
      expect((await c.read(unreadProvider.future)).total, 2);
      expect(a.count('/v1/unread'), 1);

      Future<void> wait() =>
          Future<void>.delayed(const Duration(milliseconds: 60));

      rt.emit('typing');
      await wait();
      expect(a.count('/v1/unread'), 1);

      for (final t in [
        'message.created',
        'read.updated',
        'notification.created',
      ]) {
        final before = a.count('/v1/unread');
        rt.emit(t);
        await wait();
        expect(a.count('/v1/unread'), before + 1, reason: t);
      }

      final before = a.count('/v1/unread');
      rt.resyncCtl.add(null);
      await wait();
      expect(a.count('/v1/unread'), before + 1);

      // a burst collapses into one request
      final b2 = a.count('/v1/unread');
      rt.emit('message.created');
      rt.emit('message.created');
      rt.emit('message.created');
      await wait();
      expect(a.count('/v1/unread'), b2 + 1);
    });
  });
}
