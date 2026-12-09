import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/app.dart';
import 'package:teamhub_app/features/ai/ui/ai_page.dart';
import 'package:teamhub_app/features/progress/ui/progress_dashboard_page.dart';
import 'package:teamhub_app/features/bug_report/ui/bug_report_page.dart';
import 'package:teamhub_app/features/messages/ui/channels_page.dart';
import 'package:teamhub_app/router.dart';
import 'package:teamhub_app/ui/l10n.dart';
import 'package:teamhub_app/ui/placeholder_page.dart';
import 'package:teamhub_app/ui/strings.dart';

import 'support/fakes.dart';
import 'support/spaces_fakes.dart';

Widget _app({String initial = AppRoutes.progress}) => ProviderScope(
  overrides: shellOverrides(
    adapter: FakeAdapter(
      (o) => o.path == '/v1/spaces'
          ? jsonBody(pageJson([spaceJson('s1', 'فضای الف')]))
          : jsonBody({'total': 0, 'channels': []}),
    ),
    realtime: FakeRealtime(),
  ),
  child: TeamHubApp(router: buildRouter(initialLocation: initial)),
);

/// Title shown in the page body (not the bottom-nav label).
Finder _pageTitle(String title) => find.descendant(
  of: find.byType(PlaceholderPage),
  matching: find.text(title),
);

void main() {
  testWidgets('with Persian selected boots RTL', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(Scaffold).first);
    expect(Directionality.of(context), TextDirection.rtl);
    expect(Localizations.localeOf(context), persianLocale);
    expect(find.byType(ProgressDashboardPage), findsOneWidget); // F4
  });

  testWidgets('all 4 tabs switch', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    // F5: the messages tab is the real channel list, not a placeholder.
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(Strings.tabMessages),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ChannelsPage), findsOneWidget);

    for (final title in [Strings.tabBug, Strings.tabAi, Strings.tabProgress]) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(title),
        ),
      );
      await tester.pumpAndSettle();
      // F4: progress tab is the dashboard; F7: bug tab is the form page.
      if (title == Strings.tabProgress) {
        expect(find.byType(ProgressDashboardPage), findsOneWidget);
      } else if (title == Strings.tabBug) {
        expect(find.byType(BugReportPage), findsOneWidget);
      } else if (title == Strings.tabAi) {
        // F9: the AI tab is AiPage, not a placeholder.
        expect(find.byType(AiPage), findsOneWidget, reason: 'tab $title');
      } else {
        expect(_pageTitle(title), findsOneWidget, reason: 'tab $title');
      }
    }
  });

  testWidgets('/login route shows the login form', (tester) async {
    await tester.pumpWidget(_app(initial: AppRoutes.login));
    await tester.pumpAndSettle();
    expect(find.text(Strings.loginTitle), findsOneWidget);
    expect(find.byKey(const Key('phone-field')), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('dark and light themes both build', (tester) async {
    for (final mode in [Brightness.light, Brightness.dark]) {
      tester.platformDispatcher.platformBrightnessTestValue = mode;
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(Scaffold).first);
      expect(Theme.of(context).brightness, mode);
    }
    addTearDown(tester.platformDispatcher.clearAllTestValues);
  });
}
