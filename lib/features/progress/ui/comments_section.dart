import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ui/format.dart';
import '../../../ui/theme.dart';
import '../../media/data/composer_attachments.dart';
import '../../media/data/media_models.dart';
import '../../media/ui/attachment_widgets.dart';
import '../../media/ui/voice_note_tile.dart';
import '../../spaces/ui/state_views.dart';
import '../data/progress_models.dart';
import '../data/progress_providers.dart';
import 'progress_strings.dart';
import 'progress_widgets.dart';

/// Comments list (cursor pagination, "load more") and the composer.
class CommentsSection extends ConsumerWidget {
  const CommentsSection({
    super.key,
    required this.workItemId,
    this.canComment = true,
  });

  final String workItemId;
  final bool canComment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final comments = ref.watch(commentsProvider(workItemId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        comments.when(
          skipLoadingOnRefresh: true,
          loading: () => const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: LoadingView(),
          ),
          error: (e, _) => SizedBox(
            height: 180,
            child: ErrorView(
              error: e,
              onRetry: () => ref.invalidate(commentsProvider(workItemId)),
            ),
          ),
          data: (page) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (page.items.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.base),
                  child: Text(
                    ProgressStrings.noComments,
                    textAlign: TextAlign.center,
                    style: AppText.bodyMd.copyWith(color: colors.textMuted),
                  ),
                ),
              for (final c in page.items) _CommentTile(comment: c),
              if (page.loadMoreError != null)
                Text(
                  ProgressStrings.loadMoreFailed,
                  textAlign: TextAlign.center,
                  style: AppText.bodySm.copyWith(color: colors.statusCritical),
                ),
              if (page.hasMore)
                TextButton(
                  onPressed: page.loadingMore
                      ? null
                      : () => ref
                            .read(commentsProvider(workItemId).notifier)
                            .loadMore(),
                  child: page.loadingMore
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(ProgressStrings.loadMore),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (canComment)
          CommentComposer(workItemId: workItemId)
        else
          Text(
            ProgressStrings.viewerReadOnly,
            textAlign: TextAlign.center,
            style: AppText.bodySm.copyWith(color: colors.textMuted),
          ),
      ],
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({required this.comment});

  final Comment comment;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    comment.author.name,
                    style: AppText.bodyMd.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  formatRelativeTime(comment.createdAt) +
                      (comment.editedAt != null
                          ? ' · ${ProgressStrings.edited}'
                          : ''),
                  style: AppText.bodySm.copyWith(color: colors.textMuted),
                ),
              ],
            ),
            if (comment.body.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                comment.body,
                style: AppText.bodyMd.copyWith(color: colors.textSecondary),
              ),
            ],
            if (comment.voice != null) ...[
              const SizedBox(height: AppSpacing.sm),
              VoiceNoteTile(voiceId: comment.voice!.id, initial: comment.voice),
            ],
            if (comment.attachments.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              AttachmentsView(attachments: comment.attachments),
            ],
          ],
        ),
      ),
    );
  }
}

/// Text + voice + attachments composer. "Insert into text" of a voice note appends
/// its transcript to the text field.
class CommentComposer extends ConsumerStatefulWidget {
  const CommentComposer({super.key, required this.workItemId});

  final String workItemId;

  @override
  ConsumerState<CommentComposer> createState() => _CommentComposerState();
}

class _CommentComposerState extends ConsumerState<CommentComposer> {
  final _text = TextEditingController();
  final _media = ComposerAttachments(voiceContext: VoiceContext.comment);
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
    _media.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    _media.dispose();
    super.dispose();
  }

  void _insertTranscript(String t) {
    final cur = _text.text;
    final next = cur.isEmpty ? t : '$cur ${t.trim()}';
    _text.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
  }

  bool get _hasContent =>
      _text.text.trim().isNotEmpty ||
      _media.attachmentIds.isNotEmpty ||
      _media.voiceIds.isNotEmpty;

  bool get _tooManyVoices => _media.voiceIds.length > 1;

  bool get _canSend =>
      !_sending && !_media.isUploading && _hasContent && !_tooManyVoices;

  Future<void> _send() async {
    final messenger = ScaffoldMessenger.of(context);
    final body = _text.text.trim();
    final create = CommentCreate(
      body: body.isEmpty ? null : body,
      voiceId: _media.voiceIds.isEmpty ? null : _media.voiceIds.first,
      attachmentIds: _media.attachmentIds,
    );
    setState(() => _sending = true);
    try {
      await ref.read(commentsProvider(widget.workItemId).notifier).post(create);
      if (!mounted) return;
      _text.clear();
      _media.clear();
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '${ProgressStrings.commentFailed}: ${apiErrorMessage(e)}',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _text,
          minLines: 2,
          maxLines: 6,
          maxLength: 10000,
          decoration: InputDecoration(
            hintText: ProgressStrings.commentHint,
            counterText: '',
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        ComposerAttachmentsBar(
          controller: _media,
          onInsertTranscript: _insertTranscript,
        ),
        if (_tooManyVoices)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              ProgressStrings.oneVoiceOnly,
              style: AppText.bodySm.copyWith(color: colors.statusCritical),
            ),
          ),
        if (_media.isUploading)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              ProgressStrings.uploading,
              style: AppText.bodySm.copyWith(color: colors.textMuted),
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton.icon(
            onPressed: _canSend ? _send : null,
            icon: _sending
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send, size: 18),
            label: Text(ProgressStrings.send),
          ),
        ),
      ],
    );
  }
}
