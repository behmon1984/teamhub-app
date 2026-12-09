// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notes_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Note _$NoteFromJson(Map<String, dynamic> json) => Note(
  id: json['id'] as String,
  body: json['body'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  title: json['title'] as String?,
  voice: json['voice'] == null
      ? null
      : VoiceNote.fromJson(json['voice'] as Map<String, dynamic>),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$NoteToJson(Note instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'body': instance.body,
  'voice': instance.voice,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};

NoteWrite _$NoteWriteFromJson(Map<String, dynamic> json) => NoteWrite(
  title: json['title'] as String?,
  body: json['body'] as String?,
  voiceId: json['voice_id'] as String?,
);

Map<String, dynamic> _$NoteWriteToJson(NoteWrite instance) => <String, dynamic>{
  'title': ?instance.title,
  'body': ?instance.body,
  'voice_id': ?instance.voiceId,
};

NoteToWorkItem _$NoteToWorkItemFromJson(Map<String, dynamic> json) =>
    NoteToWorkItem(
      projectId: json['project_id'] as String,
      kind: $enumDecode(_$NoteWorkItemKindEnumMap, json['kind']),
      assigneeId: json['assignee_id'] as String?,
      createInPlane: json['create_in_plane'] as bool?,
    );

Map<String, dynamic> _$NoteToWorkItemToJson(NoteToWorkItem instance) =>
    <String, dynamic>{
      'project_id': instance.projectId,
      'kind': _$NoteWorkItemKindEnumMap[instance.kind]!,
      'assignee_id': ?instance.assigneeId,
      'create_in_plane': ?instance.createInPlane,
    };

const _$NoteWorkItemKindEnumMap = {
  NoteWorkItemKind.task: 'task',
  NoteWorkItemKind.bug: 'bug',
};

WorkItemRef _$WorkItemRefFromJson(Map<String, dynamic> json) => WorkItemRef(
  id: json['id'] as String,
  title: json['title'] as String,
  kind: $enumDecodeNullable(_$NoteWorkItemKindEnumMap, json['kind']),
  stateGroup: json['state_group'] as String?,
);

Map<String, dynamic> _$WorkItemRefToJson(WorkItemRef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'kind': _$NoteWorkItemKindEnumMap[instance.kind],
      'state_group': instance.stateGroup,
    };

Todo _$TodoFromJson(Map<String, dynamic> json) => Todo(
  id: json['id'] as String,
  text: json['text'] as String,
  date: json['date'] as String,
  done: json['done'] as bool,
  voice: json['voice'] == null
      ? null
      : VoiceNote.fromJson(json['voice'] as Map<String, dynamic>),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$TodoToJson(Todo instance) => <String, dynamic>{
  'id': instance.id,
  'text': instance.text,
  'date': instance.date,
  'done': instance.done,
  'voice': instance.voice,
  'created_at': instance.createdAt?.toIso8601String(),
};

TodoWrite _$TodoWriteFromJson(Map<String, dynamic> json) => TodoWrite(
  text: json['text'] as String?,
  date: json['date'] as String?,
  done: json['done'] as bool?,
  voiceId: json['voice_id'] as String?,
);

Map<String, dynamic> _$TodoWriteToJson(TodoWrite instance) => <String, dynamic>{
  'text': ?instance.text,
  'date': ?instance.date,
  'done': ?instance.done,
  'voice_id': ?instance.voiceId,
};
