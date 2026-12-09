import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ui/format.dart';
import '../../../ui/theme.dart';
import '../../media/data/media_models.dart';
import '../../media/data/media_providers.dart';
import '../data/progress_models.dart';
import 'progress_strings.dart';

Color stateGroupColor(AppColors c, StateGroup g) => switch (g) {
  StateGroup.backlog => c.textMuted,
  StateGroup.unstarted => c.statusSync,
  StateGroup.started => c.statusInProgress,
  StateGroup.completed => c.statusCompleted,
  StateGroup.cancelled => c.textSecondary,
};

Color priorityColor(AppColors c, Priority p) => switch (p) {
  Priority.urgent => c.statusCritical,
  Priority.high => c.statusInProgress,
  Priority.medium => c.statusSync,
  Priority.low => c.textMuted,
};

/// Small coloured pill (state, priority, kind, label).
class PillChip extends StatelessWidget {
  const PillChip({super.key, required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadii.full),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(text, style: AppText.badgeLabel.copyWith(color: color)),
    );
  }
}

class StateChip extends StatelessWidget {
  const StateChip({super.key, required this.group, this.name});

  final StateGroup group;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final label = (name != null && name!.isNotEmpty)
        ? name!
        : ProgressStrings.stateGroup(group);
    return PillChip(
      text: label,
      color: stateGroupColor(context.appColors, group),
    );
  }
}

class PriorityChip extends StatelessWidget {
  const PriorityChip({super.key, required this.priority});

  final Priority priority;

  @override
  Widget build(BuildContext context) => PillChip(
    text: ProgressStrings.priorityLabel(priority),
    color: priorityColor(context.appColors, priority),
  );
}

/// Thin progress bar for a 0..1 [fraction].
class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.fraction, this.color});

  final double fraction;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.full),
      child: LinearProgressIndicator(
        value: fraction.clamp(0, 1).toDouble(),
        minHeight: 8,
        backgroundColor: colors.surface3,
        color: color ?? colors.brand,
      ),
    );
  }
}

/// One row of a work-item list.
class WorkItemTile extends StatelessWidget {
  const WorkItemTile({super.key, required this.item, required this.onTap});

  final WorkItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: AppText.bodyLg.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StateChip(group: item.stateGroup, name: item.stateName),
                  PriorityChip(priority: item.priority),
                  if (item.kind == WorkItemKind.bug)
                    PillChip(
                      text: ProgressStrings.kind(item.kind),
                      color: colors.statusCritical,
                    ),
                  Text(
                    item.assignee?.name ?? ProgressStrings.unassigned,
                    style: AppText.bodySm.copyWith(color: colors.textSecondary),
                  ),
                  if (item.dueDate != null)
                    Text(
                      formatDate(item.dueDate!),
                      style: AppText.bodySm.copyWith(color: colors.textMuted),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Read-only list of server attachments (images get a thumbnail through the
/// signed URL; the token is never put in a URL).
class AttachmentsView extends StatelessWidget {
  const AttachmentsView({super.key, required this.attachments});

  final List<Attachment> attachments;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final a in attachments) _AttachmentRow(attachment: a)],
    );
  }
}

class _AttachmentRow extends ConsumerWidget {
  const _AttachmentRow({required this.attachment});

  final Attachment attachment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final isImage = attachment.kind == AttachmentKind.image;
    Widget leading = Icon(switch (attachment.kind) {
      AttachmentKind.image => Icons.image_outlined,
      AttachmentKind.video => Icons.videocam_outlined,
      AttachmentKind.audio => Icons.audiotrack_outlined,
    }, color: colors.textSecondary);
    if (isImage) {
      final url = ref.watch(attachmentUrlProvider(attachment.id));
      final u = url.value;
      if (u != null) {
        leading = ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          child: Image.network(
            u,
            width: 44,
            height: 44,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => leading,
          ),
        );
      }
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 44, height: 44, child: Center(child: leading)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attachment.filename,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyMd.copyWith(color: colors.textPrimary),
                ),
                Text(
                  formatFileSize(attachment.sizeBytes),
                  style: AppText.bodySm.copyWith(color: colors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
