import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../data/mentions.dart';
import '../data/messages_providers.dart';
import '../data/models.dart';
import 'channels_page.dart' show MessageRoutes;
import 'messages_strings.dart';

enum MessageAction { reply, copy, edit, delete, convert }

/// Long-press menu of a message: copy for everyone, edit / delete for my own
/// messages, "convert to task" for members, "replies" in a channel list.
Future<void> showMessageActions(
  BuildContext context,
  WidgetRef ref, {
  required Message message,
  required bool isMine,
  required bool canPost,
  required MessageListKey listKey,
}) async {
  if (message.deleted) return;
  final canReply = listKey.parentId == null && canPost;
  final canConvert = canPost && message.workItem == null;
  final action = await showModalBottomSheet<MessageAction>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (canReply)
            _Tile(
              Symbols.forum,
              MessagesStrings.actionReply,
              MessageAction.reply,
            ),
          if (message.body.isNotEmpty)
            _Tile(
              Symbols.content_copy,
              MessagesStrings.actionCopy,
              MessageAction.copy,
            ),
          if (canConvert)
            _Tile(
              Symbols.add_task,
              MessagesStrings.actionConvert,
              MessageAction.convert,
            ),
          if (isMine && message.body.isNotEmpty)
            _Tile(Symbols.edit, MessagesStrings.actionEdit, MessageAction.edit),
          if (isMine)
            _Tile(
              Symbols.delete,
              MessagesStrings.actionDelete,
              MessageAction.delete,
            ),
        ],
      ),
    ),
  );
  if (action == null || !context.mounted) return;

  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);
  final notifier = ref.read(messageListProvider(listKey).notifier);

  switch (action) {
    case MessageAction.reply:
      router.push(MessageRoutes.thread(message.channelId, message.id));
    case MessageAction.copy:
      await Clipboard.setData(ClipboardData(text: message.body));
      messenger.showSnackBar(SnackBar(content: Text(MessagesStrings.copied)));
    case MessageAction.edit:
      final text = await showDialog<String>(
        context: context,
        builder: (_) => _EditDialog(initial: message.body),
      );
      if (text == null || text.trim().isEmpty || text == message.body) return;
      final body = text.trim();
      try {
        await notifier.edit(
          message.id,
          body,
          resolveMentions(
            body,
            pickedFromMessage(message.body, message.mentions),
          ),
        );
      } on Object catch (e) {
        messenger.showSnackBar(SnackBar(content: Text(messageActionError(e))));
      }
    case MessageAction.delete:
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(MessagesStrings.deleteConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(MessagesStrings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(MessagesStrings.actionDelete),
            ),
          ],
        ),
      );
      if (ok != true) return;
      try {
        await notifier.delete(message.id);
      } on Object catch (e) {
        messenger.showSnackBar(SnackBar(content: Text(messageActionError(e))));
      }
    case MessageAction.convert:
      final req = await showDialog<WorkItemFromMessage>(
        context: context,
        builder: (_) => _ConvertDialog(message: message),
      );
      if (req == null) return;
      try {
        final item = await notifier.convertToWorkItem(message.id, req);
        messenger.showSnackBar(
          SnackBar(
            content: Text(MessagesStrings.convertDone),
            action: SnackBarAction(
              label: MessagesStrings.openWorkItem,
              onPressed: () => router.push(MessageRoutes.workItem(item.id)),
            ),
          ),
        );
      } on Object catch (e) {
        messenger.showSnackBar(SnackBar(content: Text(messageActionError(e))));
      }
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.icon, this.label, this.action);

  final IconData icon;
  final String label;
  final MessageAction action;

  @override
  Widget build(BuildContext context) => ListTile(
    key: Key('action-${action.name}'),
    leading: Icon(icon),
    title: Text(label),
    onTap: () => Navigator.pop(context, action),
  );
}

class _EditDialog extends StatefulWidget {
  const _EditDialog({required this.initial});
  final String initial;

  @override
  State<_EditDialog> createState() => _EditDialogState();
}

class _EditDialogState extends State<_EditDialog> {
  late final _c = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(MessagesStrings.actionEdit),
    content: TextField(
      key: const Key('edit-field'),
      controller: _c,
      autofocus: true,
      minLines: 1,
      maxLines: 6,
      maxLength: 10000,
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(MessagesStrings.cancel),
      ),
      FilledButton(
        key: const Key('edit-save'),
        onPressed: () => Navigator.pop(context, _c.text),
        child: Text(MessagesStrings.save),
      ),
    ],
  );
}

class _ConvertDialog extends StatefulWidget {
  const _ConvertDialog({required this.message});
  final Message message;

  @override
  State<_ConvertDialog> createState() => _ConvertDialogState();
}

class _ConvertDialogState extends State<_ConvertDialog> {
  late WorkItemKind _kind = widget.message.kind == MessageKind.bug
      ? WorkItemKind.bug
      : WorkItemKind.task;
  late final _title = TextEditingController(
    text: _firstLine(widget.message.body),
  );

  static String _firstLine(String body) {
    final line = body.trim().split('\n').first.trim();
    return line.characters.take(200).toString();
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(MessagesStrings.convertTitle),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<WorkItemKind>(
          segments: [
            ButtonSegment(
              value: WorkItemKind.task,
              label: Text(MessagesStrings.convertTask),
              icon: const Icon(Symbols.add_task),
            ),
            ButtonSegment(
              value: WorkItemKind.bug,
              label: Text(MessagesStrings.convertBug),
              icon: const Icon(Symbols.pest_control),
            ),
          ],
          selected: {_kind},
          onSelectionChanged: (s) => setState(() => _kind = s.first),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('convert-title'),
          controller: _title,
          maxLength: 200,
          decoration: InputDecoration(
            labelText: MessagesStrings.convertTitleField,
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(MessagesStrings.cancel),
      ),
      FilledButton(
        key: const Key('convert-create'),
        onPressed: () {
          final t = _title.text.trim();
          Navigator.pop(
            context,
            WorkItemFromMessage(kind: _kind, title: t.isEmpty ? null : t),
          );
        },
        child: Text(MessagesStrings.convertCreate),
      ),
    ],
  );
}
