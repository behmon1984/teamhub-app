import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:teamhub_app/app.dart';
import 'package:teamhub_app/features/spaces/ui/space_switcher.dart';
import 'package:teamhub_app/features/spaces/ui/state_views.dart';
import 'package:teamhub_app/router.dart';
import 'package:teamhub_app/ui/app_shell.dart';
import 'package:teamhub_app/ui/strings.dart';

import 'support/fakes.dart';
import 'support/spaces_fakes.dart';

Widget _app(
  FakeAdapter adapter, {
  FakeRealtime? realtime,
  FakeAuth? auth,
  MemorySpaceStore? store,
}) => ProviderScope(
  overrides: shellOverrides(
    adapter: adapter,
    realtime: realtime ?? FakeRealtime(),
    fakeAuth: auth,
    store: store,
  ),
  child: TeamHubApp(router: buildRouter()),
);

FakeAdapter _api({
  List<Map<String, dynamic>>? spaces,
  int unread = 0,
  int? spacesStatus,
}) => FakeAdapter((o) {
  if (o.path == '/v1/spaces') {
    if (spacesStatus != null) {
      return jsonBody(problem(spacesStatus, 'not_found'), spacesStatus);
    }
    return jsonBody(pageJson(spaces ?? []));
  }
  return jsonBody({'total': unread, 'channels': []});
});

void main() {
  testWidgets('header shows space name and the bottom sheet switches', (
    tester,
  ) async {
    final store = MemorySpaceStore();
    await tester.pumpWidget(
      _app(
        _api(
          spaces: [
            spaceJson('s1', 'فضای الف'),
            spaceJson('s2', 'فضای ب', 'viewer'),
          ],
        ),
        store: store,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('فضای الف')),
      findsOneWidget,
    );

    await tester.tap(find.byType(SpaceSwitcher));
    await tester.pumpAndSettle();
    expect(find.text(SpacesStrings.roleAdmin), findsOneWidget);
    expect(find.text(SpacesStrings.roleViewer), findsOneWidget);

    await tester.tap(find.text('فضای ب'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('فضای ب')),
      findsOneWidget,
    );
    expect(store.id, 's2');
  });

  testWidgets('no spaces -> empty state with logout', (tester) async {
    final auth = FakeAuth(signedIn());
    await tester.pumpWidget(_app(_api(spaces: []), auth: auth));
    await tester.pumpAndSettle();

    expect(find.text(SpacesStrings.noSpaces), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    await tester.tap(find.text(SpacesStrings.logout));
    await tester.pumpAndSettle();
    expect(auth.signOuts, 1);
  });

  testWidgets('error state shows Persian message and retries', (tester) async {
    final adapter = _api(spacesStatus: 404);
    await tester.pumpWidget(_app(adapter));
    await tester.pumpAndSettle();

    expect(find.text(SpacesStrings.notFound), findsOneWidget);
    adapter.handler = _api(spaces: [spaceJson('s1', 'فضای الف')]).handler;
    await tester.tap(find.text(SpacesStrings.retry));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text(SpacesStrings.notFound), findsNothing);
  });

  testWidgets('messages tab badge follows unread and realtime events', (
    tester,
  ) async {
    final rt = FakeRealtime();
    final adapter = _api(spaces: [spaceJson('s1', 'ف')], unread: 3);
    await tester.pumpWidget(_app(adapter, realtime: rt));
    await tester.pumpAndSettle();

    // F8: the header bell also has a Badge; scope to the bottom bar.
    final tabBadge = find.descendant(
      of: find.byType(NavigationBar),
      matching: find.byType(Badge),
    );
    expect(tabBadge, findsOneWidget);
    expect(
      find.descendant(of: tabBadge, matching: find.text('۳')),
      findsOneWidget,
    );

    adapter.handler = _api(spaces: [spaceJson('s1', 'ف')], unread: 0).handler;
    rt.emit('message.created');
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(tester.widget<Badge>(tabBadge).isLabelVisible, isFalse);
  });

  testWidgets('header actions slot renders the given widgets', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: shellOverrides(
          adapter: _api(spaces: [spaceJson('s1', 'فضای الف')]),
          realtime: FakeRealtime(),
        ),
        child: TeamHubApp(
          router: GoRouter(
            routes: [
              StatefulShellRoute.indexedStack(
                builder: (c, s, shell) => AppShell(
                  navigationShell: shell,
                  actions: const [Icon(Icons.person, key: Key('act'))],
                ),
                branches: [
                  StatefulShellBranch(
                    routes: [
                      GoRoute(
                        path: '/',
                        builder: (c, s) => Text(Strings.tabProgress),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('act')), findsOneWidget);
  });
}
