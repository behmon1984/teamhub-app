import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../api/api_exception.dart';
import '../../../ui/format.dart';
import '../../../ui/l10n.dart';
import '../../../ui/theme.dart';
import '../../spaces/data/models.dart' show Project;
import '../../spaces/data/spaces_providers.dart';
import '../../spaces/ui/state_views.dart';
import '../data/reports_models.dart';
import '../data/reports_providers.dart';
import 'reports_strings.dart';

/// Reports: weekly digest, per-project progress, sync health and the event
/// feed of the current space. Reached from the progress dashboard (route only
/// on this branch; see the F9 report).
class ReportsPage extends ConsumerWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final space = ref.watch(currentSpaceProvider);
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        toolbarHeight: 64,
        titleSpacing: AppSpacing.base,
        title: Text(
          ReportsStrings.title,
          style: AppText.headlineLgMobile.copyWith(color: colors.textPrimary),
        ),
      ),
      body: space.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(
          error: error,
          onRetry: () => ref.invalidate(spacesProvider),
        ),
        data: (current) => current == null
            ? Center(
                child: Text(
                  ReportsStrings.noSpace,
                  style: AppText.bodyMd.copyWith(color: colors.textSecondary),
                ),
              )
            : _ReportBody(spaceId: current.id),
      ),
    );
  }
}

class _ReportBody extends ConsumerWidget {
  const _ReportBody({required this.spaceId});

  final String spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final digest = ref.watch(digestProvider(spaceId));
    final progress = ref.watch(spaceProgressProvider(spaceId));
    final projects =
        ref.watch(projectsProvider(spaceId)).value ?? const <Project>[];

    void retryDigest() => ref.invalidate(digestProvider(spaceId));
    void retryProgress() => ref.invalidate(spaceProgressProvider(spaceId));

    return RefreshIndicator(
      onRefresh: () async {
        ref
          ..invalidate(digestProvider(spaceId))
          ..invalidate(spaceProgressProvider(spaceId))
          ..invalidate(spaceEventsProvider(spaceId))
          ..invalidate(projectsProvider(spaceId));
      },
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.base),
        children: [
          _Header(digest: digest),
          const SizedBox(height: AppSpacing.lg),
          _Section(
            title: ReportsStrings.syncTitle,
            child: _guard(
              progress,
              retryProgress,
              (p) => _SyncCard(sync: p.sync),
            ),
          ),
          _Section(
            title: ReportsStrings.kpiTitle,
            child: _guard(
              progress,
              retryProgress,
              (p) => _KpiGrid(kpis: p.kpis),
            ),
          ),
          _Section(
            title: ReportsStrings.progressTitle,
            child: _guard(
              progress,
              retryProgress,
              (p) => _ProgressList(progress: p, projects: projects),
            ),
          ),
          _Section(
            title: ReportsStrings.digestTitle,
            child: _guard(digest, retryDigest, (d) => _DigestBody(digest: d)),
          ),
          _Section(
            title: ReportsStrings.eventsTitle,
            child: _EventsList(spaceId: spaceId),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

/// Loading / error-with-retry / data for one [AsyncValue].
Widget _guard<T>(
  AsyncValue<T> value,
  VoidCallback retry,
  Widget Function(T data) builder,
) {
  return value.when(
    loading: () => const SizedBox(height: 120, child: LoadingView()),
    error: (error, _) => SizedBox(
      height: 200,
      child: ErrorView(error: error, onRetry: retry),
    ),
    data: builder,
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.digest});

  final AsyncValue<Digest> digest;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final week = digest.value?.weekOf;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ReportsStrings.subtitle,
          style: AppText.bodySm.copyWith(color: colors.textSecondary),
        ),
        if (week != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.reportsWeekStarting(formatDate(week)),
            style: AppText.labelCode.copyWith(color: colors.textMuted),
          ),
        ],
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadii.xl),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.base),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppText.headlineSm.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: AppSpacing.md),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _SyncCard extends StatelessWidget {
  const _SyncCard({required this.sync});

  final SyncHealth? sync;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final s = sync;
    if (s == null) {
      return Text(
        '—',
        style: AppText.bodyMd.copyWith(color: colors.textSecondary),
      );
    }
    final statusColor = switch (s.status) {
      SyncStatus.ok => colors.statusCompleted,
      SyncStatus.lagging => colors.statusInProgress,
      SyncStatus.down => colors.statusCritical,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(AppRadii.full),
          ),
          child: Text(
            ReportsStrings.syncStatus(s.status),
            style: AppText.badgeLabel.copyWith(
              color: statusColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _KeyValue(
          label: ReportsStrings.lastWebhook,
          value: _timeOrNever(s.lastWebhookAt),
        ),
        _KeyValue(
          label: ReportsStrings.lastReconcile,
          value: _timeOrNever(s.lastReconcileAt),
        ),
        _KeyValue(
          label: ReportsStrings.pendingEvents,
          value: localizeDigits(s.pendingEvents),
        ),
      ],
    );
  }

  static String _timeOrNever(DateTime? t) =>
      t == null ? ReportsStrings.never : formatDateTime(t);
}

class _KeyValue extends StatelessWidget {
  const _KeyValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppText.bodySm.copyWith(color: colors.textMuted),
            ),
          ),
          Text(
            value,
            style: AppText.bodySm.copyWith(color: colors.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.kpis});

  final KpiCounts? kpis;

  @override
  Widget build(BuildContext context) {
    final k = kpis;
    final tiles = <(String, int?)>[
      (ReportsStrings.kpiOpenBugs, k?.openBugs),
      (ReportsStrings.kpiOpenTasks, k?.openTasks),
      (ReportsStrings.kpiDoneThisWeek, k?.doneThisWeek),
      (ReportsStrings.kpiOverdue, k?.overdue),
      (ReportsStrings.kpiUnassigned, k?.unassigned),
    ];
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final (label, value) in tiles)
          _KpiTile(label: label, value: value),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({required this.label, required this.value});

  final String label;
  final int? value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SizedBox(
      width: 150,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppText.bodySm.copyWith(color: colors.textMuted),
              ),
              Text(
                value == null ? '—' : localizeDigits(value!),
                style: AppText.headlineSm.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressList extends StatelessWidget {
  const _ProgressList({required this.progress, required this.projects});

  final SpaceProgress progress;
  final List<Project> projects;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    if (progress.projects.isEmpty) {
      return _Empty(ReportsStrings.noProjects);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final p in progress.projects)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: _ProgressBar(
              name: _nameOf(projects, p.projectId),
              done: p.done,
              total: p.total,
              trackColor: colors.surface3,
              fillColor: colors.statusCompleted,
            ),
          ),
      ],
    );
  }

  static String _nameOf(List<Project> projects, String id) {
    for (final p in projects) {
      if (p.id == id) return p.name;
    }
    return '—';
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({
    required this.name,
    required this.done,
    required this.total,
    required this.trackColor,
    required this.fillColor,
  });

  final String name;
  final int done;
  final int total;
  final Color trackColor;
  final Color fillColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    // Ratio from done/total: the contract does not say whether `percent` is
    // 0..1 or 0..100, so it is not used.
    final ratio = total <= 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    final percent = (ratio * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                name,
                style: AppText.bodyMd.copyWith(color: colors.textPrimary),
              ),
            ),
            Text(
              '${l10n.reportsDoneOfTotal(localizeDigits(done), localizeDigits(total))} · '
              '${formatPercent(percent)}',
              style: AppText.bodySm.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.full),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            color: fillColor,
            backgroundColor: trackColor,
          ),
        ),
      ],
    );
  }
}

class _DigestBody extends StatelessWidget {
  const _DigestBody({required this.digest});

  final Digest digest;

  @override
  Widget build(BuildContext context) {
    if (digest.projects.isEmpty) return _Empty(ReportsStrings.noProjects);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _KpiGrid(kpis: digest.kpis),
        const SizedBox(height: AppSpacing.md),
        for (final entry in digest.projects)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: _DigestProjectBlock(entry: entry),
          ),
      ],
    );
  }
}

class _DigestProjectBlock extends StatelessWidget {
  const _DigestProjectBlock({required this.entry});

  final DigestProject entry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final completed = entry.completed ?? const <ProgressItem>[];
    final opened = entry.opened ?? const <WorkItemRef>[];
    final overdue = entry.overdue ?? const <WorkItemRef>[];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              entry.project.name,
              style: AppText.bodyMd.copyWith(
                color: colors.brand,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            _DigestGroup(
              label: ReportsStrings.completed,
              count: completed.length,
              lines: [
                for (final item in completed)
                  _Line(item.title, item.plainSummary),
              ],
            ),
            _DigestGroup(
              label: ReportsStrings.opened,
              count: opened.length,
              lines: [
                for (final item in opened)
                  _Line(item.title, ReportsStrings.stateGroup(item.stateGroup)),
              ],
            ),
            _DigestGroup(
              label: ReportsStrings.overdue,
              count: overdue.length,
              lines: [
                for (final item in overdue)
                  _Line(item.title, ReportsStrings.stateGroup(item.stateGroup)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Line {
  const _Line(this.title, this.note);
  final String title;
  final String? note;
}

class _DigestGroup extends StatelessWidget {
  const _DigestGroup({
    required this.label,
    required this.count,
    required this.lines,
  });

  final String label;
  final int count;
  final List<_Line> lines;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label (${localizeDigits(count)})',
            style: AppText.bodySm.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (lines.isEmpty)
            Text(
              ReportsStrings.nothing,
              style: AppText.bodySm.copyWith(color: colors.textMuted),
            )
          else
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xxs),
                child: Text(
                  line.note == null || line.note!.isEmpty
                      ? '• ${line.title}'
                      : '• ${line.title} — ${line.note}',
                  style: AppText.bodySm.copyWith(color: colors.textPrimary),
                ),
              ),
        ],
      ),
    );
  }
}

/// Event feed, latest first. Loads pages through [spaceEventsProvider].
class _EventsList extends ConsumerStatefulWidget {
  const _EventsList({required this.spaceId});

  final String spaceId;

  @override
  ConsumerState<_EventsList> createState() => _EventsListState();
}

class _EventsListState extends ConsumerState<_EventsList> {
  bool _loadingMore = false;

  Future<void> _loadMore() async {
    setState(() => _loadingMore = true);
    try {
      await ref.read(spaceEventsProvider(widget.spaceId).notifier).loadMore();
    } on ApiException {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(ReportsStrings.loadMoreFailed)),
          );
      }
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(spaceEventsProvider(widget.spaceId));
    return _guard(
      events,
      () => ref.invalidate(spaceEventsProvider(widget.spaceId)),
      (page) {
        if (page.items.isEmpty) return _Empty(ReportsStrings.noEvents);
        final sorted = [...page.items]
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final event in sorted) _EventTile(event: event),
            if (page.hasMore)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: _loadingMore ? null : _loadMore,
                  child: _loadingMore
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(ReportsStrings.loadMore),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _EventTile extends StatelessWidget {
  const _EventTile({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      ReportsStrings.source(event.source),
                      style: AppText.bodySm.copyWith(
                        color: colors.statusSync,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    formatDateTime(event.createdAt),
                    style: AppText.badgeLabel.copyWith(color: colors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                event.summary?.isNotEmpty == true ? event.summary! : event.type,
                style: AppText.bodySm.copyWith(color: colors.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: AppText.bodySm.copyWith(color: context.appColors.textMuted),
    );
  }
}
