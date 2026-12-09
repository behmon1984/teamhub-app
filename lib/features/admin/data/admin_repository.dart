import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../api/api_client.dart';
import '../../../api/endpoints.dart';
import '../../../api/pagination.dart';
import '../../auth/data/auth_providers.dart';
import '../../spaces/data/models.dart';
import 'admin_models.dart';

/// Superadmin project management. Every failure is an `ApiException`.
class AdminRepository {
  AdminRepository(this._api, {this.pageSize = 100});

  final ApiClient _api;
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

  /// Every space, not only the ones the superadmin is a member of.
  Future<List<AdminSpace>> listSpaces() =>
      _all(Endpoints.adminSpaces, AdminSpace.fromJson);

  /// Members of [spaceId] (candidates for a project's `member_ids`).
  Future<List<Member>> listSpaceMembers(String spaceId) => _all(
    Endpoints.adminSpaceMembers,
    Member.fromJson,
    pathParams: {'space_id': spaceId},
  );

  /// Projects of [spaceId] including hidden ones.
  Future<List<Project>> listProjects(String spaceId) => _all(
    Endpoints.adminProjects,
    Project.fromJson,
    pathParams: {'space_id': spaceId},
  );

  Future<Project> createProject(String spaceId, ProjectCreate body) =>
      _api.sendFor(
        Endpoints.adminCreateProject,
        Project.fromJson,
        pathParams: {'space_id': spaceId},
        data: body.toJson(),
      );

  Future<Project> updateProject(String projectId, ProjectUpdate body) =>
      _api.sendFor(
        Endpoints.adminUpdateProject,
        Project.fromJson,
        pathParams: {'project_id': projectId},
        data: body.toJson(),
      );

  Future<void> deleteProject(String projectId) async {
    await _api.send(
      Endpoints.adminDeleteProject,
      pathParams: {'project_id': projectId},
    );
  }
}

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepository(ref.watch(apiClientProvider)),
);

Duration? _noRetry(int retryCount, Object error) => null;

/// All spaces (superadmin). autoDispose: re-read each time the page opens.
final adminSpacesProvider = FutureProvider.autoDispose<List<AdminSpace>>(
  (ref) => ref.watch(adminRepositoryProvider).listSpaces(),
  retry: _noRetry,
);

/// Projects of a space incl. hidden. Refresh with `ref.invalidate`.
final adminProjectsProvider = FutureProvider.autoDispose
    .family<List<Project>, String>(
      (ref, spaceId) =>
          ref.watch(adminRepositoryProvider).listProjects(spaceId),
      retry: _noRetry,
    );

/// Members of a space, for the project member picker.
final adminSpaceMembersProvider = FutureProvider.autoDispose
    .family<List<Member>, String>(
      (ref, spaceId) =>
          ref.watch(adminRepositoryProvider).listSpaceMembers(spaceId),
      retry: _noRetry,
    );
