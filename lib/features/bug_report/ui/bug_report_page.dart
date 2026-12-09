import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../ui/format.dart';
import '../../../ui/theme.dart';
import '../../media/data/composer_attachments.dart';
import '../../media/data/media_models.dart';
import '../../media/ui/attachment_widgets.dart';
import '../../spaces/data/models.dart';
import '../../spaces/data/spaces_providers.dart';
import '../../spaces/ui/state_views.dart';
import '../data/bug_report_models.dart';
import '../data/bug_report_providers.dart';
import 'bug_strings.dart';

/// The "Report bug" tab: a bug/task quick-entry form (mockup 03).
///
/// Text fields are kept as an in-memory draft ([bugDraftProvider]) so they
/// survive tab switches; attachments and voice notes live in a
/// [ComposerAttachments] of this widget.
class BugReportPage extends ConsumerStatefulWidget {
  const BugReportPage({super.key});

  @override
  ConsumerState<BugReportPage> createState() => _BugReportPageState();
}

class _BugReportPageState extends ConsumerState<BugReportPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _repro;
  late final ComposerAttachments _composer;

  BugKind _kind = BugKind.bug;
  Priority _priority = Priority.medium;
  String? _projectId;
  String? _assigneeId;
  bool _createInPlane = true;
  bool _emailAssignee = false;

  /// Client-side problem shown above the submit button.
  /// Resolved at build time, so it follows a language change.
  String Function()? _formError;

  @override
  void initState() {
    super.initState();
    // Reading the draft is fine here; writes happen only in onChanged.
    final draft = ref.read(bugDraftProvider);
    _title = TextEditingController(text: draft.title);
    _description = TextEditingController(text: draft.description);
    _repro = TextEditingController(text: draft.reproSteps);
    _composer = ComposerAttachments(voiceContext: VoiceContext.bug);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _repro.dispose();
    _composer.dispose();
    super.dispose();
  }

  void _saveDraft() {
    ref
        .read(bugDraftProvider.notifier)
        .update(
          BugDraft(
            title: _title.text,
            description: _description.text,
            reproSteps: _repro.text,
          ),
        );
  }

  void _insertTranscript(String text) {
    final cur = _description.text;
    _description.text = cur.trim().isEmpty ? text : '$cur\n$text';
    _saveDraft();
  }

  void _resetForm() {
    _title.clear();
    _description.clear();
    _repro.clear();
    _composer.clear();
    ref.read(bugDraftProvider.notifier).clear();
    setState(() {
      _kind = BugKind.bug;
      _priority = Priority.medium;
      _assigneeId = null;
      _createInPlane = true;
      _emailAssignee = false;
      _formError = null;
    });
  }

  Future<void> _submit(String projectId) async {
    setState(() => _formError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_composer.isUploading) {
      setState(() => _formError = () => BugStrings.waitUploads);
      return;
    }
    if (_composer.hasErrors) {
      setState(() => _formError = () => BugStrings.attachmentFailed);
      return;
    }
    final body = BugReportCreate(
      kind: _kind,
      title: _title.text.trim(),
      description: _nullIfBlank(_description.text),
      reproSteps: _kind == BugKind.bug ? _nullIfBlank(_repro.text) : null,
      priority: _priority,
      assigneeId: _assigneeId,
      attachmentIds: _composer.attachmentIds,
      voiceId: _composer.voiceIds.isEmpty ? null : _composer.voiceIds.first,
      createInPlane: _createInPlane,
      // Only meaningful with an assignee (the switch is disabled without one).
      emailAssignee: _assigneeId != null && _emailAssignee,
    );
    await ref.read(bugSubmitProvider.notifier).submit(projectId, body);
  }

  static String? _nullIfBlank(String s) => s.trim().isEmpty ? null : s.trim();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final space = ref.watch(currentSpaceProvider).value;

    // Reset the form once a submit succeeds (the banner stays until dismissed).
    ref.listen(bugSubmitProvider, (prev, next) {
      if (next.status == BugSubmitStatus.success) _resetForm();
    });

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: space == null
            ? const LoadingView()
            : _ProjectsGate(
                spaceId: space.id,
                builder: (projects) => _buildForm(projects),
              ),
      ),
    );
  }

  Widget _buildForm(List<Project> projects) {
    final colors = context.appColors;
    final projectId = projects.any((p) => p.id == _projectId)
        ? _projectId!
        : projects.first.id;
    final submit = ref.watch(bugSubmitProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.base,
        AppSpacing.base,
        AppSpacing.base,
        AppSpacing.xxl,
      ),
      child: Form(
        key: _formKey,
        child: ListenableBuilder(
          listenable: _composer,
          builder: (context, _) {
            final sending = submit.isSending;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  BugStrings.header,
                  style: AppText.headlineLgMobile.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SegmentedButton<BugKind>(
                  segments: [
                    for (final k in BugKind.values)
                      ButtonSegment(
                        value: k,
                        label: Text(BugStrings.kindLabel(k)),
                        icon: Icon(
                          k == BugKind.bug
                              ? Symbols.pest_control
                              : Symbols.assignment_add,
                        ),
                      ),
                  ],
                  selected: {_kind},
                  onSelectionChanged: sending
                      ? null
                      : (s) => setState(() => _kind = s.first),
                ),
                const SizedBox(height: AppSpacing.lg),
                _Label(BugStrings.project, Symbols.folder_special),
                DropdownButtonFormField<String>(
                  key: ValueKey('project-$projectId'),
                  initialValue: projectId,
                  decoration: _decoration(context),
                  items: [
                    for (final p in projects)
                      DropdownMenuItem(value: p.id, child: Text(p.name)),
                  ],
                  onChanged: sending
                      ? null
                      : (v) => setState(() {
                          _projectId = v;
                          // Members differ per project: the assignee resets.
                          _assigneeId = null;
                          _emailAssignee = false;
                        }),
                ),
                const SizedBox(height: AppSpacing.lg),
                _Label(BugStrings.title, Symbols.title, required: true),
                TextFormField(
                  controller: _title,
                  enabled: !sending,
                  maxLength: BugReportCreate.titleMaxLength,
                  buildCounter:
                      (
                        context, {
                        required int currentLength,
                        required bool isFocused,
                        required int? maxLength,
                      }) => Text(
                        '${localizeDigits(currentLength)}/'
                        '${localizeDigits(maxLength ?? 0)}',
                        style: AppText.badgeLabel.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                  decoration: _decoration(context, hint: BugStrings.titleHint),
                  validator: (v) {
                    final t = (v ?? '').trim();
                    if (t.isEmpty) return BugStrings.titleRequired;
                    if (t.length > BugReportCreate.titleMaxLength) {
                      return BugStrings.titleTooLong;
                    }
                    return null;
                  },
                  onChanged: (_) => _saveDraft(),
                ),
                const SizedBox(height: AppSpacing.lg),
                _Label(BugStrings.assignee, Symbols.person_check),
                _AssigneeField(
                  projectId: projectId,
                  value: _assigneeId,
                  enabled: !sending,
                  decoration: _decoration(context),
                  onChanged: (v) => setState(() => _assigneeId = v),
                ),
                const SizedBox(height: AppSpacing.lg),
                _Label(BugStrings.priority, Symbols.priority_high),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final p in Priority.values)
                      ChoiceChip(
                        label: Text(BugStrings.priorityLabel(p)),
                        selected: _priority == p,
                        onSelected: sending
                            ? null
                            : (_) => setState(() => _priority = p),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                _Label(BugStrings.description, Symbols.format_list_numbered),
                TextFormField(
                  controller: _description,
                  enabled: !sending,
                  minLines: 3,
                  maxLines: 8,
                  decoration: _decoration(
                    context,
                    hint: BugStrings.descriptionHint,
                  ),
                  onChanged: (_) => _saveDraft(),
                ),
                if (_kind == BugKind.bug) ...[
                  const SizedBox(height: AppSpacing.lg),
                  _Label(BugStrings.reproSteps, Symbols.checklist),
                  TextFormField(
                    controller: _repro,
                    enabled: !sending,
                    minLines: 2,
                    maxLines: 6,
                    decoration: _decoration(
                      context,
                      hint: BugStrings.reproStepsHint,
                    ),
                    onChanged: (_) => _saveDraft(),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                _Label(BugStrings.attachments, Symbols.add_photo_alternate),
                ComposerAttachmentsBar(
                  controller: _composer,
                  onInsertTranscript: _insertTranscript,
                  // The contract takes one voice note per report.
                  showVoice: _composer.voices.isEmpty,
                ),
                const SizedBox(height: AppSpacing.lg),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Symbols.sync_alt),
                  title: Text(BugStrings.createInPlane),
                  subtitle: Text(BugStrings.createInPlaneHint),
                  value: _createInPlane,
                  onChanged: sending
                      ? null
                      : (v) => setState(() => _createInPlane = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Symbols.mail),
                  title: Text(BugStrings.emailAssignee),
                  subtitle: Text(BugStrings.emailAssigneeHint),
                  value: _assigneeId != null && _emailAssignee,
                  onChanged: sending || _assigneeId == null
                      ? null
                      : (v) => setState(() => _emailAssignee = v),
                ),
                if (submit.created != null)
                  _CreatedBanner(
                    created: submit.created!,
                    onView: () {
                      context.push('/work-items/${submit.created!.id}');
                      ref.read(bugSubmitProvider.notifier).acknowledge();
                    },
                    onDismiss: () =>
                        ref.read(bugSubmitProvider.notifier).acknowledge(),
                  ),
                if (_formError != null || submit.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: Text(
                      _formError?.call() ??
                          BugStrings.errorMessage(submit.error!),
                      style: AppText.bodyMd.copyWith(
                        color: colors.statusCritical,
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.base),
                FilledButton.icon(
                  onPressed: sending || _composer.isUploading
                      ? null
                      : () => _submit(projectId),
                  icon: sending
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Symbols.rocket_launch),
                  label: Text(
                    sending
                        ? BugStrings.sending
                        : _kind == BugKind.bug
                        ? BugStrings.submitBug
                        : BugStrings.submitTask,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  InputDecoration _decoration(BuildContext context, {String? hint}) {
    final colors = context.appColors;
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: colors.surfaceContainer,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.xl),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
    );
  }
}

/// Loads the projects of [spaceId] with the shared loading / error / empty
/// views. Retry re-runs the list provider (it does not auto-retry).
class _ProjectsGate extends ConsumerWidget {
  const _ProjectsGate({required this.spaceId, required this.builder});

  final String spaceId;
  final Widget Function(List<Project> projects) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(projectsProvider(spaceId));
    return projects.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(
        error: e,
        onRetry: () => ref.invalidate(projectsProvider(spaceId)),
      ),
      data: (list) => list.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  BugStrings.noProjects,
                  textAlign: TextAlign.center,
                  style: AppText.bodyMd.copyWith(
                    color: context.appColors.textSecondary,
                  ),
                ),
              ),
            )
          : builder(list),
    );
  }
}

/// Assignee dropdown fed by the members of the selected project.
class _AssigneeField extends ConsumerWidget {
  const _AssigneeField({
    required this.projectId,
    required this.value,
    required this.enabled,
    required this.decoration,
    required this.onChanged,
  });

  final String projectId;
  final String? value;
  final bool enabled;
  final InputDecoration decoration;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(projectMembersProvider(projectId));
    final colors = context.appColors;
    return members.when(
      loading: () => InputDecorator(
        decoration: decoration,
        child: Text(
          BugStrings.membersLoading,
          style: AppText.bodyMd.copyWith(color: colors.textMuted),
        ),
      ),
      error: (e, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InputDecorator(
            decoration: decoration,
            child: Text(
              BugStrings.membersFailed,
              style: AppText.bodyMd.copyWith(color: colors.textMuted),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () =>
                  ref.invalidate(projectMembersProvider(projectId)),
              child: Text(SpacesStrings.retry),
            ),
          ),
          Text(
            apiErrorMessage(e),
            style: AppText.badgeLabel.copyWith(color: colors.statusCritical),
          ),
        ],
      ),
      data: (list) {
        final ids = {for (final m in list) m.userId};
        final current = ids.contains(value) ? value : null;
        return DropdownButtonFormField<String?>(
          key: ValueKey('assignee-$current'),
          initialValue: current,
          decoration: decoration,
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text(BugStrings.noAssignee),
            ),
            for (final m in list)
              DropdownMenuItem<String?>(value: m.userId, child: Text(m.name)),
          ],
          onChanged: enabled ? onChanged : null,
        );
      },
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text, this.icon, {this.required = false});

  final String text;
  final IconData icon;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          Icon(icon, size: 18, color: colors.brand),
          const SizedBox(width: AppSpacing.xs),
          Text(
            text,
            style: AppText.headlineSm.copyWith(color: colors.textPrimary),
          ),
          if (required) ...[
            const SizedBox(width: AppSpacing.xs),
            Text(
              BugStrings.required,
              style: AppText.badgeLabel.copyWith(color: colors.statusCritical),
            ),
          ],
        ],
      ),
    );
  }
}

/// Success banner: the created item, with a link to its page.
class _CreatedBanner extends StatelessWidget {
  const _CreatedBanner({
    required this.created,
    required this.onView,
    required this.onDismiss,
  });

  final CreatedWorkItem created;
  final VoidCallback onView;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: colors.statusCompleted),
      ),
      child: Row(
        children: [
          Icon(Symbols.check_circle, color: colors.statusCompleted),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  BugStrings.created,
                  style: AppText.headlineSm.copyWith(color: colors.textPrimary),
                ),
                Text(
                  created.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodySm.copyWith(color: colors.textSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: BugStrings.dismiss,
            onPressed: onDismiss,
            icon: const Icon(Symbols.close),
          ),
          FilledButton(onPressed: onView, child: Text(BugStrings.view)),
        ],
      ),
    );
  }
}
