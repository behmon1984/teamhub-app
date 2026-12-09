import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/account/data/account_repository.dart';
import 'features/auth/data/auth_controller.dart';
import 'features/auth/data/auth_providers.dart';
import 'router.dart';
import 'ui/l10n.dart';
import 'ui/theme.dart';

class TeamHubApp extends ConsumerStatefulWidget {
  const TeamHubApp({super.key, this.router});

  /// Injectable for tests.
  final GoRouter? router;

  @override
  ConsumerState<TeamHubApp> createState() => _TeamHubAppState();
}

class _TeamHubAppState extends ConsumerState<TeamHubApp> {
  final _authChanged = ValueNotifier<int>(0);
  late final GoRouter _router =
      widget.router ??
      buildRouter(
        authState: () => ref.read(authControllerProvider),
        refreshListenable: _authChanged,
      );

  @override
  void initState() {
    super.initState();
    // Widgets read the messages from a global, so rebuild all of them (state
    // is kept) when the language changes.
    ref.listenManual(localeProvider, (_, _) => _rebuildAll());
    if (widget.router == null) {
      ref.listenManual(authControllerProvider, (_, _) => _authChanged.value++);
      // Keeps the realtime channel in sync with the auth state.
      ref.listenManual(realtimeClientProvider, (_, _) {});
    }
  }

  void _rebuildAll() {
    void visit(Element element) {
      element.markNeedsBuild();
      element.visitChildren(visit);
    }

    (context as Element).visitChildren(visit);
  }

  @override
  void dispose() {
    _authChanged.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (_) => l10n.appName,
      routerConfig: _router,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
    );
  }
}
