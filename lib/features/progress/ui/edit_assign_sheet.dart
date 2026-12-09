import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ui/theme.dart';
import '../../media/data/composer_attachments.dart';
import '../../media/data/media_models.dart';
import '../../media/ui/attachment_widgets.dart';
import '../../spaces/data/spaces_providers.dart';
import '../../spaces/ui/state_views.dart';
import '../data/progress_models.dart';
import '../data/progress_providers.dart';
import 'progress_strings.dart';

/// Opens the edit/assign sheet (mockups 07/08). The save is optimistic; a
/// failure rolls the work item back and shows a snackbar.
Future<void> showEditAssignSheet(BuildContext context, WorkItem item) {
  final messenger = ScaffoldMessenger.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => EditAssignSheet(item: item, messenger: messenger),
  );
}

class EditAssignSheet extends ConsumerStatefulWidget {
  const EditAssignSheet({super.key, required this.item, this.messenger});

  final WorkItem item;
  final ScaffoldMessengerState? messenger;

  @override
  ConsumerState<EditAssignSheet> createState() => _EditAssignSheetState();
}

class _EditAssignSheetState extends ConsumerState<EditAssignSheet> {
  late StateGroup _state = widget.item.stateGroup;
  late Priority _priority = widget.item.priority;
  late String? _assigneeId = widget.item.assignee?.id;
  final _note = TextEditingController();
  final _media = ComposerAttachments(voiceContext: VoiceContext.handover);

  @override
  void initState() {
    super.initState();
    _media.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _note.dispose();
    _media.dispose();
    super.dispose();
  }

  bool get _assigneeChanged => _assigneeId != widget.item.assignee?.id;
  bool get _stateChanged => _state != widget.item.stateGroup;
  bool get _priorityChanged => _priority != widget.item.priority;
  bool get _changed => _assigneeChanged || _stateChanged || _priorityChanged;

  void _insertTranscript(String t) {
    final cur = _note.text;
    final next = cur.isEmpty ? t.trim() : '$cur ${t.trim()}';
    _note.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
  }

  void _save(List<dynamic> members) {
    final item = widget.item;
    final messenger = widget.messenger;
    final notifier = ref.read(workItemProvider(item.id).notifier);
    ApiUser? newAssignee;
    if (_assigneeChanged && _assigneeId != null) {
      for (final m in members) {
        if (m.userId == _assigneeId) {
          newAssignee = ApiUser(id: m.userId as String, name: m.name as String);
        }
      }
    }
    final unassign = _assigneeChanged && _assigneeId == null;
    final voiceId = _media.voiceIds.isEmpty ? null : _media.voiceIds.first;
    final patch = WorkItemPatch(
      stateGroup: _stateChanged ? _state : null,
      priority: _priorityChanged ? _priority : null,
      assigneeId: _assigneeChanged ? _assigneeId : null,
      unassign: unassign,
      handoverNote: _assigneeChanged ? _note.text : null,
      handoverVoiceId: _assigneeChanged ? voiceId : null,
    );
    Navigator.of(context).pop();
    notifier.applyPatch(patch, assignee: newAssignee).catchError((Object e) {
      messenger?.showSnackBar(
        SnackBar(
          content: Text('${ProgressStrings.saveFailed}: ${apiErrorMessage(e)}'),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final members = ref.watch(projectMembersProvider(widget.item.projectId));
    final list = members.value ?? const [];
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.base),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              ProgressStrings.editSheetTitle,
              style: AppText.headlineSm.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.base),
            Text(ProgressStrings.state, style: AppText.bodySm),
            Wrap(
              spacing: 6,
              children: [
                for (final g in StateGroup.values)
                  ChoiceChip(
                    label: Text(ProgressStrings.stateGroup(g)),
                    selected: _state == g,
                    onSelected: (_) => setState(() => _state = g),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(ProgressStrings.priority, style: AppText.bodySm),
            Wrap(
              spacing: 6,
              children: [
                for (final p in Priority.values)
                  ChoiceChip(
                    label: Text(ProgressStrings.priorityLabel(p)),
                    selected: _priority == p,
                    onSelected: (_) => setState(() => _priority = p),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(ProgressStrings.assignee, style: AppText.bodySm),
            if (members.isLoading)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (members.hasError)
              ErrorView(
                error: members.error!,
                onRetry: () => ref.invalidate(
                  projectMembersProvider(widget.item.projectId),
                ),
              )
            else
              RadioGroup<String?>(
                groupValue: _assigneeId,
                onChanged: (v) => setState(() => _assigneeId = v),
                child: Column(
                  children: [
                    RadioListTile<String?>(
                      dense: true,
                      value: null,
                      title: Text(ProgressStrings.unassigned),
                    ),
                    for (final m in list)
                      RadioListTile<String?>(
                        dense: true,
                        value: m.userId,
                        title: Text(m.name),
                      ),
                  ],
                ),
              ),
            if (_assigneeChanged) ...[
              const SizedBox(height: AppSpacing.md),
              Text(ProgressStrings.handoverTitle, style: AppText.bodySm),
              const SizedBox(height: AppSpacing.xs),
              TextField(
                controller: _note,
                minLines: 2,
                maxLines: 5,
                maxLength: 5000,
                decoration: InputDecoration(
                  hintText: ProgressStrings.handoverHint,
                  counterText: '',
                ),
              ),
              ComposerAttachmentsBar(
                controller: _media,
                showAttach: false,
                onInsertTranscript: _insertTranscript,
              ),
            ],
            const SizedBox(height: AppSpacing.base),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(ProgressStrings.cancel),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: FilledButton(
                    onPressed: _changed && !_media.isUploading
                        ? () => _save(list)
                        : null,
                    child: Text(ProgressStrings.save),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
