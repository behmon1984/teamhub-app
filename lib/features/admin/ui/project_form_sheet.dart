import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../api/api_exception.dart';
import '../../../api/models.dart';
import '../../../ui/l10n.dart';
import '../../../ui/theme.dart';
import '../../auth/ui/auth_errors.dart';
import '../../spaces/data/models.dart';
import '../../spaces/data/spaces_providers.dart';
import '../data/admin_models.dart';
import '../data/admin_repository.dart';
import 'admin_strings.dart';

/// Create ([project] null) or edit a project. Pops `true` after a save.
Future<bool?> showProjectFormSheet(
  BuildContext context, {
  required String spaceId,
  Project? project,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => ProjectFormSheet(spaceId: spaceId, project: project),
  );
}

class ProjectFormSheet extends ConsumerStatefulWidget {
  const ProjectFormSheet({super.key, required this.spaceId, this.project});

  final String spaceId;
  final Project? project;

  @override
  ConsumerState<ProjectFormSheet> createState() => _ProjectFormSheetState();
}

class _ProjectFormSheetState extends ConsumerState<ProjectFormSheet> {
  late final _name = TextEditingController(text: widget.project?.name ?? '');
  late final _description = TextEditingController(
    text: widget.project?.description ?? '',
  );
  late final _plane = TextEditingController(
    text: widget.project?.planeProjectId ?? '',
  );
  late bool _hidden = widget.project?.hidden ?? false;

  /// Selected member ids; null until the current project members are loaded
  /// (edit) so an unloaded list is never sent as "no members".
  Set<String>? _members;
  Object? _membersError;
  bool _saving = false;
  String? _error;

  bool get _editing => widget.project != null;

  @override
  void initState() {
    super.initState();
    if (_editing) {
      _loadCurrentMembers();
    } else {
      _members = <String>{};
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _plane.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentMembers() async {
    setState(() => _membersError = null);
    try {
      final current = await ref
          .read(spacesRepositoryProvider)
          .listProjectMembers(widget.project!.id);
      if (!mounted) return;
      setState(() => _members = {for (final m in current) m.userId});
    } catch (e) {
      if (mounted) setState(() => _membersError = e);
    }
  }

  String _messageOf(Object e) {
    if (e is ApiException) {
      if (e.code == ErrorCode.conflict) return AdminStrings.conflict;
      return apiErrorMessage(e);
    }
    return l10n.unexpectedErrorRetry;
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = AdminStrings.nameRequired);
      return;
    }
    if (name.length > 80) {
      setState(() => _error = AdminStrings.nameTooLong);
      return;
    }
    final description = _description.text.trim();
    final plane = _plane.text.trim();
    // member_ids replaces the whole membership and only matters for hidden
    // projects, so send it only then, and only once it is known.
    final members = (_hidden && _members != null) ? _members!.toList() : null;

    setState(() {
      _saving = true;
      _error = null;
    });
    final repo = ref.read(adminRepositoryProvider);
    try {
      final existing = widget.project;
      if (existing == null) {
        await repo.createProject(
          widget.spaceId,
          ProjectCreate(
            name: name,
            description: description.isEmpty ? null : description,
            hidden: _hidden,
            planeProjectId: plane.isEmpty ? null : plane,
            memberIds: members ?? const [],
          ),
        );
      } else {
        await repo.updateProject(
          existing.id,
          ProjectUpdate(
            name: name,
            // The contract has no null for description: '' clears it.
            description: description,
            hidden: _hidden,
            planeProjectId: plane.isEmpty ? null : plane,
            clearPlaneProjectId:
                plane.isEmpty && existing.planeProjectId != null,
            memberIds: members,
          ),
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = _messageOf(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.base,
          0,
          AppSpacing.base,
          AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _editing
                  ? AdminStrings.formEditTitle
                  : AdminStrings.formCreateTitle,
              style: AppText.headlineSm.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              key: const Key('project-name'),
              controller: _name,
              maxLength: 80,
              decoration: InputDecoration(labelText: AdminStrings.fieldName),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              key: const Key('project-description'),
              controller: _description,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: AdminStrings.fieldDescription,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              key: const Key('project-plane'),
              controller: _plane,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(labelText: AdminStrings.fieldPlane),
            ),
            const SizedBox(height: AppSpacing.sm),
            SwitchListTile(
              key: const Key('project-hidden'),
              contentPadding: EdgeInsets.zero,
              title: Text(
                AdminStrings.hiddenTitle,
                style: AppText.bodyMd.copyWith(color: colors.textPrimary),
              ),
              subtitle: Text(
                AdminStrings.hiddenHelp,
                style: AppText.bodySm.copyWith(color: colors.textMuted),
              ),
              value: _hidden,
              onChanged: _saving ? null : (v) => setState(() => _hidden = v),
            ),
            if (_hidden) _buildMembers(context),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                _error!,
                key: const Key('project-form-error'),
                style: AppText.bodySm.copyWith(color: colors.statusCritical),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(false),
                    child: Text(AdminStrings.cancel),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: FilledButton(
                    key: const Key('project-save'),
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            _editing ? AdminStrings.save : AdminStrings.create,
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMembers(BuildContext context) {
    final colors = context.appColors;
    final candidates = ref.watch(adminSpaceMembersProvider(widget.spaceId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.sm),
        Text(
          AdminStrings.membersTitle,
          style: AppText.badgeLabel.copyWith(color: colors.textMuted),
        ),
        if (_membersError != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    AdminStrings.membersLoadFailed,
                    key: const Key('members-error'),
                    style: AppText.bodySm.copyWith(
                      color: colors.statusCritical,
                    ),
                  ),
                ),
                TextButton(
                  key: const Key('members-retry'),
                  onPressed: _loadCurrentMembers,
                  child: Text(AdminStrings.retry),
                ),
              ],
            ),
          )
        else
          candidates.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(AppSpacing.base),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => TextButton(
              key: const Key('candidates-retry'),
              onPressed: () =>
                  ref.invalidate(adminSpaceMembersProvider(widget.spaceId)),
              child: Text(AdminStrings.retry),
            ),
            data: (items) {
              if (items.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Text(
                    AdminStrings.membersEmpty,
                    style: AppText.bodySm.copyWith(color: colors.textMuted),
                  ),
                );
              }
              final selected = _members;
              return Column(
                children: [
                  for (final Member m in items)
                    CheckboxListTile(
                      key: Key('member-${m.userId}'),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(m.name),
                      // Email-only members have no phone to tell them apart.
                      subtitle: m.phone == null && m.email != null
                          ? Text(m.email!, textDirection: TextDirection.ltr)
                          : null,
                      value: selected?.contains(m.userId) ?? false,
                      onChanged: selected == null || _saving
                          ? null
                          : (v) => setState(() {
                              if (v == true) {
                                selected.add(m.userId);
                              } else {
                                selected.remove(m.userId);
                              }
                            }),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}
