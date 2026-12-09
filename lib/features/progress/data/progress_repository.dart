import '../../../api/api_client.dart';
import '../../../api/endpoints.dart';
import '../../../api/pagination.dart';
import 'progress_models.dart';

/// Progress dashboards, work items, comments and relations. Every failure is
/// an `ApiException`.
class ProgressRepository {
  ProgressRepository(this._api, {this.pageSize = 30});

  final ApiClient _api;

  /// `limit` sent with every list call (contract: 1..100, default 30).
  final int pageSize;

  Future<SpaceProgress> spaceProgress(String spaceId) => _api.sendFor(
    Endpoints.spaceProgress,
    SpaceProgress.fromJson,
    pathParams: {'space_id': spaceId},
  );

  Future<ProjectProgress> projectProgress(String projectId) => _api.sendFor(
    Endpoints.projectProgress,
    ProjectProgress.fromJson,
    pathParams: {'project_id': projectId},
  );

  /// One page of a project's work items; pass the previous page's
  /// `nextCursor` to continue.
  Future<CursorPage<WorkItem>> listWorkItems(
    String projectId, {
    WorkItemFilter filter = WorkItemFilter.none,
    String? cursor,
    int? limit,
  }) {
    return _api.sendFor(
      Endpoints.workItems,
      (json) => CursorPage.fromJson(json, WorkItem.fromJson),
      pathParams: {'project_id': projectId},
      query: <String, dynamic>{
        ...filter.toQuery(),
        'limit': limit ?? pageSize,
        'cursor': ?cursor,
      },
    );
  }

  /// Every work item of a project matching [filter] (follows `next_cursor`).
  Future<List<WorkItem>> listAllWorkItems(
    String projectId, {
    WorkItemFilter filter = WorkItemFilter.none,
  }) => fetchAllPages<WorkItem>(
    (cursor) =>
        listWorkItems(projectId, filter: filter, cursor: cursor, limit: 100),
  );

  Future<WorkItem> getWorkItem(String id) => _api.sendFor(
    Endpoints.workItem,
    WorkItem.fromJson,
    pathParams: {'work_item_id': id},
  );

  Future<WorkItem> updateWorkItem(String id, WorkItemPatch patch) =>
      _api.sendFor(
        Endpoints.updateWorkItem,
        WorkItem.fromJson,
        pathParams: {'work_item_id': id},
        data: patch.toJson(),
      );

  Future<CursorPage<Comment>> listComments(
    String workItemId, {
    String? cursor,
    int? limit,
  }) {
    return _api.sendFor(
      Endpoints.comments,
      (json) => CursorPage.fromJson(json, Comment.fromJson),
      pathParams: {'work_item_id': workItemId},
      query: <String, dynamic>{'limit': limit ?? pageSize, 'cursor': ?cursor},
    );
  }

  Future<Comment> createComment(String workItemId, CommentCreate body) =>
      _api.sendFor(
        Endpoints.createComment,
        Comment.fromJson,
        pathParams: {'work_item_id': workItemId},
        data: body.toJson(),
      );

  /// Adds a relation; returns the updated work item.
  Future<WorkItem> addRelation(String workItemId, RelationCreate body) =>
      _api.sendFor(
        Endpoints.addRelation,
        WorkItem.fromJson,
        pathParams: {'work_item_id': workItemId},
        data: body.toJson(),
      );

  Future<void> removeRelation(String workItemId, String relatedId) async {
    await _api.send(
      Endpoints.removeRelation,
      pathParams: {'work_item_id': workItemId, 'related_id': relatedId},
    );
  }
}
