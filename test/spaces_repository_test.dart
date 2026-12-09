import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/api/api_client.dart';
import 'package:teamhub_app/api/api_exception.dart';
import 'package:teamhub_app/api/pagination.dart';
import 'package:teamhub_app/features/spaces/data/models.dart';
import 'package:teamhub_app/features/spaces/data/spaces_repository.dart';

import 'support/fakes.dart';
import 'support/spaces_fakes.dart';

const _s1 = '00000000-0000-0000-0000-000000000001';
const _s2 = '00000000-0000-0000-0000-000000000002';

SpacesRepository _repo(FakeAdapter a) {
  final api = ApiClient(baseUrl: 'https://api.test')..dio.httpClientAdapter = a;
  return SpacesRepository(api, pageSize: 2);
}

void main() {
  test('listSpaces follows next_cursor across pages', () async {
    final a = FakeAdapter((o) {
      return o.queryParameters['cursor'] == null
          ? jsonBody(pageJson([spaceJson(_s1, 'الف')], 'c2'))
          : jsonBody(pageJson([spaceJson(_s2, 'ب', 'viewer')]));
    });
    final spaces = await _repo(a).listSpaces();
    expect(spaces.map((s) => s.id), [_s1, _s2]);
    expect(spaces[1].myRole, Role.viewer);
    expect(a.requests.map((r) => r.queryParameters), [
      {'limit': 2},
      {'limit': 2, 'cursor': 'c2'},
    ]);
    expect(a.requests.first.path, '/v1/spaces');
  });

  test('projects and members use the right paths and parse', () async {
    final a = FakeAdapter((o) {
      return switch (o.path) {
        '/v1/spaces/$_s1/projects' => jsonBody(
          pageJson([
            {
              'id': 'p1',
              'space_id': _s1,
              'name': 'پروژه',
              'description': null,
              'hidden': false,
            },
          ]),
        ),
        '/v1/spaces/$_s1/members' || '/v1/projects/p1/members' => jsonBody(
          pageJson([
            {
              'user_id': 'u1',
              'name': 'علی',
              'role': 'member',
              'joined_at': '2030-01-01T00:00:00Z',
            },
          ]),
        ),
        '/v1/projects/p1' => jsonBody({
          'id': 'p1',
          'space_id': _s1,
          'name': 'پروژه',
        }),
        '/v1/spaces/$_s1' => jsonBody(spaceJson(_s1, 'الف')),
        _ => jsonBody(problem(404, 'not_found'), 404),
      };
    });
    final r = _repo(a);
    expect((await r.listProjects(_s1)).single.spaceId, _s1);
    expect((await r.listMembers(_s1)).single.userId, 'u1');
    expect((await r.listProjectMembers('p1')).single.role, Role.member);
    expect((await r.getProject('p1')).name, 'پروژه');
    expect((await r.getSpace(_s1)).myRole, Role.admin);
  });

  test('unread parses', () async {
    final a = FakeAdapter(
      (o) => jsonBody({
        'total': 3,
        'channels': [
          {'channel_id': 'c1', 'unread_count': 3, 'mention_count': 1},
        ],
      }),
    );
    final u = await _repo(a).unread();
    expect(u.total, 3);
    expect(u.unreadIn('c1'), 3);
    expect(u.unreadIn('zz'), 0);
  });

  test('404 surfaces as ApiException', () async {
    final a = FakeAdapter((o) => jsonBody(problem(404, 'not_found'), 404));
    await expectLater(
      _repo(a).getProject('nope'),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 404)),
    );
  });

  test('fetchAllPages stops at maxPages', () async {
    var calls = 0;
    final all = await fetchAllPages<int>((c) async {
      calls++;
      return CursorPage(items: [calls], nextCursor: 'more');
    }, maxPages: 3);
    expect(all, [1, 2, 3]);
  });

  test('CursorPage tolerates missing items', () {
    final p = CursorPage<int>.fromJson({}, (j) => 1);
    expect(p.items, isEmpty);
    expect(p.hasMore, isFalse);
  });
}
