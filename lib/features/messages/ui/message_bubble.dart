import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../ui/format.dart';
import '../../../ui/theme.dart';
import '../../media/data/media_models.dart';
import '../../media/data/media_providers.dart';
import '../../media/ui/voice_note_tile.dart';
import '../data/mentions.dart';
import '../data/models.dart';
import 'messages_strings.dart';

String formatClock(DateTime t) {
  final l = t.toLocal();
  return localizeDigits(
    '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}',
  );
}

/// One message: author line, body (with highlighted @mentions), attachments,
/// voice note, work-item badge and the replies link.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.isMine,
    this.onLongPress,
    this.onOpenThread,
    this.onOpenWorkItem,
  });

  final Message message;
  final bool isMine;
  final VoidCallback? onLongPress;

  /// Null in a thread view (no nested threads).
  final VoidCallback? onOpenThread;
  final ValueChanged<String>? onOpenWorkItem;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final m = message;
    final accent = switch (m.kind) {
      MessageKind.task => colors.brand,
      MessageKind.bug => colors.statusCritical,
      MessageKind.chat => null,
    };

    final Widget content = m.deleted
        ? Text(
            MessagesStrings.deleted,
            style: AppText.bodyMd.copyWith(
              color: colors.textMuted,
              fontStyle: FontStyle.italic,
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (m.kind != MessageKind.chat) _KindChip(kind: m.kind),
              if (m.body.isNotEmpty) _Body(message: m),
              for (final a in m.attachments)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: AttachmentView(attachment: a),
                ),
              if (m.voice != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: VoiceNoteTile(
                    key: ValueKey('voice-${m.voice!.id}'),
                    voiceId: m.voice!.id,
                    initial: m.voice,
                  ),
                ),
              if (m.workItem != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: WorkItemBadgeView(
                    badge: m.workItem!,
                    onTap: onOpenWorkItem == null
                        ? null
                        : () => onOpenWorkItem!(m.workItem!.id),
                  ),
                ),
            ],
          );

    return Align(
      alignment: isMine
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.88,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Avatar(name: m.author.name),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    isMine
                        ? '${m.author.name} (${MessagesStrings.me})'
                        : m.author.name,
                    style: AppText.bodySm.copyWith(
                      color: isMine ? colors.secondary : colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    formatClock(m.createdAt),
                    style: AppText.badgeLabel.copyWith(color: colors.textMuted),
                  ),
                  if (m.isEdited) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      MessagesStrings.edited,
                      style: AppText.badgeLabel.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Material(
              color: isMine
                  ? colors.surfaceContainerHigh
                  : colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadii.xl),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onLongPress: onLongPress,
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: content,
                    ),
                    if (accent != null && !m.deleted)
                      PositionedDirectional(
                        top: 0,
                        bottom: 0,
                        start: 0,
                        child: Container(width: 4, color: accent),
                      ),
                  ],
                ),
              ),
            ),
            if (onOpenThread != null && m.replyCount > 0 && !m.deleted)
              TextButton.icon(
                onPressed: onOpenThread,
                icon: const Icon(Symbols.forum, size: 16),
                label: Text(
                  '${MessagesStrings.replies} (${localizeDigits(m.replyCount)})',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final initial = name.trim().isEmpty ? '?' : name.trim().characters.first;
    return CircleAvatar(
      radius: 12,
      backgroundColor: colors.surfaceContainerHighest,
      child: Text(
        initial,
        style: AppText.badgeLabel.copyWith(color: colors.textPrimary),
      ),
    );
  }
}

class _KindChip extends StatelessWidget {
  const _KindChip({required this.kind});
  final MessageKind kind;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isBug = kind == MessageKind.bug;
    final c = isBug ? colors.statusCritical : colors.brand;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(AppRadii.base),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isBug ? Symbols.pest_control : Symbols.task_alt,
              size: 12,
              color: c,
            ),
            const SizedBox(width: 4),
            Text(
              MessagesStrings.kindLabel(kind),
              style: AppText.badgeLabel.copyWith(color: c),
            ),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.message});
  final Message message;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final base = AppText.bodyMd.copyWith(color: colors.textPrimary);
    return Text.rich(
      TextSpan(
        children: [
          for (final p in splitMentions(message.body, message.mentions))
            TextSpan(
              text: p.text,
              style: p.mention
                  ? base.copyWith(
                      color: colors.brand,
                      fontWeight: FontWeight.w700,
                    )
                  : base,
            ),
        ],
      ),
      style: base,
    );
  }
}

/// Image attachments render inline through the signed-URL provider (the
/// access token is never put in a URL); other kinds are shown as a chip.
class AttachmentView extends ConsumerWidget {
  const AttachmentView({super.key, required this.attachment});

  final Attachment attachment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = attachment;
    if (a.kind == AttachmentKind.image) {
      final url = ref.watch(attachmentUrlProvider(a.id));
      return url.when(
        loading: () => const SizedBox(
          height: 120,
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
        error: (_, _) => _AttachmentChip(attachment: a, failed: true),
        data: (u) => ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240),
            child: Image.network(
              u,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  _AttachmentChip(attachment: a, failed: true),
            ),
          ),
        ),
      );
    }
    return _AttachmentChip(attachment: a);
  }
}

class _AttachmentChip extends StatelessWidget {
  const _AttachmentChip({required this.attachment, this.failed = false});

  final Attachment attachment;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final a = attachment;
    final icon = switch (a.kind) {
      AttachmentKind.image => Symbols.image,
      AttachmentKind.video => Symbols.videocam,
      AttachmentKind.audio => Symbols.audio_file,
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 18,
            color: failed ? colors.statusCritical : colors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              a.filename,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.ltr,
              style: AppText.labelCode.copyWith(color: colors.textSecondary),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            formatFileSize(a.sizeBytes),
            style: AppText.badgeLabel.copyWith(color: colors.textMuted),
          ),
        ],
      ),
    );
  }
}

/// Work-item pill under a task/bug message; tapping opens the item.
class WorkItemBadgeView extends StatelessWidget {
  const WorkItemBadgeView({super.key, required this.badge, this.onTap});

  final WorkItemBadge badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final stateColor = switch (badge.stateGroup) {
      MessageStateGroup.completed => colors.statusCompleted,
      MessageStateGroup.started => colors.statusInProgress,
      MessageStateGroup.cancelled => colors.textMuted,
      _ => colors.statusSync,
    };
    final seq = badge.sequenceId;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Symbols.task_alt, size: 16, color: colors.brand),
            const SizedBox(width: AppSpacing.xs),
            if (seq != null && seq.isNotEmpty)
              Text(
                '#$seq',
                textDirection: TextDirection.ltr,
                style: AppText.labelCode.copyWith(
                  color: colors.brand,
                  fontWeight: FontWeight.w700,
                ),
              ),
            const SizedBox(width: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: stateColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppRadii.full),
              ),
              child: Text(
                badge.stateName ?? MessagesStrings.stateLabel(badge.stateGroup),
                style: AppText.badgeLabel.copyWith(color: stateColor),
              ),
            ),
            if (badge.priority != null) ...[
              const SizedBox(width: AppSpacing.sm),
              Text(
                MessagesStrings.priorityLabel(badge.priority!),
                style: AppText.badgeLabel.copyWith(color: colors.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
