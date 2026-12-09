// Wire models for the reports: digest, space progress, sync health and the
// event feed. Field names are exactly the contract's (snake_case on the wire).
import 'package:json_annotation/json_annotation.dart';

import '../../spaces/data/models.dart' show Project;

part 'reports_models.g.dart';

/// `components.schemas.StateGroup`.
@JsonEnum()
enum StateGroup { backlog, unstarted, started, completed, cancelled }

/// `components.schemas.SyncHealth.status`.
@JsonEnum()
enum SyncStatus { ok, lagging, down }

/// `components.schemas.SyncHealth`.
@JsonSerializable(fieldRename: FieldRename.snake)
class SyncHealth {
  const SyncHealth({
    required this.status,
    this.lastWebhookAt,
    this.lastReconcileAt,
    required this.pendingEvents,
  });

  factory SyncHealth.fromJson(Map<String, dynamic> json) =>
      _$SyncHealthFromJson(json);

  final SyncStatus status;
  final DateTime? lastWebhookAt;
  final DateTime? lastReconcileAt;
  final int pendingEvents;

  Map<String, dynamic> toJson() => _$SyncHealthToJson(this);
}

/// `components.schemas.KpiCounts`. Every count is optional on the wire.
@JsonSerializable(fieldRename: FieldRename.snake)
class KpiCounts {
  const KpiCounts({
    this.openBugs,
    this.openTasks,
    this.doneThisWeek,
    this.overdue,
    this.unassigned,
  });

  factory KpiCounts.fromJson(Map<String, dynamic> json) =>
      _$KpiCountsFromJson(json);

  final int? openBugs;
  final int? openTasks;
  final int? doneThisWeek;
  final int? overdue;
  final int? unassigned;

  Map<String, dynamic> toJson() => _$KpiCountsToJson(this);
}

/// `components.schemas.ProgressItem`: a completed item in progress / digest.
@JsonSerializable(fieldRename: FieldRename.snake)
class ProgressItem {
  const ProgressItem({
    required this.workItemId,
    required this.title,
    this.plainSummary,
    this.completedAt,
  });

  factory ProgressItem.fromJson(Map<String, dynamic> json) =>
      _$ProgressItemFromJson(json);

  final String workItemId;
  final String title;
  final String? plainSummary;
  final DateTime? completedAt;

  Map<String, dynamic> toJson() => _$ProgressItemToJson(this);
}

/// `components.schemas.WorkItemRef`: an opened or overdue item in a digest.
@JsonSerializable(fieldRename: FieldRename.snake)
class WorkItemRef {
  const WorkItemRef({required this.id, required this.title, this.stateGroup});

  factory WorkItemRef.fromJson(Map<String, dynamic> json) =>
      _$WorkItemRefFromJson(json);

  final String id;
  final String title;
  final StateGroup? stateGroup;

  Map<String, dynamic> toJson() => _$WorkItemRefToJson(this);
}

/// `components.schemas.CycleProgress`.
@JsonSerializable(fieldRename: FieldRename.snake)
class CycleProgress {
  const CycleProgress({
    this.name,
    this.startDate,
    this.endDate,
    required this.done,
    required this.total,
    this.percent,
  });

  factory CycleProgress.fromJson(Map<String, dynamic> json) =>
      _$CycleProgressFromJson(json);

  final String? name;
  final DateTime? startDate;
  final DateTime? endDate;
  final int done;
  final int total;
  final double? percent;

  Map<String, dynamic> toJson() => _$CycleProgressToJson(this);
}

/// `components.schemas.ProjectProgress`.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ProjectProgress {
  const ProjectProgress({
    required this.projectId,
    required this.done,
    required this.total,
    this.percent,
    this.newFeatures,
    this.fixedBugs,
    this.currentCycle,
    this.kpis,
    this.sync,
    this.generatedAt,
  });

  factory ProjectProgress.fromJson(Map<String, dynamic> json) =>
      _$ProjectProgressFromJson(json);

  final String projectId;
  final int done;
  final int total;
  final double? percent;
  final List<ProgressItem>? newFeatures;
  final List<ProgressItem>? fixedBugs;
  final CycleProgress? currentCycle;
  final KpiCounts? kpis;
  final SyncHealth? sync;
  final DateTime? generatedAt;

  Map<String, dynamic> toJson() => _$ProjectProgressToJson(this);
}

/// `components.schemas.SpaceProgress` (`GET /v1/spaces/{id}/progress`).
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class SpaceProgress {
  const SpaceProgress({
    required this.spaceId,
    required this.projects,
    this.kpis,
    this.sync,
    this.generatedAt,
  });

  factory SpaceProgress.fromJson(Map<String, dynamic> json) =>
      _$SpaceProgressFromJson(json);

  final String spaceId;
  final List<ProjectProgress> projects;
  final KpiCounts? kpis;
  final SyncHealth? sync;
  final DateTime? generatedAt;

  Map<String, dynamic> toJson() => _$SpaceProgressToJson(this);
}

/// One project entry of a [Digest].
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class DigestProject {
  const DigestProject({
    required this.project,
    required this.progress,
    this.completed,
    this.opened,
    this.overdue,
  });

  factory DigestProject.fromJson(Map<String, dynamic> json) =>
      _$DigestProjectFromJson(json);

  final Project project;
  final ProjectProgress progress;
  final List<ProgressItem>? completed;
  final List<WorkItemRef>? opened;
  final List<WorkItemRef>? overdue;

  Map<String, dynamic> toJson() => _$DigestProjectToJson(this);
}

/// `components.schemas.Digest` (`GET /v1/spaces/{id}/digest`).
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class Digest {
  const Digest({
    required this.spaceId,
    required this.weekOf,
    required this.projects,
    this.kpis,
    this.generatedAt,
  });

  factory Digest.fromJson(Map<String, dynamic> json) => _$DigestFromJson(json);

  final String spaceId;

  /// Monday of the week (Gregorian), a `date` on the wire.
  final DateTime weekOf;
  final List<DigestProject> projects;
  final KpiCounts? kpis;
  final DateTime? generatedAt;

  Map<String, dynamic> toJson() => _$DigestToJson(this);
}

/// `components.schemas.Event` (`GET /v1/spaces/{id}/events`).
/// [source] is kept as the wire string so a new source does not break parsing.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class Event {
  const Event({
    required this.id,
    required this.source,
    required this.type,
    this.summary,
    this.payload,
    required this.createdAt,
  });

  factory Event.fromJson(Map<String, dynamic> json) => _$EventFromJson(json);

  final String id;

  /// One of plane_webhook, reconcile, mcp, system, stt.
  final String source;
  final String type;
  final String? summary;
  final Map<String, dynamic>? payload;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => _$EventToJson(this);
}
