// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'progress_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiUser _$ApiUserFromJson(Map<String, dynamic> json) => ApiUser(
  id: json['id'] as String,
  name: json['name'] as String,
  avatarUrl: json['avatar_url'] as String?,
);

Map<String, dynamic> _$ApiUserToJson(ApiUser instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'avatar_url': instance.avatarUrl,
};

SyncHealth _$SyncHealthFromJson(Map<String, dynamic> json) => SyncHealth(
  status: $enumDecode(
    _$SyncStatusEnumMap,
    json['status'],
    unknownValue: SyncStatus.down,
  ),
  lastWebhookAt: json['last_webhook_at'] == null
      ? null
      : DateTime.parse(json['last_webhook_at'] as String),
  lastReconcileAt: json['last_reconcile_at'] == null
      ? null
      : DateTime.parse(json['last_reconcile_at'] as String),
  pendingEvents: (json['pending_events'] as num?)?.toInt(),
);

Map<String, dynamic> _$SyncHealthToJson(SyncHealth instance) =>
    <String, dynamic>{
      'status': _$SyncStatusEnumMap[instance.status]!,
      'last_webhook_at': instance.lastWebhookAt?.toIso8601String(),
      'last_reconcile_at': instance.lastReconcileAt?.toIso8601String(),
      'pending_events': instance.pendingEvents,
    };

const _$SyncStatusEnumMap = {
  SyncStatus.ok: 'ok',
  SyncStatus.lagging: 'lagging',
  SyncStatus.down: 'down',
};

ProgressItem _$ProgressItemFromJson(Map<String, dynamic> json) => ProgressItem(
  workItemId: json['work_item_id'] as String,
  title: json['title'] as String,
  plainSummary: json['plain_summary'] as String?,
  completedAt: json['completed_at'] == null
      ? null
      : DateTime.parse(json['completed_at'] as String),
);

Map<String, dynamic> _$ProgressItemToJson(ProgressItem instance) =>
    <String, dynamic>{
      'work_item_id': instance.workItemId,
      'title': instance.title,
      'plain_summary': instance.plainSummary,
      'completed_at': instance.completedAt?.toIso8601String(),
    };

CycleProgress _$CycleProgressFromJson(Map<String, dynamic> json) =>
    CycleProgress(
      done: (json['done'] as num).toInt(),
      total: (json['total'] as num).toInt(),
      name: json['name'] as String?,
      startDate: json['start_date'] == null
          ? null
          : DateTime.parse(json['start_date'] as String),
      endDate: json['end_date'] == null
          ? null
          : DateTime.parse(json['end_date'] as String),
      percent: (json['percent'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$CycleProgressToJson(CycleProgress instance) =>
    <String, dynamic>{
      'name': instance.name,
      'start_date': instance.startDate?.toIso8601String(),
      'end_date': instance.endDate?.toIso8601String(),
      'done': instance.done,
      'total': instance.total,
      'percent': instance.percent,
    };

KpiCounts _$KpiCountsFromJson(Map<String, dynamic> json) => KpiCounts(
  openBugs: (json['open_bugs'] as num?)?.toInt(),
  openTasks: (json['open_tasks'] as num?)?.toInt(),
  doneThisWeek: (json['done_this_week'] as num?)?.toInt(),
  overdue: (json['overdue'] as num?)?.toInt(),
  unassigned: (json['unassigned'] as num?)?.toInt(),
);

Map<String, dynamic> _$KpiCountsToJson(KpiCounts instance) => <String, dynamic>{
  'open_bugs': instance.openBugs,
  'open_tasks': instance.openTasks,
  'done_this_week': instance.doneThisWeek,
  'overdue': instance.overdue,
  'unassigned': instance.unassigned,
};

ProjectProgress _$ProjectProgressFromJson(Map<String, dynamic> json) =>
    ProjectProgress(
      projectId: json['project_id'] as String,
      done: (json['done'] as num).toInt(),
      total: (json['total'] as num).toInt(),
      kpis: KpiCounts.fromJson(json['kpis'] as Map<String, dynamic>),
      sync: SyncHealth.fromJson(json['sync'] as Map<String, dynamic>),
      percent: (json['percent'] as num?)?.toDouble(),
      newFeatures:
          (json['new_features'] as List<dynamic>?)
              ?.map((e) => ProgressItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      fixedBugs:
          (json['fixed_bugs'] as List<dynamic>?)
              ?.map((e) => ProgressItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      currentCycle: json['current_cycle'] == null
          ? null
          : CycleProgress.fromJson(
              json['current_cycle'] as Map<String, dynamic>,
            ),
      generatedAt: json['generated_at'] == null
          ? null
          : DateTime.parse(json['generated_at'] as String),
    );

Map<String, dynamic> _$ProjectProgressToJson(ProjectProgress instance) =>
    <String, dynamic>{
      'project_id': instance.projectId,
      'done': instance.done,
      'total': instance.total,
      'percent': instance.percent,
      'new_features': instance.newFeatures.map((e) => e.toJson()).toList(),
      'fixed_bugs': instance.fixedBugs.map((e) => e.toJson()).toList(),
      'current_cycle': instance.currentCycle?.toJson(),
      'kpis': instance.kpis.toJson(),
      'sync': instance.sync.toJson(),
      'generated_at': instance.generatedAt?.toIso8601String(),
    };

SpaceProgress _$SpaceProgressFromJson(Map<String, dynamic> json) =>
    SpaceProgress(
      spaceId: json['space_id'] as String,
      projects: (json['projects'] as List<dynamic>)
          .map((e) => ProjectProgress.fromJson(e as Map<String, dynamic>))
          .toList(),
      kpis: KpiCounts.fromJson(json['kpis'] as Map<String, dynamic>),
      sync: SyncHealth.fromJson(json['sync'] as Map<String, dynamic>),
      generatedAt: json['generated_at'] == null
          ? null
          : DateTime.parse(json['generated_at'] as String),
    );

Map<String, dynamic> _$SpaceProgressToJson(SpaceProgress instance) =>
    <String, dynamic>{
      'space_id': instance.spaceId,
      'projects': instance.projects.map((e) => e.toJson()).toList(),
      'kpis': instance.kpis.toJson(),
      'sync': instance.sync.toJson(),
      'generated_at': instance.generatedAt?.toIso8601String(),
    };

WorkItemBadge _$WorkItemBadgeFromJson(Map<String, dynamic> json) =>
    WorkItemBadge(
      id: json['id'] as String,
      stateGroup: $enumDecode(_$StateGroupEnumMap, json['state_group']),
      planeIssueId: json['plane_issue_id'] as String?,
      sequenceId: json['sequence_id'] as String?,
      stateName: json['state_name'] as String?,
      priority: $enumDecodeNullable(_$PriorityEnumMap, json['priority']),
    );

Map<String, dynamic> _$WorkItemBadgeToJson(WorkItemBadge instance) =>
    <String, dynamic>{
      'id': instance.id,
      'plane_issue_id': instance.planeIssueId,
      'sequence_id': instance.sequenceId,
      'state_group': _$StateGroupEnumMap[instance.stateGroup]!,
      'state_name': instance.stateName,
      'priority': _$PriorityEnumMap[instance.priority],
    };

const _$StateGroupEnumMap = {
  StateGroup.backlog: 'backlog',
  StateGroup.unstarted: 'unstarted',
  StateGroup.started: 'started',
  StateGroup.completed: 'completed',
  StateGroup.cancelled: 'cancelled',
};

const _$PriorityEnumMap = {
  Priority.urgent: 'urgent',
  Priority.high: 'high',
  Priority.medium: 'medium',
  Priority.low: 'low',
};

Checklist _$ChecklistFromJson(Map<String, dynamic> json) => Checklist(
  id: json['id'] as String,
  text: json['text'] as String,
  done: json['done'] as bool,
);

Map<String, dynamic> _$ChecklistToJson(Checklist instance) => <String, dynamic>{
  'id': instance.id,
  'text': instance.text,
  'done': instance.done,
};

WorkItemRef _$WorkItemRefFromJson(Map<String, dynamic> json) => WorkItemRef(
  id: json['id'] as String,
  title: json['title'] as String,
  stateGroup: $enumDecodeNullable(_$StateGroupEnumMap, json['state_group']),
);

Map<String, dynamic> _$WorkItemRefToJson(WorkItemRef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'state_group': _$StateGroupEnumMap[instance.stateGroup],
    };

WorkItemCycle _$WorkItemCycleFromJson(Map<String, dynamic> json) =>
    WorkItemCycle(id: json['id'] as String, name: json['name'] as String?);

Map<String, dynamic> _$WorkItemCycleToJson(WorkItemCycle instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

WorkItem _$WorkItemFromJson(Map<String, dynamic> json) => WorkItem(
  id: json['id'] as String,
  projectId: json['project_id'] as String,
  kind: $enumDecode(_$WorkItemKindEnumMap, json['kind']),
  title: json['title'] as String,
  stateGroup: $enumDecode(_$StateGroupEnumMap, json['state_group']),
  priority: $enumDecode(_$PriorityEnumMap, json['priority']),
  createdAt: DateTime.parse(json['created_at'] as String),
  liveStatus: $enumDecode(
    _$LiveStatusEnumMap,
    json['live_status'],
    unknownValue: LiveStatus.error,
  ),
  planeIssueId: json['plane_issue_id'] as String?,
  description: json['description'] as String?,
  reproSteps: json['repro_steps'] as String?,
  stateName: json['state_name'] as String?,
  assignee: json['assignee'] == null
      ? null
      : ApiUser.fromJson(json['assignee'] as Map<String, dynamic>),
  cycle: json['cycle'] == null
      ? null
      : WorkItemCycle.fromJson(json['cycle'] as Map<String, dynamic>),
  estimatePoints: (json['estimate_points'] as num?)?.toDouble(),
  dueDate: json['due_date'] == null
      ? null
      : DateTime.parse(json['due_date'] as String),
  labels:
      (json['labels'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      [],
  checklist:
      (json['checklist'] as List<dynamic>?)
          ?.map((e) => Checklist.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  attachments:
      (json['attachments'] as List<dynamic>?)
          ?.map((e) => Attachment.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  voice: json['voice'] == null
      ? null
      : VoiceNote.fromJson(json['voice'] as Map<String, dynamic>),
  blockedBy:
      (json['blocked_by'] as List<dynamic>?)
          ?.map((e) => WorkItemRef.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  blocks:
      (json['blocks'] as List<dynamic>?)
          ?.map((e) => WorkItemRef.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  sourceMessageId: json['source_message_id'] as String?,
  createdBy: json['created_by'] == null
      ? null
      : ApiUser.fromJson(json['created_by'] as Map<String, dynamic>),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
  syncedAt: json['synced_at'] == null
      ? null
      : DateTime.parse(json['synced_at'] as String),
  planeUrl: json['plane_url'] as String?,
);

Map<String, dynamic> _$WorkItemToJson(WorkItem instance) => <String, dynamic>{
  'id': instance.id,
  'project_id': instance.projectId,
  'plane_issue_id': instance.planeIssueId,
  'kind': _$WorkItemKindEnumMap[instance.kind]!,
  'title': instance.title,
  'description': instance.description,
  'repro_steps': instance.reproSteps,
  'state_group': _$StateGroupEnumMap[instance.stateGroup]!,
  'state_name': instance.stateName,
  'priority': _$PriorityEnumMap[instance.priority]!,
  'assignee': instance.assignee?.toJson(),
  'cycle': instance.cycle?.toJson(),
  'estimate_points': instance.estimatePoints,
  'due_date': instance.dueDate?.toIso8601String(),
  'labels': instance.labels,
  'checklist': instance.checklist.map((e) => e.toJson()).toList(),
  'attachments': instance.attachments.map((e) => e.toJson()).toList(),
  'voice': instance.voice?.toJson(),
  'blocked_by': instance.blockedBy.map((e) => e.toJson()).toList(),
  'blocks': instance.blocks.map((e) => e.toJson()).toList(),
  'source_message_id': instance.sourceMessageId,
  'created_by': instance.createdBy?.toJson(),
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
  'synced_at': instance.syncedAt?.toIso8601String(),
  'plane_url': instance.planeUrl,
  'live_status': _$LiveStatusEnumMap[instance.liveStatus]!,
};

const _$WorkItemKindEnumMap = {
  WorkItemKind.task: 'task',
  WorkItemKind.bug: 'bug',
};

const _$LiveStatusEnumMap = {
  LiveStatus.synced: 'synced',
  LiveStatus.syncing: 'syncing',
  LiveStatus.stale: 'stale',
  LiveStatus.localOnly: 'local_only',
  LiveStatus.error: 'error',
};

Comment _$CommentFromJson(Map<String, dynamic> json) => Comment(
  id: json['id'] as String,
  author: ApiUser.fromJson(json['author'] as Map<String, dynamic>),
  body: json['body'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  planeCommentId: json['plane_comment_id'] as String?,
  voice: json['voice'] == null
      ? null
      : VoiceNote.fromJson(json['voice'] as Map<String, dynamic>),
  attachments:
      (json['attachments'] as List<dynamic>?)
          ?.map((e) => Attachment.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  editedAt: json['edited_at'] == null
      ? null
      : DateTime.parse(json['edited_at'] as String),
);

Map<String, dynamic> _$CommentToJson(Comment instance) => <String, dynamic>{
  'id': instance.id,
  'plane_comment_id': instance.planeCommentId,
  'author': instance.author.toJson(),
  'body': instance.body,
  'voice': instance.voice?.toJson(),
  'attachments': instance.attachments.map((e) => e.toJson()).toList(),
  'created_at': instance.createdAt.toIso8601String(),
  'edited_at': instance.editedAt?.toIso8601String(),
};
