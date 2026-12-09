import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../features/notes/ui/notes_screen.dart'; // F8
import '../features/notifications/ui/notifications_action.dart'; // F8
import '../features/spaces/data/spaces_providers.dart';
import '../features/spaces/ui/no_spaces_screen.dart';
import '../features/spaces/ui/space_switcher.dart';
import '../features/spaces/ui/state_views.dart';
import 'brand.dart';
import 'format.dart';
import 'l10n.dart';
import 'strings.dart';
import 'theme.dart';

/// Action icons shown at the end of the header (the mockup's profile slot).
/// Other features add theirs with one line, e.g. `const AccountAction(),`
/// (account) or `const NotificationsAction(),` (notifications).
final List<Widget> shellActions = <Widget>[
  // F2
  Builder(
    builder: (context) => IconButton(
      key: const Key('open-account'),
      tooltip: l10n.accountTitle,
      icon: const Icon(Symbols.person),
      onPressed: () => context.push('/account'),
    ),
  ),
  const NotesAction(), // F8
  const NotificationsAction(), // F8
];

/// Header + bottom-navigation shell with the mockup's 4 tabs:
/// Progress · Messages · Report bug · AI.
///
/// Gates the tabs on the current space: loading / error / no-space states are
/// full screen. Watches [unreadSyncProvider] (unread refresh); the realtime
/// client itself is started/stopped by `realtimeClientProvider` on auth state.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell, this.actions});

  final StatefulNavigationShell navigationShell;

  /// Header action icons; defaults to [shellActions].
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(unreadSyncProvider);
    final current = ref.watch(currentSpaceProvider);

    if (current.hasError && !current.hasValue) {
      return Scaffold(
        body: SafeArea(
          child: ErrorView(
            error: current.error!,
            onRetry: () => ref.invalidate(spacesProvider),
          ),
        ),
      );
    }
    if (!current.hasValue) {
      return const BrandSplash();
    }
    if (current.value == null) return const NoSpacesScreen();

    final unread = ref.watch(unreadProvider).value?.total ?? 0;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        titleSpacing: AppSpacing.base,
        title: const SpaceSwitcher(),
        actions: [...(actions ?? shellActions), const SizedBox(width: 8)],
      ),
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 12,
              offset: const Offset(0, -1),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) => navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          ),
          destinations: [
            NavigationDestination(
              icon: const Icon(Symbols.insights),
              label: Strings.tabProgress,
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: unread > 0,
                label: Text(
                  unread > 99
                      ? '+${localizeDigits(99)}'
                      : localizeDigits(unread),
                ),
                child: const Icon(Symbols.forum),
              ),
              label: Strings.tabMessages,
              tooltip: unread > 0
                  ? l10n.tabMessagesUnread(unread, localizeDigits(unread))
                  : null,
            ),
            // Same plain icon treatment as the other tabs: no standing glow.
            NavigationDestination(
              icon: const Icon(Symbols.pest_control),
              label: Strings.tabBug,
            ),
            NavigationDestination(
              icon: const Icon(Symbols.auto_awesome),
              label: Strings.tabAi,
            ),
          ],
        ),
      ),
    );
  }
}
