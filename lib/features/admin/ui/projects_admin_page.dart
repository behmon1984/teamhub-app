import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../api/api_exception.dart';
import '../../../api/models.dart';
import '../../../ui/format.dart';
import '../../../ui/l10n.dart';
import '../../../ui/theme.dart';
import '../../auth/data/auth_controller.dart';
import '../../auth/ui/auth_errors.dart' as auth_errors;
import '../../spaces/data/models.dart';
import '../../spaces/data/spaces_providers.dart';
import '../../spaces/ui/state_views.dart';
import '../data/admin_models.dart';
import '../data/admin_repository.dart';
import 'admin_strings.dart';
import 'project_form_sheet.dart';

/// /admin/projects: superadmin-only list of every project of a space
/// (hidden ones included) with create / edit / delete.
class ProjectsAdminPage extends ConsumerStatefulWidget {
  const ProjectsAdminPage({super.key});

  @override
  ConsumerState<ProjectsAdminPage> createState() => _ProjectsAdminPageState();
}

class _ProjectsAdminPageState extends ConsumerState<ProjectsAdminPage> {
  String? _spaceId;

  bool get _isSuperadmin {
    final auth = ref.read(authControllerProvider);
    return auth is AuthSignedIn && auth.me.isSuperadmin;
  }

  void _refreshProjects(String spaceId) {
    ref.invalidate(adminProjectsProvider(spaceId));
    // Member-side lists (progress, messages) must pick the change up too.
    ref.invalidate(projectsProvider(spaceId));
    ref.invalidate(adminSpacesProvider);
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _openForm(String spaceId, {Project? project}) async {
    final saved = await showProjectFormSheet(
      context,
      spaceId: spaceId,
      project: project,
    );
    if (saved != true || !mounted) return;
    _refreshProjects(spaceId);
    _toast(project == null ? AdminStrings.created : AdminStrings.updated);
  }

  Future<void> _delete(String spaceId, Project project) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AdminStrings.deleteTitle),
        content: Text(AdminStrings.deleteBody(project.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(AdminStrings.cancel),
          ),
          TextButton(
            key: const Key('confirm-delete-project'),
            style: TextButton.styleFrom(
              foregroundColor: context.appColors.statusCritical,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(AdminStrings.deleteConfirm),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await ref.read(adminRepositoryProvider).deleteProject(project.id);
      if (!mounted) return;
      _refreshProjects(spaceId);
      _toast(AdminStrings.deleted);
    } on ApiException catch (e) {
      if (!mounted) return;
      _toast(
        e.code == ErrorCode.conflict
            ? AdminStrings.conflict
            : auth_errors.apiErrorMessage(e),
      );
    } catch (_) {
      if (mounted) _toast(l10n.unexpectedErrorRetry);
    }
  }

  /// The space being managed: the user's pick, else the current space, else
  /// the first one.
  String _selected(List<AdminSpace> items) {
    if (items.any((s) => s.id == _spaceId)) return _spaceId!;
    final current = ref.read(currentSpaceProvider).value?.id;
    if (items.any((s) => s.id == current)) return current!;
    return items.first.id;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    // Rebuild on auth changes (sign-out while the page is open).
    ref.watch(authControllerProvider);
    final allowed = _isSuperadmin;
    // Not even requested for a non-superadmin (the admin API is hidden).
    final spaces = allowed ? ref.watch(adminSpacesProvider) : null;
    final spaceItems = spaces?.value;
    final fabSpace = (spaceItems == null || spaceItems.isEmpty)
        ? null
        : _selected(spaceItems);

    final Widget body;
    if (spaces == null) {
      body = _Message(
        key: const Key('admin-not-allowed'),
        text: AdminStrings.notAllowed,
      );
    } else {
      body = spaces.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          error: e,
          onRetry: () => ref.invalidate(adminSpacesProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return _Message(
              key: const Key('admin-no-spaces'),
              text: AdminStrings.noSpaces,
            );
          }
          final selected = _selected(items);
          return _SpaceProjects(
            spaces: items,
            spaceId: selected,
            onSpace: (id) => setState(() => _spaceId = id),
            onEdit: (p) => _openForm(selected, project: p),
            onDelete: (p) => _delete(selected, p),
          );
        },
      );
    }

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        toolbarHeight: 64,
        titleSpacing: AppSpacing.base,
        title: Text(
          AdminStrings.pageTitle,
          style: AppText.headlineLgMobile.copyWith(color: colors.textPrimary),
        ),
      ),
      floatingActionButton: fabSpace == null
          ? null
          : FloatingActionButton.extended(
              key: const Key('new-project'),
              onPressed: () => _openForm(fabSpace),
              icon: const Icon(Symbols.add),
              label: Text(AdminStrings.newProject),
            ),
      body: SafeArea(child: body),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: AppText.bodyMd.copyWith(color: colors.textSecondary),
        ),
      ),
    );
  }
}

class _SpaceProjects extends ConsumerWidget {
  const _SpaceProjects({
    required this.spaces,
    required this.spaceId,
    required this.onSpace,
    required this.onEdit,
    required this.onDelete,
  });

  final List<AdminSpace> spaces;
  final String spaceId;
  final ValueChanged<String> onSpace;
  final ValueChanged<Project> onEdit;
  final ValueChanged<Project> onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final projects = ref.watch(adminProjectsProvider(spaceId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (spaces.length > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.base,
              AppSpacing.sm,
              AppSpacing.base,
              0,
            ),
            child: DropdownButtonFormField<String>(
              key: const Key('admin-space-picker'),
              initialValue: spaceId,
              decoration: InputDecoration(labelText: AdminStrings.spaceLabel),
              items: [
                for (final s in spaces)
                  DropdownMenuItem(value: s.id, child: Text(s.name)),
              ],
              onChanged: (v) {
                if (v != null) onSpace(v);
              },
            ),
          ),
        Expanded(
          child: projects.when(
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(
              error: e,
              onRetry: () => ref.invalidate(adminProjectsProvider(spaceId)),
            ),
            data: (items) {
              if (items.isEmpty) {
                return _Message(
                  key: const Key('admin-projects-empty'),
                  text: AdminStrings.empty,
                );
              }
              return RefreshIndicator(
                onRefresh: () =>
                    ref.refresh(adminProjectsProvider(spaceId).future),
                child: ListView.separated(
                  // Room for the floating button.
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.base,
                    AppSpacing.base,
                    AppSpacing.base,
                    96,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, i) => _ProjectCard(
                    project: items[i],
                    onEdit: () => onEdit(items[i]),
                    onDelete: () => onDelete(items[i]),
                    colors: colors,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

enum _Action { edit, delete }

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({
    required this.project,
    required this.onEdit,
    required this.onDelete,
    required this.colors,
  });

  final Project project;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final description = project.description;
    final hidden = project.hidden ?? false;
    final linked = (project.planeProjectId ?? '').isNotEmpty;
    return Container(
      key: Key('project-${project.id}'),
      padding: const EdgeInsets.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  project.name,
                  style: AppText.headlineSm.copyWith(color: colors.textPrimary),
                ),
                if (description != null && description.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.bodySm.copyWith(color: colors.textSecondary),
                  ),
                ],
                if (hidden || linked || project.createdAt != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (hidden)
                        _Badge(
                          icon: Symbols.visibility_off,
                          label: AdminStrings.hiddenBadge,
                          color: colors.brand,
                        ),
                      if (linked)
                        _Badge(
                          icon: Symbols.link,
                          label: AdminStrings.planeBadge,
                          color: colors.statusCompleted,
                        ),
                      if (project.createdAt != null)
                        Text(
                          formatRelativeTime(project.createdAt!),
                          style: AppText.badgeLabel.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          PopupMenuButton<_Action>(
            key: Key('project-menu-${project.id}'),
            tooltip: AdminStrings.menuTooltip,
            onSelected: (a) => switch (a) {
              _Action.edit => onEdit(),
              _Action.delete => onDelete(),
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                key: Key('edit-${project.id}'),
                value: _Action.edit,
                child: Text(AdminStrings.edit),
              ),
              PopupMenuItem(
                key: Key('delete-${project.id}'),
                value: _Action.delete,
                child: Text(
                  AdminStrings.delete,
                  style: TextStyle(color: colors.statusCritical),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(label, style: AppText.badgeLabel.copyWith(color: color)),
      ],
    );
  }
}
