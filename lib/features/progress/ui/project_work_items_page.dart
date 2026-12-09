import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../ui/theme.dart';
import '../../spaces/data/models.dart';
import '../../spaces/data/spaces_providers.dart';
import '../../spaces/ui/state_views.dart';
import '../data/progress_models.dart';
import '../data/progress_providers.dart';
import 'progress_routes.dart';
import 'progress_strings.dart';
import 'progress_widgets.dart';

/// Work items of one project with filters (state group, kind, priority,
/// assignee = me / anyone) and infinite scroll.
///
/// State group, kind and assignee are server-side filters (the contract's
/// query parameters); priority has no query parameter and filters the loaded
/// items on the client.
class ProjectWorkItemsPage extends ConsumerStatefulWidget {
  const ProjectWorkItemsPage({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<ProjectWorkItemsPage> createState() =>
      _ProjectWorkItemsPageState();
}

class _ProjectWorkItemsPageState extends ConsumerState<ProjectWorkItemsPage> {
  WorkItemFilter _filter = WorkItemFilter.none;
  Priority? _priority;

  WorkItemListKey get _key => (projectId: widget.projectId, filter: _filter);

  @override
  Widget build(BuildContext context) {
    ref.watch(progressSyncProvider);
    final space = ref.watch(currentSpaceProvider).value;
    final projects = space == null
        ? const <Project>[]
        : ref.watch(projectsProvider(space.id)).value ?? const <Project>[];
    String? name;
    for (final p in projects) {
      if (p.id == widget.projectId) name = p.name;
    }
    final list = ref.watch(workItemListProvider(_key));

    return Scaffold(
      appBar: AppBar(
        title: Text(name ?? ProgressStrings.workItems),
        actions: [
          IconButton(
            tooltip: ProgressStrings.teamPlanning,
            icon: const Icon(Icons.groups_outlined),
            onPressed: () =>
                context.push(ProgressRoutes.team(widget.projectId)),
          ),
        ],
      ),
      body: Column(
        children: [
          _Filters(
            filter: _filter,
            priority: _priority,
            onFilter: (f) => setState(() => _filter = f),
            onPriority: (p) => setState(() => _priority = p),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(projectProgressProvider(widget.projectId));
                ref.invalidate(workItemListProvider(_key));
                await ref.read(workItemListProvider(_key).future);
              },
              child: list.when(
                skipLoadingOnRefresh: true,
                loading: () => const LoadingView(),
                error: (e, _) => LayoutBuilder(
                  builder: (context, c) => SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: SizedBox(
                      height: c.maxHeight,
                      child: ErrorView(
                        error: e,
                        onRetry: () =>
                            ref.invalidate(workItemListProvider(_key)),
                      ),
                    ),
                  ),
                ),
                data: (page) => _ItemsList(
                  page: page,
                  priority: _priority,
                  onLoadMore: () =>
                      ref.read(workItemListProvider(_key).notifier).loadMore(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({
    required this.filter,
    required this.priority,
    required this.onFilter,
    required this.onPriority,
  });

  final WorkItemFilter filter;
  final Priority? priority;
  final ValueChanged<WorkItemFilter> onFilter;
  final ValueChanged<Priority?> onPriority;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    Widget row(String label, List<Widget> chips) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
      child: Row(
        children: [
          Text(label, style: AppText.bodySm.copyWith(color: colors.textMuted)),
          const SizedBox(width: AppSpacing.sm),
          for (final c in chips)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
              child: c,
            ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        children: [
          row(ProgressStrings.filterState, [
            ChoiceChip(
              label: Text(ProgressStrings.filterAll),
              selected: filter.stateGroup == null,
              onSelected: (_) =>
                  onFilter(filter.copyWith(clearStateGroup: true)),
            ),
            for (final g in StateGroup.values)
              ChoiceChip(
                label: Text(ProgressStrings.stateGroup(g)),
                selected: filter.stateGroup == g,
                onSelected: (_) => onFilter(filter.copyWith(stateGroup: g)),
              ),
          ]),
          row(ProgressStrings.filterPriority, [
            ChoiceChip(
              label: Text(ProgressStrings.filterAll),
              selected: priority == null,
              onSelected: (_) => onPriority(null),
            ),
            for (final p in Priority.values)
              ChoiceChip(
                label: Text(ProgressStrings.priorityLabel(p)),
                selected: priority == p,
                onSelected: (_) => onPriority(p),
              ),
          ]),
          row(ProgressStrings.filterAssignee, [
            ChoiceChip(
              label: Text(ProgressStrings.filterAnyone),
              selected: !filter.assigneeMe,
              onSelected: (_) => onFilter(filter.copyWith(assigneeMe: false)),
            ),
            ChoiceChip(
              label: Text(ProgressStrings.filterMine),
              selected: filter.assigneeMe,
              onSelected: (_) => onFilter(filter.copyWith(assigneeMe: true)),
            ),
            ChoiceChip(
              label: Text(ProgressStrings.filterKindTask),
              selected: filter.kind == WorkItemKind.task,
              onSelected: (s) => onFilter(
                s
                    ? filter.copyWith(kind: WorkItemKind.task)
                    : filter.copyWith(clearKind: true),
              ),
            ),
            ChoiceChip(
              label: Text(ProgressStrings.filterKindBug),
              selected: filter.kind == WorkItemKind.bug,
              onSelected: (s) => onFilter(
                s
                    ? filter.copyWith(kind: WorkItemKind.bug)
                    : filter.copyWith(clearKind: true),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}

class _ItemsList extends StatelessWidget {
  const _ItemsList({
    required this.page,
    required this.priority,
    required this.onLoadMore,
  });

  final PagedWorkItems page;
  final Priority? priority;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final items = [
      for (final i in page.items)
        if (priority == null || i.priority == priority) i,
    ];
    if (items.isEmpty && !page.hasMore) {
      return LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: c.maxHeight,
            child: Center(
              child: Text(
                ProgressStrings.noWorkItems,
                style: AppText.bodyMd.copyWith(
                  color: context.appColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      );
    }
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
      itemCount: items.length + (page.hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < items.length) {
          final item = items[index];
          return WorkItemTile(
            item: item,
            onTap: () => context.push(ProgressRoutes.workItem(item.id)),
          );
        }
        return _Footer(page: page, onLoadMore: onLoadMore);
      },
    );
  }
}

/// Last row while more pages exist: building it requests the next page, so
/// scrolling to the end loads more (also when a client filter hides items).
class _Footer extends StatefulWidget {
  const _Footer({required this.page, required this.onLoadMore});

  final PagedWorkItems page;
  final VoidCallback onLoadMore;

  @override
  State<_Footer> createState() => _FooterState();
}

class _FooterState extends State<_Footer> {
  @override
  void initState() {
    super.initState();
    _maybeLoad();
  }

  @override
  void didUpdateWidget(_Footer old) {
    super.didUpdateWidget(old);
    // A page arrived and more exist (client filter may still leave the list short).
    if (old.page.loadingMore && !widget.page.loadingMore) _maybeLoad();
  }

  void _maybeLoad() {
    if (widget.page.loadMoreError != null || widget.page.loadingMore) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onLoadMore();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.page.loadMoreError != null) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.base),
        child: Column(
          children: [
            Text(
              ProgressStrings.loadMoreFailed,
              style: AppText.bodySm.copyWith(
                color: context.appColors.textSecondary,
              ),
            ),
            TextButton(
              onPressed: widget.onLoadMore,
              child: Text(SpacesStrings.retry),
            ),
          ],
        ),
      );
    }
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.base),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
