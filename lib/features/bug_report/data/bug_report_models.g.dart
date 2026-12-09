// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bug_report_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BugReportCreate _$BugReportCreateFromJson(Map<String, dynamic> json) =>
    BugReportCreate(
      title: json['title'] as String,
      kind: $enumDecodeNullable(_$BugKindEnumMap, json['kind']) ?? BugKind.bug,
      description: json['description'] as String?,
      reproSteps: json['repro_steps'] as String?,
      priority:
          $enumDecodeNullable(_$PriorityEnumMap, json['priority']) ??
          Priority.medium,
      assigneeId: json['assignee_id'] as String?,
      attachmentIds:
          (json['attachment_ids'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      voiceId: json['voice_id'] as String?,
      createInPlane: json['create_in_plane'] as bool? ?? true,
      emailAssignee: json['email_assignee'] as bool? ?? false,
      blockedByIds:
          (json['blocked_by_ids'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$BugReportCreateToJson(BugReportCreate instance) =>
    <String, dynamic>{
      'kind': _$BugKindEnumMap[instance.kind]!,
      'title': instance.title,
      'description': ?instance.description,
      'repro_steps': ?instance.reproSteps,
      'priority': _$PriorityEnumMap[instance.priority]!,
      'assignee_id': ?instance.assigneeId,
      'attachment_ids': instance.attachmentIds,
      'voice_id': ?instance.voiceId,
      'create_in_plane': instance.createInPlane,
      'email_assignee': instance.emailAssignee,
      'blocked_by_ids': instance.blockedByIds,
    };

const _$BugKindEnumMap = {BugKind.task: 'task', BugKind.bug: 'bug'};

const _$PriorityEnumMap = {
  Priority.urgent: 'urgent',
  Priority.high: 'high',
  Priority.medium: 'medium',
  Priority.low: 'low',
};

CreatedWorkItem _$CreatedWorkItemFromJson(Map<String, dynamic> json) =>
    CreatedWorkItem(
      id: json['id'] as String,
      projectId: json['project_id'] as String,
      kind: $enumDecode(_$BugKindEnumMap, json['kind']),
      title: json['title'] as String,
      stateName: json['state_name'] as String?,
      planeUrl: json['plane_url'] as String?,
    );

Map<String, dynamic> _$CreatedWorkItemToJson(CreatedWorkItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'project_id': instance.projectId,
      'kind': _$BugKindEnumMap[instance.kind]!,
      'title': instance.title,
      'state_name': instance.stateName,
      'plane_url': instance.planeUrl,
    };
