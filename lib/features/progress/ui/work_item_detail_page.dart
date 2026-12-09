import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../ui/format.dart';
import '../../../ui/l10n.dart';
import '../../../ui/theme.dart';
import '../../media/ui/voice_note_tile.dart';
import '../../spaces/data/models.dart';
import '../../spaces/data/spaces_providers.dart';
import '../../spaces/ui/state_views.dart';
import '../data/progress_models.dart';
import '../data/progress_providers.dart';
import 'comments_section.dart';
import 'edit_assign_sheet.dart';
import 'progress_routes.dart';
import 'progress_strings.dart';
import 'progress_widgets.dart';
import 'relation_picker.dart';

/// Work-item detail (mockups 05 + 06): properties, checklist, relations and
/// comments; edit/assign through [showEditAssignSheet].
class WorkItemDetailPage extends ConsumerWidget {
  const WorkItemDetailPage({super.key, required this.workItemId});

  final String workItemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(progressSyncProvider);
    final item = ref.watch(workItemProvider(workItemId));
    final canEdit =
        ref.watch(currentSpaceProvider).value?.myRole != Role.viewer;

    return Scaffold(
      appBar: AppBar(
        title: Text(ProgressStrings.taskTitle),
        actions: [
          if (canEdit && item.hasValue)
            IconButton(
              tooltip: ProgressStrings.edit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => showEditAssignSheet(context, item.value!),
            ),
        ],
      ),
      body: item.when(
        skipLoadingOnRefresh: true,
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          error: e,
          onRetry: () => ref.invalidate(workItemProvider(workItemId)),
        ),
        data: (wi) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(commentsProvider(workItemId));
            ref.invalidate(workItemProvider(workItemId));
            await ref.read(workItemProvider(workItemId).future);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.base),
            children: [
              _Header(item: wi),
              const SizedBox(height: AppSpacing.base),
              _Properties(item: wi),
              if ((wi.description ?? '').isNotEmpty)
                _Section(
                  title: ProgressStrings.description,
                  child: _Body(wi.description!),
                ),
              if ((wi.reproSteps ?? '').isNotEmpty)
                _Section(
                  title: ProgressStrings.reproSteps,
                  child: _Body(wi.reproSteps!),
                ),
              if (wi.checklist.isNotEmpty)
                _Section(
                  title: ProgressStrings.checklist,
                  child: _ChecklistView(items: wi.checklist),
                ),
              if (wi.voice != null)
                _Section(
                  title: ProgressStrings.voice,
                  child: VoiceNoteTile(
                    voiceId: wi.voice!.id,
                    initial: wi.voice,
                  ),
                ),
              if (wi.attachments.isNotEmpty)
                _Section(
                  title: ProgressStrings.attachments,
                  child: AttachmentsView(attachments: wi.attachments),
                ),
              _Section(
                title: ProgressStrings.relations,
                trailing: canEdit
                    ? TextButton.icon(
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(ProgressStrings.addRelation),
                        onPressed: () => showRelationPicker(context, wi),
                      )
                    : null,
                child: _Relations(item: wi, canEdit: canEdit),
              ),
              _Section(
                title: ProgressStrings.comments,
                child: CommentsSection(
                  workItemId: workItemId,
                  canComment: canEdit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.item});
  final WorkItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.title,
          style: AppText.headlineMd.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            StateChip(group: item.stateGroup, name: item.stateName),
            PriorityChip(priority: item.priority),
            PillChip(
              text: ProgressStrings.kind(item.kind),
              color: item.kind == WorkItemKind.bug
                  ? colors.statusCritical
                  : colors.statusSync,
            ),
            for (final l in item.labels)
              PillChip(text: l, color: colors.textSecondary),
          ],
        ),
      ],
    );
  }
}

class _Properties extends StatelessWidget {
  const _Properties({required this.item});
  final WorkItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    Widget row(String k, String v) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              k,
              style: AppText.bodySm.copyWith(color: colors.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              v,
              style: AppText.bodyMd.copyWith(color: colors.textPrimary),
            ),
          ),
        ],
      ),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.base),
        child: Column(
          children: [
            row(
              ProgressStrings.assignee,
              item.assignee?.name ?? ProgressStrings.unassigned,
            ),
            row(
              ProgressStrings.cycleLabel,
              item.cycle?.name ?? ProgressStrings.noCycle,
            ),
            if (item.dueDate != null)
              row(ProgressStrings.dueDate, formatDate(item.dueDate!)),
            if (item.estimatePoints != null)
              row(
                ProgressStrings.estimate,
                l10n.progressPointsValue(
                  item.estimatePoints!,
                  localizeDigits(
                    item.estimatePoints!.toStringAsFixed(
                      item.estimatePoints! % 1 == 0 ? 0 : 1,
                    ),
                  ),
                ),
              ),
            if (item.createdBy != null)
              row(ProgressStrings.createdBy, item.createdBy!.name),
            row(ProgressStrings.createdAt, formatDate(item.createdAt)),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppText.headlineSm.copyWith(
                    color: context.appColors.textPrimary,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppText.bodyMd.copyWith(color: context.appColors.textSecondary),
  );
}

class _ChecklistView extends StatelessWidget {
  const _ChecklistView({required this.items});
  final List<Checklist> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      children: [
        for (final c in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Icon(
                  c.done ? Icons.check_box : Icons.check_box_outline_blank,
                  size: 20,
                  color: c.done ? colors.statusCompleted : colors.textMuted,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    c.text,
                    style: AppText.bodyMd.copyWith(
                      color: c.done ? colors.textMuted : colors.textPrimary,
                      decoration: c.done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Relations extends ConsumerWidget {
  const _Relations({required this.item, required this.canEdit});

  final WorkItem item;
  final bool canEdit;

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    WorkItemRef r,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ProgressStrings.removeRelation),
        content: Text('${ProgressStrings.removeRelationConfirm}\n${r.title}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ProgressStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ProgressStrings.removeRelation),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(workItemProvider(item.id).notifier).removeRelation(r.id);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '${ProgressStrings.relationFailed}: ${apiErrorMessage(e)}',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    if (item.blockedBy.isEmpty && item.blocks.isEmpty) {
      return Text(
        ProgressStrings.noRelations,
        style: AppText.bodyMd.copyWith(color: colors.textMuted),
      );
    }
    Widget group(String title, List<WorkItemRef> refs) {
      if (refs.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Text(
              title,
              style: AppText.bodySm.copyWith(color: colors.textSecondary),
            ),
          ),
          for (final r in refs)
            Card(
              margin: const EdgeInsets.only(top: 6),
              child: ListTile(
                dense: true,
                onTap: () => context.push(ProgressRoutes.workItem(r.id)),
                title: Text(r.title),
                subtitle: r.stateGroup == null
                    ? null
                    : Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: StateChip(group: r.stateGroup!),
                      ),
                trailing: canEdit
                    ? IconButton(
                        tooltip: ProgressStrings.removeRelation,
                        icon: const Icon(Icons.link_off),
                        onPressed: () => _remove(context, ref, r),
                      )
                    : null,
              ),
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        group(ProgressStrings.blockedBy, item.blockedBy),
        group(ProgressStrings.blocks, item.blocks),
      ],
    );
  }
}
