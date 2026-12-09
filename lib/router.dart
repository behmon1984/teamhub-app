import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'features/account/ui/account_page.dart';
import 'features/admin/ui/projects_admin_page.dart'; // superadmin
import 'features/ai/ui/ai_page.dart'; // F9
import 'features/auth/data/auth_controller.dart';
import 'features/auth/ui/login_page.dart';
import 'features/bug_report/ui/bug_report_page.dart'; // F7
import 'features/media/ui/media_demo_page.dart';
import 'features/progress/ui/progress_routes.dart'; // F4
import 'features/messages/ui/channel_page.dart'; // F5
import 'features/messages/ui/channels_page.dart'; // F5
import 'features/notes/ui/notes_screen.dart'; // F8
import 'features/notifications/ui/notifications_action.dart'; // F8
import 'features/notifications/ui/notifications_screen.dart'; // F8
import 'features/notifications/ui/preferences_screen.dart'; // F8
import 'features/reports/ui/reports_page.dart'; // F9
import 'ui/app_shell.dart';

abstract final class AppRoutes {
  static const progress = '/progress';
  static const messages = '/messages';
  static const bug = '/bug';
  static const ai = '/ai';
  static const login = '/login';
  static const account = '/account';
  // Superadmin: create / edit / delete projects (reached from /account).
  static const adminProjects = '/admin/projects';
  // F9: reports, reached from the progress dashboard (not a bottom-nav tab).
  static const reports = '/reports';

  /// F5: `/channels/:id` (thread: `/channels/:id/threads/:messageId`).
  static const channelPattern = '/channels/:id';

  /// Debug builds only: media toolkit demo.
  static const devMedia = '/dev/media';
}

/// [authState] null (tests, no auth wiring) disables the redirect.
/// unknown -> no redirect; signedOut -> /login; signedIn on /login -> home.
GoRouter buildRouter({
  String initialLocation = AppRoutes.progress,
  AuthState Function()? authState,
  Listenable? refreshListenable,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: refreshListenable,
    redirect: authState == null
        ? null
        : (context, state) {
            final onLogin = state.matchedLocation == AppRoutes.login;
            return switch (authState()) {
              AuthUnknown() => null,
              AuthSignedOut() => onLogin ? null : AppRoutes.login,
              AuthSignedIn() => onLogin ? AppRoutes.progress : null,
            };
          },
    routes: [
      if (kDebugMode)
        GoRoute(
          path: AppRoutes.devMedia,
          builder: (context, state) => const MediaDemoPage(),
        ),
      // F8
      GoRoute(
        path: notesPath,
        builder: (context, state) => const NotesScreen(),
      ),
      GoRoute(
        path: notificationsPath,
        builder: (context, state) => const NotificationsScreen(),
        routes: [
          GoRoute(
            path: 'preferences',
            builder: (context, state) => const PreferencesScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.account,
        builder: (context, state) => const AccountPage(),
      ),
      GoRoute(
        path: AppRoutes.adminProjects,
        builder: (context, state) => const ProjectsAdminPage(),
      ),
      ...progressTopLevelRoutes(), // F4
      // F5: channel + thread screens (full screen, above the shell).
      GoRoute(
        path: AppRoutes.channelPattern,
        builder: (context, state) =>
            ChannelPage(channelId: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'threads/:messageId',
            builder: (context, state) => ChannelPage(
              channelId: state.pathParameters['id']!,
              threadParentId: state.pathParameters['messageId'],
            ),
          ),
        ],
      ),
      // F9
      GoRoute(
        path: AppRoutes.reports,
        builder: (context, state) => const ReportsPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          progressBranch(), // F4
          // F5: messages tab root.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.messages,
                builder: (context, state) => const ChannelsPage(),
              ),
            ],
          ),
          // F7: the "Report bug" tab.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.bug,
                builder: (context, state) => const BugReportPage(),
              ),
            ],
          ),
          // F9: tab 4 is the AI / MCP page.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.ai,
                builder: (context, state) => const AiPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
