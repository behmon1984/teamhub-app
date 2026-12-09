// Bug/task report wire models (contract: `BugReportCreate`, `Priority`,
// `WorkItem`). Field names on the wire are exactly the contract's; Dart
// names are camelCase. Enum values are the contract's literal strings
// (json_serializable uses the enum name).
import 'package:json_annotation/json_annotation.dart';

part 'bug_report_models.g.dart';

/// `BugReportCreate.kind` (default `bug`).
enum BugKind { task, bug }

/// `components.schemas.Priority`.
enum Priority { urgent, high, medium, low }

/// Body of `POST /v1/projects/{project_id}/bug-reports`.
///
/// Nullable fields are omitted from the JSON when null (the contract does not
/// allow `null` for them). `title` is required (1..200 characters).
@JsonSerializable(
  fieldRename: FieldRename.snake,
  includeIfNull: false,
  explicitToJson: true,
)
class BugReportCreate {
  const BugReportCreate({
    required this.title,
    this.kind = BugKind.bug,
    this.description,
    this.reproSteps,
    this.priority = Priority.medium,
    this.assigneeId,
    this.attachmentIds = const [],
    this.voiceId,
    this.createInPlane = true,
    this.emailAssignee = false,
    this.blockedByIds = const [],
  });

  factory BugReportCreate.fromJson(Map<String, dynamic> json) =>
      _$BugReportCreateFromJson(json);

  /// Contract `maxLength` of `title`.
  static const titleMaxLength = 200;

  /// Contract `maxItems` of `attachment_ids`.
  static const attachmentsMax = 10;

  final BugKind kind;

  /// 1..200 characters (`minLength` 1, `maxLength` 200).
  final String title;
  final String? description;

  /// Plain-text reproduction steps (`repro_steps`).
  final String? reproSteps;
  final Priority priority;

  /// Member user id (uuid).
  final String? assigneeId;

  /// Uploaded attachment ids, at most 10.
  final List<String> attachmentIds;

  /// One voice note (uuid). The contract takes a single id.
  final String? voiceId;

  /// Default true on the server.
  final bool createInPlane;

  /// Default false on the server.
  final bool emailAssignee;

  /// Work item ids this item is blocked by (uuid list).
  final List<String> blockedByIds;

  Map<String, dynamic> toJson() => _$BugReportCreateToJson(this);
}

/// The created item from the `201` response (`WorkItem`). Only the fields the
/// form needs are read; unknown fields are ignored.
@JsonSerializable(fieldRename: FieldRename.snake)
class CreatedWorkItem {
  const CreatedWorkItem({
    required this.id,
    required this.projectId,
    required this.kind,
    required this.title,
    this.stateName,
    this.planeUrl,
  });

  factory CreatedWorkItem.fromJson(Map<String, dynamic> json) =>
      _$CreatedWorkItemFromJson(json);

  /// Route id: `/work-items/{id}`.
  final String id;
  final String projectId;
  final BugKind kind;
  final String title;
  final String? stateName;
  final String? planeUrl;

  Map<String, dynamic> toJson() => _$CreatedWorkItemToJson(this);
}
