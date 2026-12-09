import 'dart:convert';

import 'package:dio/dio.dart' show RequestOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/api/api_client.dart';
import 'package:teamhub_app/api/api_exception.dart';
import 'package:teamhub_app/features/progress/data/progress_models.dart';
import 'package:teamhub_app/features/progress/data/progress_providers.dart';
import 'package:teamhub_app/features/progress/data/progress_repository.dart';
import 'package:teamhub_app/features/progress/ui/progress_dashboard_page.dart';
import 'package:teamhub_app/features/progress/ui/project_work_items_page.dart';
import 'package:teamhub_app/features/progress/ui/progress_strings.dart';
import 'package:teamhub_app/features/progress/ui/team_planning_page.dart';
import 'package:teamhub_app/features/progress/ui/work_item_detail_page.dart';
import 'package:teamhub_app/features/spaces/ui/state_views.dart';
import 'package:teamhub_app/ui/theme.dart';

import '../../support/fakes.dart';
import '../../support/spaces_fakes.dart';

const _uid = '11111111-1111-1111-1111-111111111111';

Map<String, dynamic> wi(
  String id, {
  String title = 'کار',
  String state = 'started',
  String priority = 'high',
  Map<String, dynamic>? assignee,
  List<Map<String, dynamic>> blockedBy = const [],
}) => {
  'id': id,
  'project_id': 'p1',
  'kind': 'task',
  'title': title,
  'state_group': state,
  'priority': priority,
  'created_at': '2026-11-01T10:00:00Z',
  'live_status': 'synced',
  'assignee': ?assignee,
  'blocked_by': blockedBy,
};

Map<String, dynamic> projectProgress(String id) => {
  'project_id': id,
  'done': 3,
  'total': 4,
  'percent': 75,
  'kpis': {'open_bugs': 1},
  'sync': {'status': 'ok'},
  'current_cycle': {'name': 'اسپرینت ۲۴', 'done': 3, 'total': 4},
};

Map<String, dynamic> spaceProgress() => {
  'space_id': 's1',
  'projects': [projectProgress('p1')],
  'kpis': {'open_bugs': 2, 'open_tasks': 5},
  'sync': {'status': 'ok'},
};

ApiClient _client(FakeAdapter a) =>
    ApiClient(baseUrl: 'https://api.test')..dio.httpClientAdapter = a;

Widget _host(FakeAdapter adapter, Widget child, {FakeRealtime? rt}) =>
    ProviderScope(
      overrides: shellOverrides(
        adapter: adapter,
        realtime: rt ?? FakeRealtime(),
      ),
      child: MaterialApp(
        theme: AppTheme.dark,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Material(child: child),
        ),
      ),
    );

FakeAdapter _api(Map<String, Object Function(RequestOptions)> routes) =>
    FakeAdapter((o) {
      final h = routes['${o.method} ${o.path}'];
      if (h == null) return jsonBody(problem(404, 'not_found'), 404);
      return jsonBody(h(o));
    });

void main() {
  group('ProgressRepository', () {
    test('lists work items with every filter and the cursor', () async {
      final a = _api({
        'GET /v1/projects/p1/work-items': (o) => pageJson([wi('w1')], 'c2'),
      });
      final page = await ProgressRepository(_client(a)).listWorkItems(
        'p1',
        filter: const WorkItemFilter(
          kind: WorkItemKind.bug,
          stateGroup: StateGroup.started,
          assigneeMe: true,
        ),
        cursor: 'c1',
      );
      expect(page.nextCursor, 'c2');
      expect(page.items.single.priority, Priority.high);
      final q = a.requests.single.queryParameters;
      expect(q['kind'], 'bug');
      expect(q['state_group'], 'started');
      expect(q['assignee'], 'me');
      expect(q['cursor'], 'c1');
    });

    test('patch sends only set fields; handover only with assignee', () {
      expect(
        const WorkItemPatch(priority: Priority.low, handoverNote: 'x').toJson(),
        {'priority': 'low'},
      );
      expect(
        const WorkItemPatch(assigneeId: 'u', handoverNote: ' hi ').toJson(),
        {'assignee_id': 'u', 'handover_note': 'hi'},
      );
      expect(const WorkItemPatch(unassign: true).toJson(), {
        'assignee_id': null,
      });
    });

    test('relation + comment bodies', () async {
      final a = _api({
        'POST /v1/work-items/w1/relations': (o) => wi('w1'),
        'POST /v1/work-items/w1/comments': (o) => {
          'id': 'c1',
          'author': {'id': _uid, 'name': 'من'},
          'body': 'سلام',
          'created_at': '2026-11-01T10:00:00Z',
        },
        'DELETE /v1/work-items/w1/relations/w2': (o) => {},
      });
      final repo = ProgressRepository(_client(a));
      await repo.addRelation(
        'w1',
        const RelationCreate(type: RelationType.blockedBy, workItemId: 'w2'),
      );
      final c = await repo.createComment(
        'w1',
        const CommentCreate(body: 'سلام', voiceId: 'v1'),
      );
      await repo.removeRelation('w1', 'w2');
      expect(c.body, 'سلام');
      expect(
        jsonDecode(
          a.requests[0].data is String
              ? a.requests[0].data
              : jsonEncode(a.requests[0].data),
        ),
        {'type': 'blocked_by', 'work_item_id': 'w2'},
      );
      expect(a.requests[1].data, {'body': 'سلام', 'voice_id': 'v1'});
      expect(a.requests[2].method, 'DELETE');
    });
  });

  group('WorkItemNotifier', () {
    ProviderContainer container(FakeAdapter a) {
      final c = ProviderContainer(
        overrides: shellOverrides(adapter: a, realtime: FakeRealtime()),
      );
      addTearDown(c.dispose);
      return c;
    }

    test('optimistic update is rolled back on ApiException', () async {
      final a = FakeAdapter((o) {
        if (o.method == 'PATCH') {
          return jsonBody(problem(502, 'plane_unavailable'), 502);
        }
        return jsonBody(wi('w1'));
      });
      final c = container(a);
      await c.read(workItemProvider('w1').future);
      final f = c
          .read(workItemProvider('w1').notifier)
          .applyPatch(const WorkItemPatch(priority: Priority.low));
      expect(c.read(workItemProvider('w1')).value!.priority, Priority.low);
      await expectLater(f, throwsA(isA<ApiException>()));
      expect(c.read(workItemProvider('w1')).value!.priority, Priority.high);
    });

    test('remove relation rolls back on failure', () async {
      final a = FakeAdapter((o) {
        if (o.method == 'DELETE') {
          return jsonBody(problem(502, 'plane_unavailable'), 502);
        }
        return jsonBody(
          wi(
            'w1',
            blockedBy: [
              {'id': 'w2', 'title': 'پیش‌نیاز'},
            ],
          ),
        );
      });
      final c = container(a);
      await c.read(workItemProvider('w1').future);
      await expectLater(
        c.read(workItemProvider('w1').notifier).removeRelation('w2'),
        throwsA(isA<ApiException>()),
      );
      expect(c.read(workItemProvider('w1')).value!.blockedBy, hasLength(1));
    });

    test('work_item.updated event refetches the open item', () async {
      final rt = FakeRealtime();
      final a = _api({'GET /v1/work-items/w1': (o) => wi('w1')});
      final c = ProviderContainer(
        overrides: shellOverrides(adapter: a, realtime: rt),
      );
      addTearDown(c.dispose);
      c.listen(progressSyncProvider, (_, _) {});
      c.listen(workItemProvider('w1'), (_, _) {});
      await c.read(workItemProvider('w1').future);
      expect(a.count('/v1/work-items/w1'), 1);
      rt.emit('work_item.updated');
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await c.read(workItemProvider('w1').future);
      expect(a.count('/v1/work-items/w1'), 2);
    });
  });

  group('screens', () {
    final spaces = {
      'GET /v1/spaces': (RequestOptions o) =>
          pageJson([spaceJson('s1', 'فضا')]),
      'GET /v1/spaces/s1/projects': (RequestOptions o) => pageJson([
        {'id': 'p1', 'space_id': 's1', 'name': 'سامانه طلا'},
      ]),
      'GET /v1/unread': (RequestOptions o) => {'total': 0, 'channels': []},
    };

    testWidgets('dashboard renders KPIs and projects, extra action slot', (
      tester,
    ) async {
      final a = _api({
        ...spaces,
        'GET /v1/spaces/s1/progress': (o) => spaceProgress(),
      });
      await tester.pumpWidget(
        _host(
          a,
          const ProgressDashboardPage(
            actions: [
              ProgressDashboardAction(
                label: 'گزارش‌ها',
                icon: Icons.assessment,
                route: '/x',
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('سامانه طلا'), findsWidgets);
      expect(find.text(ProgressStrings.kpiOpenBugs), findsOneWidget);
      expect(find.text('گزارش‌ها'), findsOneWidget);
      expect(find.text('اسپرینت ۲۴'), findsOneWidget);
    });

    testWidgets('dashboard error state has retry', (tester) async {
      final a = _api({...spaces});
      await tester.pumpWidget(_host(a, const ProgressDashboardPage()));
      await tester.pumpAndSettle();
      expect(find.text(SpacesStrings.notFound), findsOneWidget);
      expect(find.text(SpacesStrings.retry), findsOneWidget);
    });

    testWidgets('work item list: items, filter query, empty state', (
      tester,
    ) async {
      var empty = false;
      final a = _api({
        ...spaces,
        'GET /v1/projects/p1/work-items': (o) => pageJson(
          empty ? [] : [wi('w1', title: 'کار اول'), wi('w2', title: 'کار دوم')],
        ),
      });
      await tester.pumpWidget(
        _host(a, const ProjectWorkItemsPage(projectId: 'p1')),
      );
      await tester.pumpAndSettle();
      expect(find.text('کار اول'), findsOneWidget);
      empty = true;
      await tester.tap(find.text(ProgressStrings.filterMine));
      await tester.pumpAndSettle();
      expect(a.requests.last.queryParameters['assignee'], 'me');
      expect(find.text(ProgressStrings.noWorkItems), findsOneWidget);
    });

    testWidgets('work item list loads the next page on scroll end', (
      tester,
    ) async {
      final a = _api({
        ...spaces,
        'GET /v1/projects/p1/work-items': (o) =>
            o.queryParameters['cursor'] == null
            ? pageJson([wi('w1', title: 'صفحه یک')], 'n')
            : pageJson([wi('w2', title: 'صفحه دو')]),
      });
      await tester.pumpWidget(
        _host(a, const ProjectWorkItemsPage(projectId: 'p1')),
      );
      await tester.pumpAndSettle();
      expect(find.text('صفحه دو'), findsOneWidget);
    });

    testWidgets('detail shows relations, comments and composer', (
      tester,
    ) async {
      final a = _api({
        ...spaces,
        'GET /v1/work-items/w1': (o) => wi(
          'w1',
          title: 'تسک اصلی',
          assignee: {'id': _uid, 'name': 'مهدی'},
          blockedBy: [
            {'id': 'w2', 'title': 'پیش‌نیاز مهم', 'state_group': 'started'},
          ],
        ),
        'GET /v1/work-items/w1/comments': (o) => pageJson([
          {
            'id': 'c1',
            'author': {'id': _uid, 'name': 'علیرضا'},
            'body': 'متن دیدگاه',
            'created_at': '2026-11-01T10:00:00Z',
          },
        ]),
      });
      await tester.pumpWidget(
        _host(a, const WorkItemDetailPage(workItemId: 'w1')),
      );
      await tester.pumpAndSettle();
      expect(find.text('تسک اصلی'), findsWidgets);
      expect(find.text('پیش‌نیاز مهم'), findsOneWidget);
      expect(find.text('متن دیدگاه'), findsOneWidget);
      expect(find.text(ProgressStrings.send), findsOneWidget);
    });

    testWidgets('detail 404 shows the Persian not-found error', (tester) async {
      await tester.pumpWidget(
        _host(_api({...spaces}), const WorkItemDetailPage(workItemId: 'zz')),
      );
      await tester.pumpAndSettle();
      expect(find.text(SpacesStrings.notFound), findsOneWidget);
    });

    testWidgets('team planning groups active items by assignee', (
      tester,
    ) async {
      final a = _api({
        ...spaces,
        'GET /v1/projects/p1/work-items': (o) => pageJson([
          wi('w1', assignee: {'id': _uid, 'name': 'مهدی'}),
          wi('w2', state: 'completed', assignee: {'id': _uid, 'name': 'مهدی'}),
          wi('w3'),
        ]),
      });
      await tester.pumpWidget(
        _host(a, const TeamPlanningPage(projectId: 'p1')),
      );
      await tester.pumpAndSettle();
      expect(find.text('مهدی'), findsOneWidget);
      expect(find.text(ProgressStrings.unassigned), findsOneWidget);
    });

    testWidgets('team planning empty state', (tester) async {
      final a = _api({
        ...spaces,
        'GET /v1/projects/p1/work-items': (o) => pageJson([]),
      });
      await tester.pumpWidget(
        _host(a, const TeamPlanningPage(projectId: 'p1')),
      );
      await tester.pumpAndSettle();
      expect(find.text(ProgressStrings.noTeamData), findsOneWidget);
    });
  });
}
