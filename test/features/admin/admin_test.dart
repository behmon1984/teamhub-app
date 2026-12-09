import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart' hide testWidgets;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamhub_app/api/api_client.dart';
import 'package:teamhub_app/api/api_exception.dart';
import 'package:teamhub_app/api/models.dart';
import 'package:teamhub_app/features/account/ui/account_page.dart';
import 'package:teamhub_app/features/admin/data/admin_models.dart';
import 'package:teamhub_app/features/admin/data/admin_repository.dart';
import 'package:teamhub_app/features/admin/ui/projects_admin_page.dart';
import 'package:teamhub_app/features/auth/data/auth_controller.dart';
import 'package:teamhub_app/features/auth/data/auth_providers.dart';
import 'package:teamhub_app/features/spaces/data/spaces_providers.dart';
import 'package:teamhub_app/ui/l10n.dart';
import 'package:teamhub_app/ui/theme.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import '../../support/spaces_fakes.dart';

const _s1 = '00000000-0000-0000-0000-000000000001';
const _s2 = '00000000-0000-0000-0000-000000000002';
const _u1 = '00000000-0000-0000-0000-0000000000a1';
const _u2 = '00000000-0000-0000-0000-0000000000a2';

Map<String, dynamic> _project(
  String id,
  String name, {
  bool hidden = false,
  String? plane,
  String? description,
}) => {
  'id': id,
  'space_id': _s1,
  'name': name,
  'description': ?description,
  'hidden': hidden,
  'plane_project_id': ?plane,
};

Map<String, dynamic> _member(String id, String name) => {
  'user_id': id,
  'name': name,
  'role': 'member',
};

Map<String, dynamic> _superadmin() => {...meJson(), 'is_superadmin': true};

ResponseBody _noContent() => ResponseBody.fromString('', 204);

AdminRepository _repo(FakeAdapter a) {
  final api = ApiClient(baseUrl: 'https://api.test')..dio.httpClientAdapter = a;
  return AdminRepository(api, pageSize: 2);
}

void testWidgets(String name, Future<void> Function(WidgetTester) body) =>
    testTall(name, body);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('AdminRepository', () {
    test('lists use the admin paths and follow next_cursor', () async {
      final a = FakeAdapter((o) {
        return switch (o.path) {
          '/v1/admin/spaces' => jsonBody(
            pageJson([
              {'id': _s1, 'name': 'الف', 'member_count': 3, 'project_count': 1},
            ]),
          ),
          '/v1/admin/spaces/$_s1/projects' =>
            o.queryParameters['cursor'] == null
                ? jsonBody(pageJson([_project('p1', 'یک')], 'c2'))
                : jsonBody(pageJson([_project('p2', 'دو', hidden: true)])),
          '/v1/admin/spaces/$_s1/members' => jsonBody(
            pageJson([_member(_u1, 'علی')]),
          ),
          _ => jsonBody(problem(404, 'not_found'), 404),
        };
      });
      final r = _repo(a);
      final spaces = await r.listSpaces();
      expect(spaces.single.projectCount, 1);
      final projects = await r.listProjects(_s1);
      expect(projects.map((p) => p.id), ['p1', 'p2']);
      expect(projects.last.hidden, isTrue);
      expect((await r.listSpaceMembers(_s1)).single.userId, _u1);
    });

    test('createProject POSTs the body', () async {
      final a = FakeAdapter((o) => jsonBody(_project('p9', 'جدید'), 201));
      final p = await _repo(a).createProject(
        _s1,
        const ProjectCreate(
          name: 'جدید',
          hidden: true,
          planeProjectId: 'plane-1',
          memberIds: [_u1],
        ),
      );
      expect(p.id, 'p9');
      final req = a.requests.single;
      expect(req.method, 'POST');
      expect(req.path, '/v1/admin/spaces/$_s1/projects');
      expect(req.data, {
        'name': 'جدید',
        'hidden': true,
        'plane_project_id': 'plane-1',
        'member_ids': [_u1],
      });
    });

    test('updateProject sends only the set fields; null unlinks Plane', () {
      final body = const ProjectUpdate(
        name: 'x',
        clearPlaneProjectId: true,
      ).toJson();
      expect(body, {'name': 'x', 'plane_project_id': null});
      expect(const ProjectUpdate(hidden: true).toJson(), {'hidden': true});
      expect(const ProjectUpdate().toJson(), isEmpty);
    });

    test('updateProject PATCHes and deleteProject DELETEs', () async {
      final a = FakeAdapter((o) {
        if (o.method == 'DELETE') return _noContent();
        return jsonBody(_project('p1', 'نو'));
      });
      final r = _repo(a);
      expect(
        (await r.updateProject('p1', const ProjectUpdate(name: 'نو'))).name,
        'نو',
      );
      await r.deleteProject('p1');
      expect(a.requests.map((q) => '${q.method} ${q.path}'), [
        'PATCH /v1/admin/projects/p1',
        'DELETE /v1/admin/projects/p1',
      ]);
    });

    test('a 409 on delete surfaces as ErrorCode.conflict', () async {
      final a = FakeAdapter((o) => jsonBody(problem(409, 'conflict'), 409));
      await expectLater(
        _repo(a).deleteProject('p1'),
        throwsA(
          isA<ApiException>().having((e) => e.code, 'code', ErrorCode.conflict),
        ),
      );
    });
  });

  group('ProjectsAdminPage', () {
    late FakeAdapter adapter;
    late List<Map<String, dynamic>> projects;
    late List<Map<String, dynamic>> spaces;
    ResponseBody Function(RequestOptions)? deleteOverride;

    Widget app({bool superadmin = true}) {
      final auth = AuthSignedIn(
        Me.fromJson(superadmin ? _superadmin() : meJson()),
      );
      return ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(() => FakeAuth(auth)),
          apiClientProvider.overrideWithValue(
            ApiClient(baseUrl: 'https://api.test')
              ..dio.httpClientAdapter = adapter,
          ),
          selectedSpaceStoreProvider.overrideWithValue(MemorySpaceStore()),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          locale: persianLocale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const ProjectsAdminPage(),
        ),
      );
    }

    setUp(() {
      projects = [
        _project('p1', 'عمومی', description: 'توضیح'),
        _project('p2', 'محرمانه', hidden: true, plane: 'pl-2'),
      ];
      spaces = [
        {'id': _s1, 'name': 'الف'},
      ];
      deleteOverride = null;
      adapter = FakeAdapter((o) {
        final key = '${o.method} ${o.path}';
        switch (key) {
          case 'GET /v1/spaces':
            return jsonBody(pageJson([spaceJson(_s1, 'الف')]));
          case 'GET /v1/admin/spaces':
            return jsonBody(pageJson(spaces));
          case 'GET /v1/admin/spaces/$_s1/projects':
            return jsonBody(pageJson(projects));
          case 'GET /v1/admin/spaces/$_s1/members':
            return jsonBody(
              pageJson([_member(_u1, 'علی'), _member(_u2, 'رضا')]),
            );
          case 'GET /v1/projects/p2/members':
            return jsonBody(pageJson([_member(_u1, 'علی')]));
          case 'POST /v1/admin/spaces/$_s1/projects':
            return jsonBody(_project('p3', 'نو'), 201);
          case 'PATCH /v1/admin/projects/p1':
            return jsonBody(_project('p1', 'عمومی'));
          case 'DELETE /v1/admin/projects/p1':
            return deleteOverride?.call(o) ?? _noContent();
        }
        return jsonBody(problem(404, 'not_found'), 404);
      });
    });

    testWidgets('lists projects incl. hidden badge and Plane link', (
      tester,
    ) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.text('عمومی'), findsOneWidget);
      expect(find.text('محرمانه'), findsOneWidget);
      expect(find.text('مخفی'), findsOneWidget);
      expect(find.text('متصل به Plane'), findsOneWidget);
      // Single space: no picker.
      expect(find.byKey(const Key('admin-space-picker')), findsNothing);
    });

    testWidgets('shows the empty state', (tester) async {
      projects = [];
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('admin-projects-empty')), findsOneWidget);
    });

    testWidgets('a non-superadmin sees no data and sends no admin request', (
      tester,
    ) async {
      await tester.pumpWidget(app(superadmin: false));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('admin-not-allowed')), findsOneWidget);
      expect(find.byKey(const Key('new-project')), findsNothing);
      expect(
        adapter.requests.where((r) => r.path.startsWith('/v1/admin')),
        isEmpty,
      );
    });

    testWidgets('create: validates the name, then POSTs', (tester) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('new-project')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('project-save')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('project-form-error')), findsOneWidget);
      expect(adapter.requests.where((r) => r.method == 'POST'), isEmpty);

      await tester.enterText(find.byKey(const Key('project-name')), ' نو ');
      await tester.tap(find.byKey(const Key('project-save')));
      await tester.pumpAndSettle();
      final post = adapter.requests.firstWhere((r) => r.method == 'POST');
      expect(post.data, {'name': 'نو', 'hidden': false, 'member_ids': []});
      expect(find.byKey(const Key('project-save')), findsNothing); // closed
      expect(find.text('پروژه ساخته شد.'), findsOneWidget);
    });

    testWidgets('create hidden with members sends member_ids', (tester) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('new-project')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('project-name')), 'مخفی نو');
      await tester.ensureVisible(find.byKey(const Key('project-hidden')));
      await tester.tap(find.byKey(const Key('project-hidden')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('member-$_u2')));
      await tester.tap(find.byKey(const Key('member-$_u2')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('project-save')));
      await tester.tap(find.byKey(const Key('project-save')));
      await tester.pumpAndSettle();
      final post = adapter.requests.firstWhere((r) => r.method == 'POST');
      expect(post.data['hidden'], isTrue);
      expect(post.data['member_ids'], [_u2]);
    });

    testWidgets('edit sends the changed fields; clearing Plane sends null', (
      tester,
    ) async {
      projects = [_project('p1', 'عمومی', plane: 'pl-1', description: 'توضیح')];
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('project-menu-p1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('edit-p1')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('project-name')), 'عمومی ۲');
      await tester.enterText(find.byKey(const Key('project-plane')), '');
      await tester.tap(find.byKey(const Key('project-save')));
      await tester.pumpAndSettle();
      final patch = adapter.requests.firstWhere((r) => r.method == 'PATCH');
      expect(patch.data, {
        'name': 'عمومی ۲',
        'description': 'توضیح',
        'hidden': false,
        'plane_project_id': null,
      });
      expect(find.text('تغییرات ذخیره شد.'), findsOneWidget);
    });

    testWidgets('editing a hidden project preloads its members', (
      tester,
    ) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('project-menu-p2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('edit-p2')));
      await tester.pumpAndSettle();
      final first = tester.widget<CheckboxListTile>(
        find.byKey(const Key('member-$_u1')),
      );
      final second = tester.widget<CheckboxListTile>(
        find.byKey(const Key('member-$_u2')),
      );
      expect(first.value, isTrue);
      expect(second.value, isFalse);
    });

    testWidgets('delete asks first, then DELETEs and refreshes', (
      tester,
    ) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('project-menu-p1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('delete-p1')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('انصراف'));
      await tester.pumpAndSettle();
      expect(adapter.requests.where((r) => r.method == 'DELETE'), isEmpty);

      await tester.tap(find.byKey(const Key('project-menu-p1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('delete-p1')));
      await tester.pumpAndSettle();
      projects = [projects[1]];
      await tester.tap(find.byKey(const Key('confirm-delete-project')));
      await tester.pumpAndSettle();
      expect(adapter.requests.where((r) => r.method == 'DELETE').length, 1);
      expect(find.text('عمومی'), findsNothing);
      expect(find.text('پروژه حذف شد.'), findsOneWidget);
    });

    testWidgets('a 409 on delete keeps the project and explains', (
      tester,
    ) async {
      deleteOverride = (_) => jsonBody(problem(409, 'conflict'), 409);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('project-menu-p1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('delete-p1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-delete-project')));
      await tester.pumpAndSettle();
      expect(find.textContaining('قابل حذف نیست'), findsOneWidget);
      expect(find.text('عمومی'), findsOneWidget);
    });

    testWidgets('several spaces show a picker that switches the list', (
      tester,
    ) async {
      spaces = [
        {'id': _s1, 'name': 'الف'},
        {'id': _s2, 'name': 'ب'},
      ];
      final base = adapter.handler;
      adapter.handler = (o) => o.path == '/v1/admin/spaces/$_s2/projects'
          ? jsonBody(pageJson([_project('q1', 'پروژهٔ ب')]))
          : base(o);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('admin-space-picker')), findsOneWidget);
      await tester.tap(find.byKey(const Key('admin-space-picker')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ب').last);
      await tester.pumpAndSettle();
      expect(find.text('پروژهٔ ب'), findsOneWidget);
    });
  });

  group('Account entry', () {
    FakeApp build({required bool superadmin}) => FakeApp((o) {
      final key = '${o.method} ${o.path}';
      if (key == 'GET /v1/me') {
        return jsonBody(superadmin ? _superadmin() : meJson());
      }
      if (key == 'GET /v1/me/sessions') return jsonBody({'items': []});
      return jsonBody(problem(404, 'not_found'), 404);
    });

    testWidgets('superadmin sees the project management entry', (tester) async {
      final fake = build(superadmin: true);
      await tester.pumpWidget(fake.app(const AccountPage()));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('open-admin-projects')), findsOneWidget);
      await fake.teardown(tester);
    });

    testWidgets('a regular member does not', (tester) async {
      final fake = build(superadmin: false);
      await tester.pumpWidget(fake.app(const AccountPage()));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('open-admin-projects')), findsNothing);
      await fake.teardown(tester);
    });
  });
}
