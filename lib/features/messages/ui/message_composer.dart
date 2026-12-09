import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../ui/theme.dart';
import '../../media/data/composer_attachments.dart';
import '../../media/data/media_models.dart';
import '../../media/ui/attachment_widgets.dart';
import '../../spaces/data/models.dart';
import '../../spaces/data/spaces_providers.dart';
import '../../spaces/ui/state_views.dart';
import '../data/mentions.dart';
import '../data/messages_providers.dart';
import '../data/models.dart';
import 'messages_strings.dart';

/// Text composer with @mention autocomplete over the space's members, the
/// chat / task / bug switch, attachments and voice (F6 widgets).
class MessageComposer extends ConsumerStatefulWidget {
  const MessageComposer({
    super.key,
    required this.listKey,
    required this.spaceId,
  });

  final MessageListKey listKey;
  final String spaceId;

  @override
  ConsumerState<MessageComposer> createState() => _MessageComposerState();
}

class _MessageComposerState extends ConsumerState<MessageComposer> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  final _attachments = ComposerAttachments(voiceContext: VoiceContext.message);
  final _picked = <PickedMention>[];
  MessageKind _kind = MessageKind.chat;
  MentionQuery? _query;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _text.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    _attachments.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final sel = _text.selection;
    final q = sel.isValid && sel.isCollapsed
        ? activeMentionQuery(_text.text, sel.baseOffset)
        : null;
    if (q?.start != _query?.start || q?.query != _query?.query) {
      setState(() => _query = q);
    }
  }

  List<Member> _suggestions(List<Member> members) {
    final q = _query;
    if (q == null) return const [];
    final needle = q.query.toLowerCase();
    return [
      for (final m in members)
        if (m.name.toLowerCase().contains(needle)) m,
    ].take(5).toList();
  }

  void _pick(Member m) {
    final q = _query;
    if (q == null) return;
    final caret = _text.selection.baseOffset;
    final token = '@${m.name}';
    final replaced = _text.text.replaceRange(q.start, caret, '$token ');
    _picked.add(PickedMention(userId: m.userId, token: token));
    final newCaret = q.start + token.length + 1;
    _text.value = TextEditingValue(
      text: replaced,
      selection: TextSelection.collapsed(offset: newCaret),
    );
    setState(() => _query = null);
    _focus.requestFocus();
  }

  String get _hint {
    if (widget.listKey.parentId != null) return MessagesStrings.hintReply;
    return switch (_kind) {
      MessageKind.chat => MessagesStrings.hint,
      MessageKind.task => MessagesStrings.hintTask,
      MessageKind.bug => MessagesStrings.hintBug,
    };
  }

  Future<void> _submit() async {
    if (_sending) return;
    final messenger = ScaffoldMessenger.of(context);
    final body = _text.text.trim();
    final voices = _attachments.voiceIds;
    final files = _attachments.attachmentIds;
    if (body.isEmpty && voices.isEmpty && files.isEmpty) return;
    if (_attachments.isUploading) {
      messenger.showSnackBar(
        SnackBar(content: Text(MessagesStrings.uploadInProgress)),
      );
      return;
    }
    final mentions = resolveMentions(body, _picked);
    final notifier = ref.read(messageListProvider(widget.listKey).notifier);
    setState(() => _sending = true);
    try {
      await notifier.send(
        MessageCreate(
          kind: _kind,
          body: body.isEmpty ? null : body,
          attachmentIds: files.isEmpty ? null : files,
          voiceId: voices.isEmpty ? null : voices.first,
          mentions: mentions.isEmpty ? null : mentions,
        ),
      );
      // The contract allows one voice note per message: extra ones follow as
      // their own messages.
      for (final v in voices.skip(1)) {
        await notifier.send(MessageCreate(kind: _kind, voiceId: v));
      }
      if (!mounted) return;
      _text.clear();
      _picked.clear();
      _attachments.clear();
      setState(() => _kind = MessageKind.chat);
    } on Object catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('${MessagesStrings.sendFailed}: ${apiErrorMessage(e)}'),
        ),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final members =
        ref.watch(membersProvider(widget.spaceId)).value ?? const [];
    final suggestions = _suggestions(members);
    final isThread = widget.listKey.parentId != null;

    return Material(
      color: colors.surface1,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.base,
            AppSpacing.xs,
            AppSpacing.base,
            AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (suggestions.isNotEmpty)
                _MentionList(members: suggestions, onPick: _pick),
              if (!isThread)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: _KindSwitch(
                    kind: _kind,
                    onChanged: (k) => setState(() => _kind = k),
                  ),
                ),
              ComposerAttachmentsBar(
                controller: _attachments,
                onInsertTranscript: (t) {
                  final cur = _text.text;
                  _text.text = cur.isEmpty ? t : '$cur $t';
                  _text.selection = TextSelection.collapsed(
                    offset: _text.text.length,
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('composer-field'),
                      controller: _text,
                      focusNode: _focus,
                      minLines: 1,
                      maxLines: 5,
                      maxLength: 10000,
                      buildCounter:
                          (
                            _, {
                            required currentLength,
                            required isFocused,
                            maxLength,
                          }) => null,
                      textInputAction: TextInputAction.newline,
                      keyboardType: TextInputType.multiline,
                      decoration: InputDecoration(hintText: _hint),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  ListenableBuilder(
                    listenable: _attachments,
                    builder: (context, _) => IconButton.filled(
                      key: const Key('composer-send'),
                      tooltip: MessagesStrings.send,
                      onPressed: _sending || _attachments.isUploading
                          ? null
                          : _submit,
                      style: IconButton.styleFrom(
                        backgroundColor: _kind == MessageKind.bug
                            ? colors.statusCritical
                            : colors.brand,
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onPrimaryContainer,
                      ),
                      icon: _sending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Symbols.send),
                    ),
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

class _MentionList extends StatelessWidget {
  const _MentionList({required this.members, required this.onPick});

  final List<Member> members;
  final ValueChanged<Member> onPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final m in members)
            ListTile(
              key: Key('mention-${m.userId}'),
              dense: true,
              leading: Icon(
                Symbols.alternate_email,
                size: 18,
                color: colors.brand,
              ),
              title: Text(m.name),
              onTap: () => onPick(m),
            ),
        ],
      ),
    );
  }
}

class _KindSwitch extends StatelessWidget {
  const _KindSwitch({required this.kind, required this.onChanged});

  final MessageKind kind;
  final ValueChanged<MessageKind> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Wrap(
      spacing: AppSpacing.sm,
      children: [
        for (final (k, icon) in const [
          (MessageKind.chat, Symbols.chat_bubble),
          (MessageKind.task, Symbols.add_task),
          (MessageKind.bug, Symbols.pest_control),
        ])
          ChoiceChip(
            key: Key('kind-${k.name}'),
            selected: kind == k,
            showCheckmark: false,
            avatar: Icon(
              icon,
              size: 14,
              color: k == MessageKind.bug
                  ? colors.statusCritical
                  : colors.brand,
            ),
            label: Text(MessagesStrings.kindLabel(k)),
            onSelected: (_) => onChanged(k),
          ),
      ],
    );
  }
}
