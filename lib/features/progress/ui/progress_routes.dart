import 'package:go_router/go_router.dart';

import 'project_work_items_page.dart';
import 'progress_dashboard_page.dart';
import 'team_planning_page.dart';
import 'work_item_detail_page.dart';

/// Locations of the progress tab (F4). Other features link to a work item
/// with `context.push(ProgressRoutes.workItem(id))`.
abstract final class ProgressRoutes {
  static const dashboard = '/progress';
  static String project(String projectId) => '/progress/projects/$projectId';
  static String team(String projectId) => '/progress/projects/$projectId/team';
  static String workItem(String id) => '/work-items/$id';
}

/// Branch of the Progress tab: dashboard, project list, team planning.
StatefulShellBranch progressBranch() {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: ProgressRoutes.dashboard,
        builder: (context, state) => const ProgressDashboardPage(),
        routes: [
          GoRoute(
            path: 'projects/:projectId',
            builder: (context, state) => ProjectWorkItemsPage(
              projectId: state.pathParameters['projectId']!,
            ),
            routes: [
              GoRoute(
                path: 'team',
                builder: (context, state) => TeamPlanningPage(
                  projectId: state.pathParameters['projectId']!,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// Full-screen routes outside the shell (hide the bottom navigation).
List<RouteBase> progressTopLevelRoutes() => [
  GoRoute(
    path: '/work-items/:id',
    builder: (context, state) =>
        WorkItemDetailPage(workItemId: state.pathParameters['id']!),
  ),
];
