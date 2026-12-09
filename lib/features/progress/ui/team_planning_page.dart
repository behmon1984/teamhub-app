import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../ui/format.dart';
import '../../../ui/l10n.dart';
import '../../../ui/theme.dart';
import '../../spaces/ui/state_views.dart';
import '../data/progress_models.dart';
import '../data/progress_providers.dart';
import 'progress_routes.dart';
import 'progress_strings.dart';
import 'progress_widgets.dart';

/// Team planning (mockup 09, reduced): active work items per assignee, built
/// from the project's work-item list. Dependency graph / matrix / delay
/// simulator belong to THUB-19.
class TeamPlanningPage extends ConsumerWidget {
  const TeamPlanningPage({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(allWorkItemsProvider(projectId));
    return Scaffold(
      appBar: AppBar(title: Text(ProgressStrings.teamTitle)),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(allWorkItemsProvider(projectId));
          await ref.read(allWorkItemsProvider(projectId).future);
        },
        child: all.when(
          skipLoadingOnRefresh: true,
          loading: () => const LoadingView(),
          error: (e, _) => ErrorView(
            error: e,
            onRetry: () => ref.invalidate(allWorkItemsProvider(projectId)),
          ),
          data: (items) {
            final active = [
              for (final i in items)
                if (i.stateGroup != StateGroup.completed &&
                    i.stateGroup != StateGroup.cancelled)
                  i,
            ];
            if (active.isEmpty) {
              return ListView(
                children: [
                  const SizedBox(height: 120),
                  Center(child: Text(ProgressStrings.noTeamData)),
                ],
              );
            }
            final groups = <String, List<WorkItem>>{};
            final names = <String, String>{};
            for (final i in active) {
              final key = i.assignee?.id ?? '';
              names[key] = i.assignee?.name ?? ProgressStrings.unassigned;
              (groups[key] ??= []).add(i);
            }
            final keys = groups.keys.toList()
              ..sort((a, b) => groups[b]!.length.compareTo(groups[a]!.length));
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.base),
              children: [
                for (final k in keys)
                  _MemberCard(
                    name: names[k]!,
                    items: groups[k]!,
                    fraction: groups[k]!.length / active.length,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({
    required this.name,
    required this.items,
    required this.fraction,
  });

  final String name;
  final List<WorkItem> items;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ExpansionTile(
        title: Text(name),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${l10n.progressActiveCount(items.length, localizeDigits(items.length))}'
                ' · ${l10n.progressWorkloadShare(formatPercent((fraction * 100).round()))}',
                style: AppText.bodySm.copyWith(color: colors.textSecondary),
              ),
              const SizedBox(height: 4),
              ProgressBar(fraction: fraction),
            ],
          ),
        ),
        children: [
          for (final i in items)
            ListTile(
              dense: true,
              title: Text(i.title),
              subtitle: Align(
                alignment: AlignmentDirectional.centerStart,
                child: StateChip(group: i.stateGroup, name: i.stateName),
              ),
              onTap: () => context.push(ProgressRoutes.workItem(i.id)),
            ),
        ],
      ),
    );
  }
}
