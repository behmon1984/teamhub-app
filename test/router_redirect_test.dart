import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/api/models.dart';
import 'package:teamhub_app/app.dart';
import 'package:teamhub_app/features/auth/data/auth_controller.dart';
import 'package:teamhub_app/router.dart';

import 'support/fakes.dart';
import 'support/spaces_fakes.dart';

void main() {
  Future<String> locationFor(
    WidgetTester tester,
    AuthState state,
    String initial,
  ) async {
    final router = buildRouter(
      initialLocation: initial,
      authState: () => state,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: shellOverrides(
          adapter: FakeAdapter(
            (o) => o.path == '/v1/spaces'
                ? jsonBody(pageJson([spaceJson('s1', 'فضا')]))
                : jsonBody({'total': 0, 'channels': []}),
          ),
          realtime: FakeRealtime(),
          auth: state,
        ),
        child: TeamHubApp(router: router),
      ),
    );
    await tester.pumpAndSettle();
    return router.routeInformationProvider.value.uri.path;
  }

  testWidgets('signedOut -> /login', (tester) async {
    expect(
      await locationFor(tester, const AuthSignedOut(), AppRoutes.messages),
      AppRoutes.login,
    );
  });

  testWidgets('signedIn on /login -> home', (tester) async {
    const me = Me(
      id: 'i',
      phone: '09120000000',
      name: 'n',
      isSuperadmin: false,
    );
    expect(
      await locationFor(tester, const AuthSignedIn(me), AppRoutes.login),
      AppRoutes.progress,
    );
  });

  testWidgets('unknown -> no redirect', (tester) async {
    expect(
      await locationFor(tester, const AuthUnknown(), AppRoutes.messages),
      AppRoutes.messages,
    );
  });
}
