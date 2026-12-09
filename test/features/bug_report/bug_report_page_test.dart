import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/api/api_client.dart';
import 'package:teamhub_app/api/api_exception.dart';
import 'package:teamhub_app/api/models.dart';
import 'package:teamhub_app/features/bug_report/data/bug_report_models.dart';
import 'package:teamhub_app/features/bug_report/data/bug_report_providers.dart';
import 'package:teamhub_app/features/bug_report/data/bug_report_repository.dart';
import 'package:teamhub_app/features/bug_report/ui/bug_report_page.dart';
import 'package:teamhub_app/features/auth/data/auth_providers.dart';
import 'package:teamhub_app/features/bug_report/ui/bug_strings.dart';
import 'package:teamhub_app/features/media/data/media_providers.dart';
import 'package:teamhub_app/features/spaces/data/models.dart';
import 'package:teamhub_app/features/spaces/data/spaces_providers.dart';
import 'package:teamhub_app/features/spaces/ui/state_views.dart';
import 'package:teamhub_app/ui/theme.dart';

import '../../support/media_fakes.dart';

const _space = Space(id: 's-1', name: 'تیم', myRole: Role.admin);
const _projects = [
  Project(id: 'p-1', spaceId: 's-1', name: 'داشبورد'),
  Project(id: 'p-2', spaceId: 's-1', name: 'بک‌اند'),
];
const _members = [Member(userId: 'u-1', name: 'مهدی', role: Role.member)];

class _FakeSpace extends CurrentSpace {
  @override
  Future<Space?> build() async => _space;
}

class _FakeBugRepo extends BugReportRepository {
  _FakeBugRepo() : super(ApiClient(baseUrl: 'https://api.test'));

  final calls = <({String projectId, BugReportCreate body})>[];
  Future<CreatedWorkItem> Function(String, BugReportCreate) onSubmit =
      (p, b) async => CreatedWorkItem(
        id: 'w-1',
        projectId: p,
        kind: b.kind,
        title: b.title,
      );

  @override
  Future<CreatedWorkItem> submit(String projectId, BugReportCreate body) {
    calls.add((projectId: projectId, body: body));
    return onSubmit(projectId, body);
  }
}

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 5; i++) {
    await t.pump(const Duration(milliseconds: 10));
  }
}

Widget _app(Widget child, List<Override> overrides) => ProviderScope(
  overrides: overrides,
  child: MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('fa', 'IR'),
    builder: (context, c) =>
        Directionality(textDirection: TextDirection.rtl, child: c!),
    home: child,
  ),
);

void main() {
  late _FakeBugRepo repo;

  List<Override> overrides({
    List<Project> projects = _projects,
    Future<List<Project>> Function(String)? projectsFn,
  }) => [
    currentSpaceProvider.overrideWith(_FakeSpace.new),
    projectsProvider.overrideWith(
      (ref, spaceId) => projectsFn?.call(spaceId) ?? Future.value(projects),
    ),
    projectMembersProvider.overrideWith((ref, projectId) async => _members),
    bugReportRepositoryProvider.overrideWithValue(repo),
    mediaRepositoryProvider.overrideWithValue(FakeMediaRepository()),
    realtimeClientProvider.overrideWithValue(FakeRealtime()),
  ];

  setUp(() => repo = _FakeBugRepo());

  Future<void> pumpPage(WidgetTester t, List<Override> o) async {
    await t.pumpWidget(_app(const BugReportPage(), o));
    await _settle(t);
  }

  Finder submitButton() =>
      find.widgetWithText(FilledButton, BugStrings.submitBug);

  Future<void> tapSubmit(WidgetTester t) async {
    await t.ensureVisible(submitButton());
    await t.tap(submitButton());
    await _settle(t);
  }

  Future<void> enterTitle(WidgetTester t, String text) async {
    await t.enterText(find.byType(TextFormField).first, text);
    await _settle(t);
  }

  testWidgets('renders the form with projects and the default kind', (t) async {
    await pumpPage(t, overrides());
    expect(find.text(BugStrings.kindBug), findsWidgets);
    expect(find.text('داشبورد'), findsOneWidget);
    expect(find.text(BugStrings.noAssignee), findsOneWidget);
    expect(submitButton(), findsOneWidget);
  });

  testWidgets('empty title shows the required message and sends nothing', (
    t,
  ) async {
    await pumpPage(t, overrides());
    await tapSubmit(t);
    expect(find.text(BugStrings.titleRequired), findsOneWidget);
    expect(repo.calls, isEmpty);
  });

  testWidgets('a title of only spaces counts as empty', (t) async {
    await pumpPage(t, overrides());
    await enterTitle(t, '   ');
    await tapSubmit(t);
    expect(find.text(BugStrings.titleRequired), findsOneWidget);
    expect(repo.calls, isEmpty);
  });

  testWidgets('success sends the body, shows the created item and resets', (
    t,
  ) async {
    await pumpPage(t, overrides());
    await enterTitle(t, '  نرخ طلا ثابت مانده  ');
    await tapSubmit(t);

    expect(repo.calls, hasLength(1));
    final call = repo.calls.single;
    expect(call.projectId, 'p-1');
    expect(call.body.title, 'نرخ طلا ثابت مانده');
    expect(call.body.kind, BugKind.bug);
    expect(call.body.priority, Priority.medium);
    expect(call.body.assigneeId, isNull);
    expect(call.body.createInPlane, isTrue);

    expect(find.text(BugStrings.created), findsOneWidget);
    expect(find.text(BugStrings.view), findsOneWidget);
    // The form is reset: the title field is empty again.
    final title = t.widget<EditableText>(find.byType(EditableText).first);
    expect(title.controller.text, isEmpty);
  });

  testWidgets('API error keeps the input and shows the Persian message', (
    t,
  ) async {
    repo.onSubmit = (p, b) async => throw const ApiException(
      status: 502,
      code: ErrorCode.planeUnavailable,
      message: 'plane down',
    );
    await pumpPage(t, overrides());
    await enterTitle(t, 'خطا دارد');
    await tapSubmit(t);

    expect(find.text(BugStrings.planeUnavailable), findsOneWidget);
    expect(find.text(BugStrings.created), findsNothing);
    final title = t.widget<EditableText>(find.byType(EditableText).first);
    expect(title.controller.text, 'خطا دارد');
  });

  testWidgets('404 shows the not-found message', (t) async {
    repo.onSubmit = (p, b) async => throw const ApiException(
      status: 404,
      code: ErrorCode.notFound,
      message: 'not found',
    );
    await pumpPage(t, overrides());
    await enterTitle(t, 'x');
    await tapSubmit(t);
    expect(find.text(SpacesStrings.notFound), findsOneWidget);
  });

  testWidgets('submit is disabled while sending', (t) async {
    final gate = Completer<CreatedWorkItem>();
    repo.onSubmit = (p, b) => gate.future;
    await pumpPage(t, overrides());
    await enterTitle(t, 'ارسال');
    await tapSubmit(t);
    expect(find.text(BugStrings.sending), findsOneWidget);
    final button = t.widget<FilledButton>(
      find.widgetWithText(FilledButton, BugStrings.sending),
    );
    expect(button.onPressed, isNull);

    gate.complete(
      CreatedWorkItem(
        id: 'w-2',
        projectId: 'p-1',
        kind: BugKind.bug,
        title: 'x',
      ),
    );
    await _settle(t);
    expect(find.text(BugStrings.created), findsOneWidget);
  });

  testWidgets('task kind hides repro steps and changes the button label', (
    t,
  ) async {
    await pumpPage(t, overrides());
    expect(find.text(BugStrings.reproSteps), findsOneWidget);
    await t.tap(find.text(BugStrings.kindTask));
    await _settle(t);
    expect(find.text(BugStrings.reproSteps), findsNothing);
    expect(find.text(BugStrings.submitTask), findsOneWidget);
  });

  testWidgets('no projects shows the empty state', (t) async {
    await pumpPage(t, overrides(projects: const []));
    expect(find.text(BugStrings.noProjects), findsOneWidget);
    expect(submitButton(), findsNothing);
  });

  testWidgets('projects error shows the error view with retry', (t) async {
    var calls = 0;
    await pumpPage(
      t,
      overrides(
        projectsFn: (_) async {
          calls++;
          throw const ApiException(
            status: 404,
            code: ErrorCode.notFound,
            message: 'nf',
          );
        },
      ),
    );
    expect(find.text(SpacesStrings.notFound), findsOneWidget);
    expect(find.text(SpacesStrings.retry), findsOneWidget);
    final before = calls;
    await t.tap(find.text(SpacesStrings.retry));
    await _settle(t);
    expect(calls, greaterThan(before));
  });

  testWidgets('the draft survives leaving and re-entering the tab', (t) async {
    final o = overrides();
    await pumpPage(t, o);
    await enterTitle(t, 'پیش‌نویس');
    // Remove the page, then build it again inside the same scope.
    await t.pumpWidget(_app(const SizedBox(), o));
    await _settle(t);
    await pumpPage(t, o);
    final title = t.widget<EditableText>(find.byType(EditableText).first);
    expect(title.controller.text, 'پیش‌نویس');
  });

  testWidgets('the draft is cleared after a successful submit', (t) async {
    final o = overrides();
    await pumpPage(t, o);
    await enterTitle(t, 'ثبت می‌شود');
    await tapSubmit(t);
    final container = ProviderScope.containerOf(
      t.element(find.byType(BugReportPage)),
    );
    expect(container.read(bugDraftProvider).title, isEmpty);
  });
}
