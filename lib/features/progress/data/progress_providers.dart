import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_controller.dart';
import '../../auth/data/auth_providers.dart';
import 'progress_models.dart';
import 'progress_repository.dart';

/// API failures are shown with a retry button, not retried silently.
Duration? _noRetry(int retryCount, Object error) => null;

final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => ProgressRepository(ref.watch(apiClientProvider)),
);

/// Id of the signed-in user (null when signed out); every provider watches it
/// so cached data is dropped on sign-out / user switch.
final _userIdProvider = Provider<String?>((ref) {
  final auth = ref.watch(authControllerProvider);
  return auth is AuthSignedIn ? auth.me.id : null;
});

/// Space-level KPIs and per-project progress. Refresh with
/// `ref.invalidate(spaceProgressProvider(id))`.
final spaceProgressProvider = FutureProvider.family<SpaceProgress, String>((
  ref,
  spaceId,
) {
  ref.watch(_userIdProvider);
  return ref.watch(progressRepositoryProvider).spaceProgress(spaceId);
}, retry: _noRetry);

final projectProgressProvider = FutureProvider.family<ProjectProgress, String>((
  ref,
  projectId,
) {
  ref.watch(_userIdProvider);
  return ref.watch(progressRepositoryProvider).projectProgress(projectId);
}, retry: _noRetry);

/// Key of a project work-item list.
typedef WorkItemListKey = ({String projectId, WorkItemFilter filter});

/// Loaded pages of a work-item list.
class PagedWorkItems {
  const PagedWorkItems({
    required this.items,
    this.nextCursor,
    this.loadingMore = false,
    this.loadMoreError,
  });

  final List<WorkItem> items;
  final String? nextCursor;
  final bool loadingMore;

  /// Set when the last `loadMore` failed (the list itself stays usable).
  final Object? loadMoreError;

  bool get hasMore => nextCursor != null;

  PagedWorkItems copyWith({
    List<WorkItem>? items,
    String? nextCursor,
    bool clearCursor = false,
    bool? loadingMore,
    Object? loadMoreError,
    bool clearError = false,
  }) => PagedWorkItems(
    items: items ?? this.items,
    nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
    loadingMore: loadingMore ?? this.loadingMore,
    loadMoreError: clearError ? null : (loadMoreError ?? this.loadMoreError),
  );
}

/// Infinite-scroll list of a project's work items for one filter.
class WorkItemListNotifier extends AsyncNotifier<PagedWorkItems> {
  WorkItemListNotifier(this.key);

  final WorkItemListKey key;

  ProgressRepository get _repo => ref.read(progressRepositoryProvider);

  @override
  Future<PagedWorkItems> build() async {
    ref.watch(_userIdProvider);
    final page = await ref
        .watch(progressRepositoryProvider)
        .listWorkItems(key.projectId, filter: key.filter);
    return PagedWorkItems(items: page.items, nextCursor: page.nextCursor);
  }

  /// Fetches the next page (no-op while loading or at the end).
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true, clearError: true));
    try {
      final page = await _repo.listWorkItems(
        key.projectId,
        filter: key.filter,
        cursor: current.nextCursor,
      );
      final seen = {for (final i in current.items) i.id};
      state = AsyncData(
        PagedWorkItems(
          items: [
            ...current.items,
            ...page.items.where((i) => !seen.contains(i.id)),
          ],
          nextCursor: page.nextCursor,
        ),
      );
    } catch (e) {
      state = AsyncData(current.copyWith(loadingMore: false, loadMoreError: e));
    }
  }
}

final workItemListProvider =
    AsyncNotifierProvider.family<
      WorkItemListNotifier,
      PagedWorkItems,
      WorkItemListKey
    >(WorkItemListNotifier.new, retry: _noRetry);

/// Every work item of a project (all pages): relation picker and team view.
final allWorkItemsProvider = FutureProvider.family<List<WorkItem>, String>((
  ref,
  projectId,
) {
  ref.watch(_userIdProvider);
  return ref.watch(progressRepositoryProvider).listAllWorkItems(projectId);
}, retry: _noRetry);

/// One work item with optimistic edits. Failures of the mutating methods
/// roll the state back and rethrow the `ApiException`.
class WorkItemNotifier extends AsyncNotifier<WorkItem> {
  WorkItemNotifier(this.id);

  final String id;

  ProgressRepository get _repo => ref.read(progressRepositoryProvider);

  @override
  Future<WorkItem> build() {
    ref.watch(_userIdProvider);
    return ref.watch(progressRepositoryProvider).getWorkItem(id);
  }

  void _invalidateDependants() {
    ref.invalidate(workItemListProvider);
    ref.invalidate(allWorkItemsProvider);
    ref.invalidate(spaceProgressProvider);
    ref.invalidate(projectProgressProvider);
  }

  /// PATCH with an immediate local update; [assignee] is the new assignee
  /// shown while the request is in flight.
  Future<void> applyPatch(WorkItemPatch patch, {ApiUser? assignee}) async {
    final before = state.value;
    if (before == null) return;
    state = AsyncData(
      before.copyWith(
        stateGroup: patch.stateGroup,
        priority: patch.priority,
        assignee: assignee,
        clearAssignee: patch.unassign,
      ),
    );
    try {
      final saved = await _repo.updateWorkItem(id, patch);
      state = AsyncData(saved);
      _invalidateDependants();
    } catch (_) {
      state = AsyncData(before);
      rethrow;
    }
  }

  /// Adds a blocked_by / blocks relation to [other].
  Future<void> addRelation(RelationType type, WorkItemRef other) async {
    final before = state.value;
    if (before == null) return;
    final saved = await _repo.addRelation(
      id,
      RelationCreate(type: type, workItemId: other.id),
    );
    state = AsyncData(saved);
    _invalidateDependants();
  }

  /// Removes the relation to [relatedId] (optimistic, rolled back on error).
  Future<void> removeRelation(String relatedId) async {
    final before = state.value;
    if (before == null) return;
    state = AsyncData(
      before.copyWith(
        blockedBy: [
          for (final r in before.blockedBy)
            if (r.id != relatedId) r,
        ],
        blocks: [
          for (final r in before.blocks)
            if (r.id != relatedId) r,
        ],
      ),
    );
    try {
      await _repo.removeRelation(id, relatedId);
      _invalidateDependants();
    } catch (_) {
      state = AsyncData(before);
      rethrow;
    }
  }
}

final workItemProvider =
    AsyncNotifierProvider.family<WorkItemNotifier, WorkItem, String>(
      WorkItemNotifier.new,
      retry: _noRetry,
    );

/// Loaded pages of a comment list.
class PagedComments {
  const PagedComments({
    required this.items,
    this.nextCursor,
    this.loadingMore = false,
    this.loadMoreError,
  });

  final List<Comment> items;
  final String? nextCursor;
  final bool loadingMore;
  final Object? loadMoreError;

  bool get hasMore => nextCursor != null;
}

/// Comments of a work item, with `loadMore` and `post`.
class CommentsNotifier extends AsyncNotifier<PagedComments> {
  CommentsNotifier(this.workItemId);

  final String workItemId;

  ProgressRepository get _repo => ref.read(progressRepositoryProvider);

  @override
  Future<PagedComments> build() async {
    ref.watch(_userIdProvider);
    final page = await ref
        .watch(progressRepositoryProvider)
        .listComments(workItemId);
    return PagedComments(items: page.items, nextCursor: page.nextCursor);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(
      PagedComments(
        items: current.items,
        nextCursor: current.nextCursor,
        loadingMore: true,
      ),
    );
    try {
      final page = await _repo.listComments(
        workItemId,
        cursor: current.nextCursor,
      );
      final seen = {for (final c in current.items) c.id};
      state = AsyncData(
        PagedComments(
          items: [
            ...current.items,
            ...page.items.where((c) => !seen.contains(c.id)),
          ],
          nextCursor: page.nextCursor,
        ),
      );
    } catch (e) {
      state = AsyncData(
        PagedComments(
          items: current.items,
          nextCursor: current.nextCursor,
          loadMoreError: e,
        ),
      );
    }
  }

  /// Posts a comment; throws `ApiException` on failure (state untouched).
  Future<void> post(CommentCreate body) async {
    final created = await _repo.createComment(workItemId, body);
    final current = state.value;
    if (current == null || current.hasMore) {
      ref.invalidateSelf();
      return;
    }
    state = AsyncData(
      PagedComments(items: [...current.items, created], nextCursor: null),
    );
  }
}

final commentsProvider =
    AsyncNotifierProvider.family<CommentsNotifier, PagedComments, String>(
      CommentsNotifier.new,
      retry: _noRetry,
    );

/// Delay that merges a burst of realtime events into one refetch.
final progressSyncDebounceProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 300),
);

/// Refreshes the open work item, lists and progress on `work_item.updated`
/// and after a realtime resync. Watched by the progress screens; it does not
/// touch the realtime client's lifecycle.
final progressSyncProvider = Provider<void>((ref) {
  final client = ref.watch(realtimeClientProvider);
  final debounce = ref.watch(progressSyncDebounceProvider);
  Timer? timer;
  final ids = <String>{};
  var all = false;

  void flush() {
    for (final id in ids) {
      ref.invalidate(workItemProvider(id));
    }
    if (all) ref.invalidate(workItemProvider);
    ids.clear();
    all = false;
    ref.invalidate(workItemListProvider);
    ref.invalidate(allWorkItemsProvider);
    ref.invalidate(spaceProgressProvider);
    ref.invalidate(projectProgressProvider);
  }

  void schedule() {
    timer?.cancel();
    timer = Timer(debounce, flush);
  }

  final eventSub = client.events
      .where((e) => e.type == 'work_item.updated')
      .listen((e) {
        final id = e.data['id'];
        if (id is String) {
          ids.add(id);
        } else {
          all = true;
        }
        schedule();
      });
  final resyncSub = client.onResync.listen((_) {
    all = true;
    schedule();
  });
  ref.onDispose(() {
    timer?.cancel();
    eventSub.cancel();
    resyncSub.cancel();
  });
});
