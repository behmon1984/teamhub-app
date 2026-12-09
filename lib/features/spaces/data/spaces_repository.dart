import '../../../api/api_client.dart';
import '../../../api/endpoints.dart';
import '../../../api/pagination.dart';
import 'models.dart';

/// Spaces, projects and members (read-only) plus unread counts. Lists follow
/// `next_cursor` to the end; every failure is an `ApiException`.
class SpacesRepository {
  SpacesRepository(this._api, {this.pageSize = 100});

  final ApiClient _api;

  /// `limit` sent with every list call (contract: 1..100, default 30).
  final int pageSize;

  Future<List<T>> _all<T>(
    Endpoint endpoint,
    T Function(Map<String, dynamic>) fromJson, {
    Map<String, String> pathParams = const {},
  }) {
    return fetchAllPages<T>((cursor) async {
      return _api.sendFor(
        endpoint,
        (json) => CursorPage.fromJson(json, fromJson),
        pathParams: pathParams,
        query: <String, dynamic>{'limit': pageSize, 'cursor': ?cursor},
      );
    });
  }

  /// Spaces the caller is a member of.
  Future<List<Space>> listSpaces() => _all(Endpoints.spaces, Space.fromJson);

  Future<Space> getSpace(String spaceId) => _api.sendFor(
    Endpoints.space,
    Space.fromJson,
    pathParams: {'space_id': spaceId},
  );

  Future<List<Project>> listProjects(String spaceId) => _all(
    Endpoints.spaceProjects,
    Project.fromJson,
    pathParams: {'space_id': spaceId},
  );

  Future<List<Member>> listMembers(String spaceId) => _all(
    Endpoints.spaceMembers,
    Member.fromJson,
    pathParams: {'space_id': spaceId},
  );

  Future<Project> getProject(String projectId) => _api.sendFor(
    Endpoints.project,
    Project.fromJson,
    pathParams: {'project_id': projectId},
  );

  Future<List<Member>> listProjectMembers(String projectId) => _all(
    Endpoints.projectMembers,
    Member.fromJson,
    pathParams: {'project_id': projectId},
  );

  /// Unread counts across all my channels.
  Future<UnreadCounts> unread() =>
      _api.sendFor(Endpoints.unread, UnreadCounts.fromJson);
}
