import '../../../api/api_client.dart';
import '../../../api/endpoints.dart';
import 'bug_report_models.dart';

/// `POST /v1/projects/{project_id}/bug-reports`. Throws [ApiException] only.
class BugReportRepository {
  BugReportRepository(this._api);

  final ApiClient _api;

  /// Creates a bug or task in [projectId]. The attachments and voice note must
  /// already be uploaded; the body refers to them by id.
  Future<CreatedWorkItem> submit(String projectId, BugReportCreate body) {
    return _api.sendFor(
      Endpoints.createBugReport,
      CreatedWorkItem.fromJson,
      pathParams: {'project_id': projectId},
      data: body.toJson(),
    );
  }
}
