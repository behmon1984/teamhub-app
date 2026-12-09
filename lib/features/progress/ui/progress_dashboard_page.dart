import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../ui/format.dart';
import '../../../ui/l10n.dart';
import '../../../ui/theme.dart';
import '../../spaces/data/models.dart';
import '../../spaces/data/spaces_providers.dart';
import '../../spaces/ui/state_views.dart';
import '../data/progress_models.dart';
import '../data/progress_providers.dart';
import 'progress_routes.dart';
import 'progress_strings.dart';
import 'progress_widgets.dart';

/// An extra entry on the dashboard (e.g. the reports screen).
class ProgressDashboardAction {
  const ProgressDashboardAction({
    required this.label,
    required this.icon,
    required this.route,
  });

  final String label;
  final IconData icon;
  final String route;
}

/// Extra dashboard actions rendered as a row of buttons under the KPIs.
/// F9 adds its reports entry here, e.g.
/// `ProgressDashboardAction(label: ..., icon: Icons.assessment, route: '/reports')`.
List<ProgressDashboardAction> get progressDashboardActions => [
  ProgressDashboardAction(
    label: ProgressStrings.reports,
    icon: Icons.assessment,
    route: '/reports',
  ), // F9
];

/// Tab root: space KPIs, cycle progress and per-project progress.
class ProgressDashboardPage extends ConsumerWidget {
  const ProgressDashboardPage({super.key, this.actions});

  /// Overrides [progressDashboardActions] (tests).
  final List<ProgressDashboardAction>? actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(progressSyncProvider);
    final space = ref.watch(currentSpaceProvider).value;
    if (space == null) return const LoadingView();
    final progress = ref.watch(spaceProgressProvider(space.id));
    final projects =
        ref.watch(projectsProvider(space.id)).value ?? const <Project>[];
    final names = {for (final p in projects) p.id: p.name};

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(projectsProvider(space.id));
        ref.invalidate(spaceProgressProvider(space.id));
        await ref.read(spaceProgressProvider(space.id).future);
      },
      child: progress.when(
        skipLoadingOnRefresh: true,
        loading: () => const LoadingView(),
        error: (e, _) => _Scrollable(
          child: ErrorView(
            error: e,
            onRetry: () => ref.invalidate(spaceProgressProvider(space.id)),
          ),
        ),
        data: (data) => _Dashboard(
          data: data,
          names: names,
          actions: actions ?? progressDashboardActions,
        ),
      ),
    );
  }
}

/// Makes a non-list child pull-to-refreshable.
class _Scrollable extends StatelessWidget {
  const _Scrollable({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(height: c.maxHeight, child: child),
    ),
  );
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({
    required this.data,
    required this.names,
    required this.actions,
  });

  final SpaceProgress data;
  final Map<String, String> names;
  final List<ProgressDashboardAction> actions;

  @override
  Widget build(BuildContext context) {
    final cycles = [
      for (final p in data.projects)
        if (p.currentCycle != null) (p, p.currentCycle!),
    ];
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.base),
      children: [
        _SyncBanner(sync: data.sync, generatedAt: data.generatedAt),
        const SizedBox(height: AppSpacing.base),
        _KpiGrid(kpis: data.kpis),
        if (actions.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.base),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final a in actions)
                ActionChip(
                  avatar: Icon(a.icon, size: 18),
                  label: Text(a.label),
                  onPressed: () => context.push(a.route),
                ),
            ],
          ),
        ],
        if (cycles.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          _SectionTitle(ProgressStrings.cycleProgress),
          for (final (p, c) in cycles)
            _CycleCard(projectName: names[p.projectId], cycle: c),
        ],
        const SizedBox(height: AppSpacing.lg),
        _SectionTitle(ProgressStrings.activeProjects),
        if (data.projects.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Center(
              child: Text(
                ProgressStrings.noProjects,
                style: AppText.bodyMd.copyWith(
                  color: context.appColors.textSecondary,
                ),
              ),
            ),
          ),
        for (final p in data.projects)
          _ProjectCard(
            progress: p,
            name: names[p.projectId] ?? ProgressStrings.workItems,
          ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Text(
      text,
      style: AppText.headlineSm.copyWith(color: context.appColors.textPrimary),
    ),
  );
}

class _SyncBanner extends StatelessWidget {
  const _SyncBanner({required this.sync, this.generatedAt});

  final SyncHealth sync;
  final DateTime? generatedAt;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final (label, color) = switch (sync.status) {
      SyncStatus.ok => (ProgressStrings.syncOk, colors.statusCompleted),
      SyncStatus.lagging => (
        ProgressStrings.syncLagging,
        colors.statusInProgress,
      ),
      SyncStatus.down => (ProgressStrings.syncDown, colors.statusCritical),
    };
    final last = sync.lastWebhookAt ?? sync.lastReconcileAt ?? generatedAt;
    return Row(
      children: [
        Icon(Icons.circle, size: 10, color: color),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            last == null
                ? label
                : '$label · ${ProgressStrings.lastSync}: ${formatRelativeTime(last)}',
            style: AppText.bodySm.copyWith(color: colors.textSecondary),
          ),
        ),
      ],
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.kpis});

  final KpiCounts kpis;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final tiles = <(String, int?, Color)>[
      (ProgressStrings.kpiOpenTasks, kpis.openTasks, colors.statusInProgress),
      (ProgressStrings.kpiOpenBugs, kpis.openBugs, colors.statusCritical),
      (
        ProgressStrings.kpiDoneThisWeek,
        kpis.doneThisWeek,
        colors.statusCompleted,
      ),
      (ProgressStrings.kpiOverdue, kpis.overdue, colors.statusCritical),
      (ProgressStrings.kpiUnassigned, kpis.unassigned, colors.statusSync),
    ];
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final (label, value, color) in tiles)
          if (value != null) _KpiTile(label: label, value: value, color: color),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: 104,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface2,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localizeDigits(value),
            style: AppText.headlineMd.copyWith(color: color),
          ),
          Text(
            label,
            style: AppText.bodySm.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _CycleCard extends StatelessWidget {
  const _CycleCard({required this.cycle, this.projectName});

  final CycleProgress cycle;
  final String? projectName;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final percent = (cycle.fraction * 100).round();
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.base),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    cycle.name ?? ProgressStrings.cycle,
                    style: AppText.bodyLg.copyWith(color: colors.textPrimary),
                  ),
                ),
                Text(
                  l10n.progressPercentComplete(formatPercent(percent)),
                  style: AppText.bodyMd.copyWith(color: colors.brand),
                ),
              ],
            ),
            if (projectName != null)
              Text(
                projectName!,
                style: AppText.bodySm.copyWith(color: colors.textSecondary),
              ),
            const SizedBox(height: AppSpacing.sm),
            ProgressBar(fraction: cycle.fraction),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${l10n.progressDoneOfTotal(cycle.total, localizeDigits(cycle.done), localizeDigits(cycle.total))}'
              '${cycle.endDate == null ? '' : ' · ${formatDate(cycle.endDate!)}'}',
              style: AppText.bodySm.copyWith(color: colors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.progress, required this.name});

  final ProjectProgress progress;
  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final percent = (progress.fraction * 100).round();
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.xl),
        onTap: () => context.push(ProgressRoutes.project(progress.projectId)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.base),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: AppText.bodyLg.copyWith(color: colors.textPrimary),
                    ),
                  ),
                  Text(
                    formatPercent(percent),
                    style: AppText.bodyMd.copyWith(color: colors.brand),
                  ),
                  // Points forward; mirrored automatically in RTL.
                  Icon(Icons.chevron_right, color: colors.textMuted),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              ProgressBar(fraction: progress.fraction),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.progressDoneOfTotal(
                  progress.total,
                  localizeDigits(progress.done),
                  localizeDigits(progress.total),
                ),
                style: AppText.bodySm.copyWith(color: colors.textMuted),
              ),
              if (progress.newFeatures.isNotEmpty ||
                  progress.fixedBugs.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 6,
                  children: [
                    if (progress.newFeatures.isNotEmpty)
                      PillChip(
                        text:
                            '${ProgressStrings.newFeatures}: ${localizeDigits(progress.newFeatures.length)}',
                        color: colors.statusCompleted,
                      ),
                    if (progress.fixedBugs.isNotEmpty)
                      PillChip(
                        text:
                            '${ProgressStrings.fixedBugs}: ${localizeDigits(progress.fixedBugs.length)}',
                        color: colors.statusSync,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
