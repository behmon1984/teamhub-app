// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reports_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SyncHealth _$SyncHealthFromJson(Map<String, dynamic> json) => SyncHealth(
  status: $enumDecode(_$SyncStatusEnumMap, json['status']),
  lastWebhookAt: json['last_webhook_at'] == null
      ? null
      : DateTime.parse(json['last_webhook_at'] as String),
  lastReconcileAt: json['last_reconcile_at'] == null
      ? null
      : DateTime.parse(json['last_reconcile_at'] as String),
  pendingEvents: (json['pending_events'] as num).toInt(),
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

const _$StateGroupEnumMap = {
  StateGroup.backlog: 'backlog',
  StateGroup.unstarted: 'unstarted',
  StateGroup.started: 'started',
  StateGroup.completed: 'completed',
  StateGroup.cancelled: 'cancelled',
};

CycleProgress _$CycleProgressFromJson(Map<String, dynamic> json) =>
    CycleProgress(
      name: json['name'] as String?,
      startDate: json['start_date'] == null
          ? null
          : DateTime.parse(json['start_date'] as String),
      endDate: json['end_date'] == null
          ? null
          : DateTime.parse(json['end_date'] as String),
      done: (json['done'] as num).toInt(),
      total: (json['total'] as num).toInt(),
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

ProjectProgress _$ProjectProgressFromJson(Map<String, dynamic> json) =>
    ProjectProgress(
      projectId: json['project_id'] as String,
      done: (json['done'] as num).toInt(),
      total: (json['total'] as num).toInt(),
      percent: (json['percent'] as num?)?.toDouble(),
      newFeatures: (json['new_features'] as List<dynamic>?)
          ?.map((e) => ProgressItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      fixedBugs: (json['fixed_bugs'] as List<dynamic>?)
          ?.map((e) => ProgressItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      currentCycle: json['current_cycle'] == null
          ? null
          : CycleProgress.fromJson(
              json['current_cycle'] as Map<String, dynamic>,
            ),
      kpis: json['kpis'] == null
          ? null
          : KpiCounts.fromJson(json['kpis'] as Map<String, dynamic>),
      sync: json['sync'] == null
          ? null
          : SyncHealth.fromJson(json['sync'] as Map<String, dynamic>),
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
      'new_features': instance.newFeatures?.map((e) => e.toJson()).toList(),
      'fixed_bugs': instance.fixedBugs?.map((e) => e.toJson()).toList(),
      'current_cycle': instance.currentCycle?.toJson(),
      'kpis': instance.kpis?.toJson(),
      'sync': instance.sync?.toJson(),
      'generated_at': instance.generatedAt?.toIso8601String(),
    };

SpaceProgress _$SpaceProgressFromJson(Map<String, dynamic> json) =>
    SpaceProgress(
      spaceId: json['space_id'] as String,
      projects: (json['projects'] as List<dynamic>)
          .map((e) => ProjectProgress.fromJson(e as Map<String, dynamic>))
          .toList(),
      kpis: json['kpis'] == null
          ? null
          : KpiCounts.fromJson(json['kpis'] as Map<String, dynamic>),
      sync: json['sync'] == null
          ? null
          : SyncHealth.fromJson(json['sync'] as Map<String, dynamic>),
      generatedAt: json['generated_at'] == null
          ? null
          : DateTime.parse(json['generated_at'] as String),
    );

Map<String, dynamic> _$SpaceProgressToJson(SpaceProgress instance) =>
    <String, dynamic>{
      'space_id': instance.spaceId,
      'projects': instance.projects.map((e) => e.toJson()).toList(),
      'kpis': instance.kpis?.toJson(),
      'sync': instance.sync?.toJson(),
      'generated_at': instance.generatedAt?.toIso8601String(),
    };

DigestProject _$DigestProjectFromJson(Map<String, dynamic> json) =>
    DigestProject(
      project: Project.fromJson(json['project'] as Map<String, dynamic>),
      progress: ProjectProgress.fromJson(
        json['progress'] as Map<String, dynamic>,
      ),
      completed: (json['completed'] as List<dynamic>?)
          ?.map((e) => ProgressItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      opened: (json['opened'] as List<dynamic>?)
          ?.map((e) => WorkItemRef.fromJson(e as Map<String, dynamic>))
          .toList(),
      overdue: (json['overdue'] as List<dynamic>?)
          ?.map((e) => WorkItemRef.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$DigestProjectToJson(DigestProject instance) =>
    <String, dynamic>{
      'project': instance.project.toJson(),
      'progress': instance.progress.toJson(),
      'completed': instance.completed?.map((e) => e.toJson()).toList(),
      'opened': instance.opened?.map((e) => e.toJson()).toList(),
      'overdue': instance.overdue?.map((e) => e.toJson()).toList(),
    };

Digest _$DigestFromJson(Map<String, dynamic> json) => Digest(
  spaceId: json['space_id'] as String,
  weekOf: DateTime.parse(json['week_of'] as String),
  projects: (json['projects'] as List<dynamic>)
      .map((e) => DigestProject.fromJson(e as Map<String, dynamic>))
      .toList(),
  kpis: json['kpis'] == null
      ? null
      : KpiCounts.fromJson(json['kpis'] as Map<String, dynamic>),
  generatedAt: json['generated_at'] == null
      ? null
      : DateTime.parse(json['generated_at'] as String),
);

Map<String, dynamic> _$DigestToJson(Digest instance) => <String, dynamic>{
  'space_id': instance.spaceId,
  'week_of': instance.weekOf.toIso8601String(),
  'projects': instance.projects.map((e) => e.toJson()).toList(),
  'kpis': instance.kpis?.toJson(),
  'generated_at': instance.generatedAt?.toIso8601String(),
};

Event _$EventFromJson(Map<String, dynamic> json) => Event(
  id: json['id'] as String,
  source: json['source'] as String,
  type: json['type'] as String,
  summary: json['summary'] as String?,
  payload: json['payload'] as Map<String, dynamic>?,
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$EventToJson(Event instance) => <String, dynamic>{
  'id': instance.id,
  'source': instance.source,
  'type': instance.type,
  'summary': instance.summary,
  'payload': instance.payload,
  'created_at': instance.createdAt.toIso8601String(),
};
