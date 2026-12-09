import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/app.dart';
import 'package:teamhub_app/features/account/ui/account_page.dart';
import 'package:teamhub_app/router.dart';

import 'support/fakes.dart';
import 'support/spaces_fakes.dart';

void main() {
  testWidgets('header person icon opens /account', (tester) async {
    final router = buildRouter();
    await tester.pumpWidget(
      ProviderScope(
        overrides: shellOverrides(
          adapter: FakeAdapter(
            (o) => o.path == '/v1/spaces'
                ? jsonBody(pageJson([spaceJson('s1', 'فضای الف')]))
                : o.path == '/v1/me/sessions'
                ? jsonBody({'items': []})
                : o.path == '/v1/me'
                ? jsonBody(meJson())
                : jsonBody({'total': 0, 'channels': []}),
          ),
          realtime: FakeRealtime(),
        ),
        child: TeamHubApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    final icon = find.byKey(const Key('open-account'));
    expect(icon, findsOneWidget);
    expect(find.byTooltip('حساب کاربری'), findsOneWidget);
    await tester.tap(icon);
    await tester.pumpAndSettle();
    expect(find.byType(AccountPage), findsOneWidget);
  });
}
