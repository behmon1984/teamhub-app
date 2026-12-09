import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:teamhub_app/api/api_client.dart';
import 'package:teamhub_app/features/notes/data/notes_models.dart';
import 'package:teamhub_app/features/notes/data/notes_repository.dart';
import 'package:teamhub_app/features/notes/data/week_utils.dart';
import 'package:teamhub_app/features/notes/ui/notes_screen.dart';
import 'package:teamhub_app/ui/theme.dart';

import '../../support/fakes.dart';
import '../../support/spaces_fakes.dart';

Map<String, dynamic> noteJson(String id, String body, {String? title}) => {
  'id': id,
  'title': ?title,
  'body': body,
  'created_at': '2030-01-01T00:00:00Z',
};

Map<String, dynamic> todoJson(String id, String text, String date, bool done) =>
    {'id': id, 'text': text, 'date': date, 'done': done};

void main() {
  group('week utils', () {
    test('week starts on Saturday', () {
      // 2030-01-02 is a Wednesday -> Saturday 2029-12-29.
      expect(apiDate(weekStart(DateTime(2030, 1, 2))), '2029-12-29');
      // A Saturday is its own week start; Friday belongs to the week before.
      expect(apiDate(weekStart(DateTime(2029, 12, 29))), '2029-12-29');
      expect(apiDate(weekStart(DateTime(2030, 1, 4))), '2029-12-29');
      expect(weekDays(DateTime(2029, 12, 29)).length, 7);
      expect(weekdayIndex(DateTime(2029, 12, 29)), 0);
    });
  });

  group('repositories', () {
    test('todos list sends week_of, follows cursors', () async {
      final a = FakeAdapter((o) {
        if (o.queryParameters['cursor'] == null) {
          return jsonBody(
            pageJson([todoJson('t1', 'a', '2030-01-01', false)], 'c2'),
          );
        }
        return jsonBody(pageJson([todoJson('t2', 'b', '2030-01-02', true)]));
      });
      final api = ApiClient(baseUrl: 'https://api.test')
        ..dio.httpClientAdapter = a;
      final list = await TodosRepository(api).list(weekOf: '2029-12-29');
      expect(list.map((t) => t.id), ['t1', 't2']);
      expect(a.requests.first.queryParameters['week_of'], '2029-12-29');
      expect(a.requests.first.path, '/v1/todos');
    });

    test('notes create / update / delete / to-work-item', () async {
      final a = FakeAdapter((o) {
        if (o.method == 'DELETE') return ResponseBody.fromString('', 204);
        if (o.path.endsWith('/to-work-item')) {
          return jsonBody({
            'id': 'w1',
            'project_id': 'p1',
            'kind': 'bug',
            'title': 'T',
            'state_group': 'backlog',
          }, 201);
        }
        return jsonBody(noteJson('n1', 'x'), o.method == 'POST' ? 201 : 200);
      });
      final api = ApiClient(baseUrl: 'https://api.test')
        ..dio.httpClientAdapter = a;
      final repo = NotesRepository(api);
      await repo.create(const NoteWrite(body: 'x'));
      expect(a.requests.last.data, {'body': 'x'});
      await repo.update('n1', const NoteWrite(title: 't'));
      expect(a.requests.last.method, 'PATCH');
      expect(a.requests.last.data, {'title': 't'});
      await repo.delete('n1');
      expect(a.requests.last.path, '/v1/notes/n1');
      final w = await repo.toWorkItem(
        'n1',
        const NoteToWorkItem(projectId: 'p1', kind: NoteWorkItemKind.bug),
      );
      expect(a.requests.last.data, {'project_id': 'p1', 'kind': 'bug'});
      expect(w.path, '/work-items/w1');
    });
  });

  group('screen', () {
    Future<FakeAdapter> pump(
      WidgetTester tester, {
      List<Map<String, dynamic>> notes = const [],
      List<Map<String, dynamic>> todos = const [],
      bool notesFail = false,
      bool todosFail = false,
    }) async {
      final adapter = FakeAdapter((o) {
        switch (o.path) {
          case '/v1/notes':
            if (notesFail) return jsonBody(problem(500, 'internal'), 500);
            return o.method == 'POST'
                ? jsonBody(noteJson('n9', 'new'), 201)
                : jsonBody(pageJson(notes));
          case '/v1/todos':
            if (todosFail) return jsonBody(problem(500, 'internal'), 500);
            return o.method == 'POST'
                ? jsonBody(todoJson('t9', 'new', '2030-01-02', false), 201)
                : jsonBody(pageJson(todos));
          case '/v1/spaces':
            return jsonBody(pageJson([spaceJson('s1', 'فضا')]));
          case '/v1/spaces/s1/projects':
            return jsonBody(
              pageJson([
                {'id': 'p1', 'space_id': 's1', 'name': 'پروژه الف'},
              ]),
            );
          case '/v1/notes/n1/to-work-item':
            return jsonBody({
              'id': 'w1',
              'project_id': 'p1',
              'kind': 'task',
              'title': 'کار ساخته‌شده',
            }, 201);
        }
        return jsonBody(problem(404, 'not_found'), 404);
      });
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => NotesScreen(today: DateTime(2030, 1, 2)),
          ),
          GoRoute(
            path: '/work-items/:id',
            builder: (_, s) => Text('wi ${s.pathParameters['id']}'),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: shellOverrides(adapter: adapter, realtime: FakeRealtime()),
          child: MaterialApp.router(theme: AppTheme.dark, routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();
      return adapter;
    }

    testWidgets('renders todos of the selected day and notes', (t) async {
      await pump(
        t,
        todos: [
          todoJson('t1', 'کار امروز', '2030-01-02', false),
          todoJson('t2', 'کار دیگر', '2030-01-03', false),
        ],
        notes: [noteJson('n1', 'متن یادداشت', title: 'ایده')],
      );
      expect(find.text('کار امروز'), findsOneWidget);
      expect(find.text('کار دیگر'), findsNothing);
      expect(find.text('متن یادداشت'), findsOneWidget);
      expect(find.text('ایده'), findsOneWidget);
      // Selecting another day shows its to-dos.
      await t.tap(find.byKey(const Key('day-2030-01-03')));
      await t.pumpAndSettle();
      expect(find.text('کار دیگر'), findsOneWidget);
    });

    testWidgets('empty states', (t) async {
      await pump(t);
      expect(find.text(NotesStrings.noTodos), findsOneWidget);
      expect(find.text(NotesStrings.noNotes), findsOneWidget);
    });

    testWidgets('error states with retry', (t) async {
      await pump(t, notesFail: true, todosFail: true);
      expect(find.text('تلاش دوباره'), findsAtLeastNWidgets(1));
    });

    testWidgets('add and toggle a todo', (t) async {
      final a = await pump(
        t,
        todos: [todoJson('t1', 'کار امروز', '2030-01-02', false)],
      );
      await t.enterText(find.byKey(const Key('todo-input')), 'کار تازه');
      await t.tap(find.byKey(const Key('todo-add')));
      await t.pumpAndSettle();
      final post = a.requests.firstWhere(
        (r) => r.path == '/v1/todos' && r.method == 'POST',
      );
      expect(post.data, {
        'text': 'کار تازه',
        'date': '2030-01-02',
        'done': false,
      });

      await t.tap(find.byKey(const Key('todo-check-t1')));
      await t.pumpAndSettle();
      final patch = a.requests.firstWhere((r) => r.method == 'PATCH');
      expect(patch.path, '/v1/todos/t1');
      expect(patch.data, {'done': true});
    });

    testWidgets('convert a note to a task shows the work item link', (t) async {
      final a = await pump(t, notes: [noteJson('n1', 'متن')]);
      await t.tap(find.byKey(const Key('note-convert-n1')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('convert-project')));
      await t.pumpAndSettle();
      await t.tap(find.text('پروژه الف').last);
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('convert-submit')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('convert-result')), findsOneWidget);
      final post = a.requests.firstWhere(
        (r) => r.path.endsWith('to-work-item'),
      );
      expect(post.data, {'project_id': 'p1', 'kind': 'task'});
      await t.tap(find.byKey(const Key('convert-open')));
      await t.pumpAndSettle();
      expect(find.text('wi w1'), findsOneWidget);
    });
  });
}
