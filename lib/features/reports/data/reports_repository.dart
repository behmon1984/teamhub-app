import '../../../api/api_client.dart';
import '../../../api/endpoints.dart';
import '../../../api/pagination.dart';
import 'reports_models.dart';

/// Digest, space progress and the event feed of one space. Every failure is
/// an `ApiException`.
class ReportsRepository {
  ReportsRepository(this._api);

  final ApiClient _api;

  /// Weekly digest of the last complete week (the server's default).
  Future<Digest> digest(String spaceId) => _api.sendFor(
    Endpoints.digest,
    Digest.fromJson,
    pathParams: {'space_id': spaceId},
  );

  /// Progress of every project I can see in the space.
  Future<SpaceProgress> progress(String spaceId) => _api.sendFor(
    Endpoints.spaceProgress,
    SpaceProgress.fromJson,
    pathParams: {'space_id': spaceId},
  );

  /// One page of the event feed. Pass the previous page's `nextCursor` to
  /// continue; a null cursor starts from the beginning.
  Future<CursorPage<Event>> events(
    String spaceId, {
    String? cursor,
    int limit = 50,
  }) {
    return _api.sendFor(
      Endpoints.spaceEvents,
      (json) => CursorPage.fromJson(json, Event.fromJson),
      pathParams: {'space_id': spaceId},
      query: <String, dynamic>{'limit': limit, 'cursor': ?cursor},
    );
  }
}
