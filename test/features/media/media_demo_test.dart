import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/features/auth/data/auth_providers.dart';
import 'package:teamhub_app/features/media/data/media_providers.dart';
import 'package:teamhub_app/features/media/data/media_services.dart';
import 'package:teamhub_app/features/media/ui/attachment_widgets.dart';
import 'package:teamhub_app/router.dart';
import 'package:teamhub_app/ui/theme.dart';

import '../../support/media_fakes.dart';

void main() {
  testWidgets('/dev/media shows every media widget (debug builds)', (t) async {
    expect(kDebugMode, isTrue, reason: 'tests run in debug mode');
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          mediaRepositoryProvider.overrideWithValue(FakeMediaRepository()),
          realtimeClientProvider.overrideWithValue(FakeRealtime()),
          recorderFactoryProvider.overrideWithValue(() => FakeRecorder()),
        ],
        child: MaterialApp.router(
          theme: AppTheme.dark,
          locale: const Locale('fa', 'IR'),
          routerConfig: buildRouter(initialLocation: AppRoutes.devMedia),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byType(ComposerAttachmentsBar), findsOneWidget);
    expect(find.byKey(const Key('attachment-picker')), findsOneWidget);
    expect(find.byKey(const Key('voice-record-start')), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });
}
