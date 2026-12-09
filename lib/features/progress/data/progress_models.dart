// Wire models of the progress / work-item part of the contract. Field names on
// the wire are exactly the contract's (snake_case); Dart names are camelCase.
import 'package:json_annotation/json_annotation.dart';

import '../../media/data/media_models.dart';

part 'progress_models.g.dart';

/// `components.schemas.StateGroup`.
@JsonEnum()
enum StateGroup { backlog, unstarted, started, completed, cancelled }

/// `components.schemas.Priority`.
@JsonEnum()
enum Priority { urgent, high, medium, low }

/// `WorkItem.kind`.
@JsonEnum()
enum WorkItemKind { task, bug }

/// `WorkItem.live_status`.
@JsonEnum(fieldRename: FieldRename.snake)
enum LiveStatus { synced, syncing, stale, localOnly, error }

/// `SyncHealth.status`.
@JsonEnum()
enum SyncStatus { ok, lagging, down }

/// `RelationCreate.type`.
@JsonEnum(fieldRename: FieldRename.snake)
enum RelationType { blockedBy, blocks }

/// `components.schemas.User`.
@JsonSerializable(fieldRename: FieldRename.snake)
class ApiUser {
  const ApiUser({required this.id, required this.name, this.avatarUrl});

  factory ApiUser.fromJson(Map<String, dynamic> json) =>
      _$ApiUserFromJson(json);

  final String id;
  final String name;
  final String? avatarUrl;

  Map<String, dynamic> toJson() => _$ApiUserToJson(this);
}

/// `components.schemas.SyncHealth`.
@JsonSerializable(fieldRename: FieldRename.snake)
class SyncHealth {
  const SyncHealth({
    required this.status,
    this.lastWebhookAt,
    this.lastReconcileAt,
    this.pendingEvents,
  });

  factory SyncHealth.fromJson(Map<String, dynamic> json) =>
      _$SyncHealthFromJson(json);

  @JsonKey(unknownEnumValue: SyncStatus.down)
  final SyncStatus status;
  final DateTime? lastWebhookAt;
  final DateTime? lastReconcileAt;
  final int? pendingEvents;

  Map<String, dynamic> toJson() => _$SyncHealthToJson(this);
}

/// `components.schemas.ProgressItem`.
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

/// `components.schemas.CycleProgress`.
@JsonSerializable(fieldRename: FieldRename.snake)
class CycleProgress {
  const CycleProgress({
    required this.done,
    required this.total,
    this.name,
    this.startDate,
    this.endDate,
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

  /// 0..1, from [percent] (0..100) or else from done / total.
  double get fraction {
    final p = percent;
    if (p != null) return (p / 100).clamp(0, 1).toDouble();
    return total == 0 ? 0 : (done / total).clamp(0, 1).toDouble();
  }

  Map<String, dynamic> toJson() => _$CycleProgressToJson(this);
}

/// `components.schemas.KpiCounts`.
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

/// `components.schemas.ProjectProgress`.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ProjectProgress {
  const ProjectProgress({
    required this.projectId,
    required this.done,
    required this.total,
    required this.kpis,
    required this.sync,
    this.percent,
    this.newFeatures = const [],
    this.fixedBugs = const [],
    this.currentCycle,
    this.generatedAt,
  });

  factory ProjectProgress.fromJson(Map<String, dynamic> json) =>
      _$ProjectProgressFromJson(json);

  final String projectId;
  final int done;
  final int total;
  final double? percent;
  @JsonKey(defaultValue: <ProgressItem>[])
  final List<ProgressItem> newFeatures;
  @JsonKey(defaultValue: <ProgressItem>[])
  final List<ProgressItem> fixedBugs;
  final CycleProgress? currentCycle;
  final KpiCounts kpis;
  final SyncHealth sync;
  final DateTime? generatedAt;

  /// 0..1, from [percent] (0..100) or else from done / total.
  double get fraction {
    final p = percent;
    if (p != null) return (p / 100).clamp(0, 1).toDouble();
    return total == 0 ? 0 : (done / total).clamp(0, 1).toDouble();
  }

  Map<String, dynamic> toJson() => _$ProjectProgressToJson(this);
}

/// `components.schemas.SpaceProgress`.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class SpaceProgress {
  const SpaceProgress({
    required this.spaceId,
    required this.projects,
    required this.kpis,
    required this.sync,
    this.generatedAt,
  });

  factory SpaceProgress.fromJson(Map<String, dynamic> json) =>
      _$SpaceProgressFromJson(json);

  final String spaceId;
  final List<ProjectProgress> projects;
  final KpiCounts kpis;
  final SyncHealth sync;
  final DateTime? generatedAt;

  Map<String, dynamic> toJson() => _$SpaceProgressToJson(this);
}

/// `components.schemas.WorkItemBadge` (payload of `work_item.updated`).
@JsonSerializable(fieldRename: FieldRename.snake)
class WorkItemBadge {
  const WorkItemBadge({
    required this.id,
    required this.stateGroup,
    this.planeIssueId,
    this.sequenceId,
    this.stateName,
    this.priority,
  });

  factory WorkItemBadge.fromJson(Map<String, dynamic> json) =>
      _$WorkItemBadgeFromJson(json);

  final String id;
  final String? planeIssueId;
  final String? sequenceId;
  final StateGroup stateGroup;
  final String? stateName;
  final Priority? priority;

  Map<String, dynamic> toJson() => _$WorkItemBadgeToJson(this);
}

/// `components.schemas.Checklist` (one checklist entry).
@JsonSerializable(fieldRename: FieldRename.snake)
class Checklist {
  const Checklist({required this.id, required this.text, required this.done});

  factory Checklist.fromJson(Map<String, dynamic> json) =>
      _$ChecklistFromJson(json);

  final String id;
  final String text;
  final bool done;

  Map<String, dynamic> toJson() => _$ChecklistToJson(this);
}

/// `components.schemas.WorkItemRef` (an entry of blocked_by / blocks).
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

/// `WorkItem.cycle` (`{id, name}`).
@JsonSerializable(fieldRename: FieldRename.snake)
class WorkItemCycle {
  const WorkItemCycle({required this.id, this.name});

  factory WorkItemCycle.fromJson(Map<String, dynamic> json) =>
      _$WorkItemCycleFromJson(json);

  final String id;
  final String? name;

  Map<String, dynamic> toJson() => _$WorkItemCycleToJson(this);
}

/// `components.schemas.WorkItem`.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class WorkItem {
  const WorkItem({
    required this.id,
    required this.projectId,
    required this.kind,
    required this.title,
    required this.stateGroup,
    required this.priority,
    required this.createdAt,
    required this.liveStatus,
    this.planeIssueId,
    this.description,
    this.reproSteps,
    this.stateName,
    this.assignee,
    this.cycle,
    this.estimatePoints,
    this.dueDate,
    this.labels = const [],
    this.checklist = const [],
    this.attachments = const [],
    this.voice,
    this.blockedBy = const [],
    this.blocks = const [],
    this.sourceMessageId,
    this.createdBy,
    this.updatedAt,
    this.syncedAt,
    this.planeUrl,
  });

  factory WorkItem.fromJson(Map<String, dynamic> json) =>
      _$WorkItemFromJson(json);

  final String id;
  final String projectId;
  final String? planeIssueId;
  final WorkItemKind kind;
  final String title;
  final String? description;
  final String? reproSteps;
  final StateGroup stateGroup;
  final String? stateName;
  final Priority priority;
  final ApiUser? assignee;
  final WorkItemCycle? cycle;
  final double? estimatePoints;

  /// Calendar date (`format: date`) at local midnight.
  final DateTime? dueDate;
  @JsonKey(defaultValue: <String>[])
  final List<String> labels;
  @JsonKey(defaultValue: <Checklist>[])
  final List<Checklist> checklist;
  @JsonKey(defaultValue: <Attachment>[])
  final List<Attachment> attachments;
  final VoiceNote? voice;
  @JsonKey(defaultValue: <WorkItemRef>[])
  final List<WorkItemRef> blockedBy;
  @JsonKey(defaultValue: <WorkItemRef>[])
  final List<WorkItemRef> blocks;
  final String? sourceMessageId;
  final ApiUser? createdBy;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? syncedAt;
  final String? planeUrl;
  @JsonKey(unknownEnumValue: LiveStatus.error)
  final LiveStatus liveStatus;

  /// Copy for optimistic updates. [assignee] null keeps it; use
  /// [clearAssignee] to unassign.
  WorkItem copyWith({
    StateGroup? stateGroup,
    String? stateName,
    Priority? priority,
    ApiUser? assignee,
    bool clearAssignee = false,
    List<WorkItemRef>? blockedBy,
    List<WorkItemRef>? blocks,
  }) {
    return WorkItem(
      id: id,
      projectId: projectId,
      kind: kind,
      title: title,
      stateGroup: stateGroup ?? this.stateGroup,
      priority: priority ?? this.priority,
      createdAt: createdAt,
      liveStatus: liveStatus,
      planeIssueId: planeIssueId,
      description: description,
      reproSteps: reproSteps,
      stateName: stateGroup == null ? this.stateName : stateName,
      assignee: clearAssignee ? null : (assignee ?? this.assignee),
      cycle: cycle,
      estimatePoints: estimatePoints,
      dueDate: dueDate,
      labels: labels,
      checklist: checklist,
      attachments: attachments,
      voice: voice,
      blockedBy: blockedBy ?? this.blockedBy,
      blocks: blocks ?? this.blocks,
      sourceMessageId: sourceMessageId,
      createdBy: createdBy,
      updatedAt: updatedAt,
      syncedAt: syncedAt,
      planeUrl: planeUrl,
    );
  }

  Map<String, dynamic> toJson() => _$WorkItemToJson(this);
}

/// `components.schemas.WorkItemPatch`. Only the set fields are sent.
///
/// [assigneeId] null means "not changed"; set [unassign] to send an explicit
/// `assignee_id: null`. The handover fields are only sent together with an
/// assignee change (`handover_note` is "only meaningful with assignee_id").
class WorkItemPatch {
  const WorkItemPatch({
    this.stateGroup,
    this.stateId,
    this.priority,
    this.assigneeId,
    this.unassign = false,
    this.handoverNote,
    this.handoverVoiceId,
    this.title,
    this.description,
    this.dueDate,
    this.clearDueDate = false,
  });

  final StateGroup? stateGroup;
  final String? stateId;
  final Priority? priority;
  final String? assigneeId;
  final bool unassign;
  final String? handoverNote;
  final String? handoverVoiceId;
  final String? title;
  final String? description;
  final DateTime? dueDate;
  final bool clearDueDate;

  bool get changesAssignee => unassign || assigneeId != null;

  bool get isEmpty => toJson().isEmpty;

  Map<String, dynamic> toJson() {
    final note = handoverNote?.trim();
    return <String, dynamic>{
      'state_group': ?stateGroup?.name,
      'state_id': ?stateId,
      'priority': ?priority?.name,
      if (unassign) 'assignee_id': null else 'assignee_id': ?assigneeId,
      if (assigneeId != null && note != null && note.isNotEmpty)
        'handover_note': note,
      if (assigneeId != null) 'handover_voice_id': ?handoverVoiceId,
      'title': ?title,
      'description': ?description,
      if (clearDueDate)
        'due_date': null
      else if (dueDate != null)
        'due_date': _dateOnly(dueDate!),
    };
  }

  static String _dateOnly(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

/// `components.schemas.Comment`.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class Comment {
  const Comment({
    required this.id,
    required this.author,
    required this.body,
    required this.createdAt,
    this.planeCommentId,
    this.voice,
    this.attachments = const [],
    this.editedAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) =>
      _$CommentFromJson(json);

  final String id;
  final String? planeCommentId;
  final ApiUser author;
  final String body;
  final VoiceNote? voice;
  @JsonKey(defaultValue: <Attachment>[])
  final List<Attachment> attachments;
  final DateTime createdAt;
  final DateTime? editedAt;

  Map<String, dynamic> toJson() => _$CommentToJson(this);
}

/// `components.schemas.CommentCreate`.
class CommentCreate {
  const CommentCreate({this.body, this.voiceId, this.attachmentIds = const []});

  final String? body;
  final String? voiceId;
  final List<String> attachmentIds;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'body': ?body,
    'voice_id': ?voiceId,
    if (attachmentIds.isNotEmpty) 'attachment_ids': attachmentIds,
  };
}

/// `components.schemas.RelationCreate`.
class RelationCreate {
  const RelationCreate({required this.type, required this.workItemId});

  final RelationType type;
  final String workItemId;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': switch (type) {
      RelationType.blockedBy => 'blocked_by',
      RelationType.blocks => 'blocks',
    },
    'work_item_id': workItemId,
  };
}

/// Query filters of `GET /v1/projects/{id}/work-items`.
class WorkItemFilter {
  const WorkItemFilter({this.kind, this.stateGroup, this.assigneeMe = false});

  final WorkItemKind? kind;
  final StateGroup? stateGroup;

  /// `assignee=me` (the contract only defines `me`).
  final bool assigneeMe;

  static const none = WorkItemFilter();

  WorkItemFilter copyWith({
    WorkItemKind? kind,
    bool clearKind = false,
    StateGroup? stateGroup,
    bool clearStateGroup = false,
    bool? assigneeMe,
  }) => WorkItemFilter(
    kind: clearKind ? null : (kind ?? this.kind),
    stateGroup: clearStateGroup ? null : (stateGroup ?? this.stateGroup),
    assigneeMe: assigneeMe ?? this.assigneeMe,
  );

  Map<String, dynamic> toQuery() => <String, dynamic>{
    'kind': ?kind?.name,
    'state_group': ?stateGroup?.name,
    if (assigneeMe) 'assignee': 'me',
  };

  @override
  bool operator ==(Object other) =>
      other is WorkItemFilter &&
      other.kind == kind &&
      other.stateGroup == stateGroup &&
      other.assigneeMe == assigneeMe;

  @override
  int get hashCode => Object.hash(kind, stateGroup, assigneeMe);
}
