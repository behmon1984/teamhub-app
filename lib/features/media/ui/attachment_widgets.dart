import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../ui/format.dart';
import '../../../ui/theme.dart';
import '../data/composer_attachments.dart';
import '../data/media_models.dart';
import '../data/media_providers.dart';
import '../data/media_repository.dart';
import '../data/media_services.dart';
import 'media_strings.dart';
import 'voice_note_tile.dart';
import 'voice_record_button.dart' show VoiceRecordButton;

/// Paper-clip button (the mockup's `attach_file` trigger in
/// `02-messages.html`) that opens a sheet: image / video / audio / file.
/// Picked files are handed to [onPicked]; nothing is uploaded here.
class AttachmentPicker extends ConsumerWidget {
  const AttachmentPicker({
    super.key,
    required this.onPicked,
    this.remainingSlots = MediaLimits.maxFiles,
  });

  final ValueChanged<List<UploadFile>> onPicked;

  /// How many more files the form accepts; 0 disables the button.
  final int remainingSlots;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final kind = await showModalBottomSheet<PickKind>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (kind, icon, label) in [
              (PickKind.image, Symbols.image, MediaStrings.attachImage),
              (PickKind.video, Symbols.videocam, MediaStrings.attachVideo),
              (PickKind.audio, Symbols.audio_file, MediaStrings.attachAudio),
              (PickKind.file, Symbols.attach_file, MediaStrings.attachFile),
            ])
              ListTile(
                key: Key('pick-${kind.name}'),
                leading: Icon(icon),
                title: Text(label),
                onTap: () => Navigator.pop(ctx, kind),
              ),
          ],
        ),
      ),
    );
    if (kind == null) return;
    final files = await ref
        .read(filePickerServiceProvider)
        .pick(kind, max: remainingSlots);
    if (files.isNotEmpty) onPicked(files);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final enabled = remainingSlots > 0;
    return IconButton(
      key: const Key('attachment-picker'),
      tooltip: enabled ? MediaStrings.attach : MediaStrings.attachLimit,
      onPressed: enabled ? () => _open(context, ref) : null,
      icon: Icon(Symbols.attach_file, size: 20, color: colors.textSecondary),
    );
  }
}

IconData _iconFor(PendingAttachment a) {
  final k = a.attachment?.kind;
  if (k == AttachmentKind.image) return Symbols.image;
  if (k == AttachmentKind.video) return Symbols.videocam;
  if (k == AttachmentKind.audio) return Symbols.audio_file;
  final t = a.source.contentType ?? '';
  if (t.startsWith('image/')) return Symbols.image;
  if (t.startsWith('video/')) return Symbols.videocam;
  if (t.startsWith('audio/')) return Symbols.audio_file;
  return Symbols.draft;
}

/// One pending/uploaded file: thumbnail, name, size, progress, remove, retry.
class AttachmentChip extends ConsumerWidget {
  const AttachmentChip({
    super.key,
    required this.attachment,
    required this.onRemove,
    this.onRetry,
  });

  final PendingAttachment attachment;
  final VoidCallback onRemove;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final a = attachment;
    final failed = a.state == PendingState.error;
    final uploading = a.state == PendingState.uploading;
    final status = switch (a.state) {
      PendingState.uploading =>
        '${MediaStrings.uploading} ${formatPercent((a.progress * 100).round())}',
      PendingState.done => MediaStrings.uploaded,
      PendingState.error => mediaErrorMessage(a.error ?? ''),
    };
    final isImage =
        a.state == PendingState.done &&
        a.attachment?.kind == AttachmentKind.image;

    Widget thumb = Icon(_iconFor(a), color: colors.textSecondary);
    if (isImage) {
      final url = ref.watch(attachmentUrlProvider(a.attachment!.id));
      thumb = url.maybeWhen(
        data: (u) => Image.network(
          u,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) =>
              Icon(Symbols.image, color: colors.textSecondary),
        ),
        orElse: () => thumb,
      );
    }

    return Container(
      key: Key('attachment-${a.localId}'),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadii.xl),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.lg),
                child: Container(
                  width: 48,
                  height: 48,
                  color: colors.surfaceContainerHigh,
                  alignment: Alignment.center,
                  child: thumb,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.filename,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.ltr,
                      style: AppText.headlineSm.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      '${formatFileSize(a.size)} • $status',
                      key: Key('attachment-status-${a.localId}'),
                      style: AppText.labelCode.copyWith(
                        color: failed
                            ? colors.statusCritical
                            : colors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              if (failed &&
                  onRetry != null &&
                  a.error is! FileTooLargeException &&
                  a.error is! UnsupportedFileTypeException)
                IconButton(
                  key: Key('attachment-retry-${a.localId}'),
                  tooltip: MediaStrings.retry,
                  onPressed: onRetry,
                  icon: Icon(Symbols.refresh, color: colors.brand),
                ),
              IconButton(
                key: Key('attachment-remove-${a.localId}'),
                tooltip: uploading ? MediaStrings.cancel : MediaStrings.remove,
                onPressed: onRemove,
                icon: Icon(
                  Symbols.close,
                  size: 20,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
          if (uploading)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: LinearProgressIndicator(
                value: a.progress == 0 ? null : a.progress,
              ),
            ),
        ],
      ),
    );
  }
}

/// The chips of a [ComposerAttachments] (rebuilds on change).
class AttachmentList extends StatelessWidget {
  const AttachmentList({super.key, required this.controller});
  final ComposerAttachments controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Column(
        children: [
          for (final a in controller.items)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: AttachmentChip(
                attachment: a,
                onRemove: () => controller.removeAttachment(a.localId),
                onRetry: () => controller.retry(a.localId),
              ),
            ),
        ],
      ),
    );
  }
}

/// Drop-in toolbar + list for any form: attach button, voice recorder,
/// attachment chips and voice-note tiles, all wired to one
/// [ComposerAttachments].
///
/// ```dart
/// ComposerAttachmentsBar(
///   controller: c,
///   onInsertTranscript: (t) => textController.text += t,
/// )
/// ```
class ComposerAttachmentsBar extends ConsumerWidget {
  const ComposerAttachmentsBar({
    super.key,
    required this.controller,
    this.onInsertTranscript,
    this.showAttach = true,
    this.showVoice = true,
  });

  final ComposerAttachments controller;
  final ValueChanged<String>? onInsertTranscript;
  final bool showAttach;
  final bool showVoice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    controller.repository ??= ref.read(mediaRepositoryProvider);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (showAttach)
                AttachmentPicker(
                  remainingSlots: controller.remainingSlots,
                  onPicked: controller.addFiles,
                ),
              if (showVoice)
                Expanded(
                  child: VoiceRecordButton(
                    voiceContext: controller.voiceContext,
                    onUploaded: controller.addVoice,
                  ),
                ),
            ],
          ),
          for (final a in controller.items)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: AttachmentChip(
                attachment: a,
                onRemove: () => controller.removeAttachment(a.localId),
                onRetry: () => controller.retry(a.localId),
              ),
            ),
          for (final v in controller.voices)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: VoiceNoteTile(
                key: ValueKey('voice-${v.id}'),
                voiceId: v.id,
                initial: v,
                onInsertTranscript: onInsertTranscript,
                onRemove: () => controller.removeVoice(v.id),
              ),
            ),
        ],
      ),
    );
  }
}
