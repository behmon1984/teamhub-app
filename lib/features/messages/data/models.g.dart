// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Channel _$ChannelFromJson(Map<String, dynamic> json) => Channel(
  id: json['id'] as String,
  spaceId: json['space_id'] as String,
  projectId: json['project_id'] as String?,
  kind: $enumDecode(_$ChannelKindEnumMap, json['kind']),
  name: json['name'] as String,
  unreadCount: (json['unread_count'] as num).toInt(),
  lastMessageAt: json['last_message_at'] == null
      ? null
      : DateTime.parse(json['last_message_at'] as String),
);

Map<String, dynamic> _$ChannelToJson(Channel instance) => <String, dynamic>{
  'id': instance.id,
  'space_id': instance.spaceId,
  'project_id': instance.projectId,
  'kind': _$ChannelKindEnumMap[instance.kind]!,
  'name': instance.name,
  'unread_count': instance.unreadCount,
  'last_message_at': instance.lastMessageAt?.toIso8601String(),
};

const _$ChannelKindEnumMap = {
  ChannelKind.general: 'general',
  ChannelKind.project: 'project',
};

MessageUser _$MessageUserFromJson(Map<String, dynamic> json) => MessageUser(
  id: json['id'] as String,
  name: json['name'] as String,
  avatarUrl: json['avatar_url'] as String?,
);

Map<String, dynamic> _$MessageUserToJson(MessageUser instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'avatar_url': instance.avatarUrl,
    };

Mention _$MentionFromJson(Map<String, dynamic> json) => Mention(
  userId: json['user_id'] as String,
  offset: (json['offset'] as num?)?.toInt(),
  length: (json['length'] as num?)?.toInt(),
);

Map<String, dynamic> _$MentionToJson(Mention instance) => <String, dynamic>{
  'user_id': instance.userId,
  'offset': ?instance.offset,
  'length': ?instance.length,
};

WorkItemBadge _$WorkItemBadgeFromJson(Map<String, dynamic> json) =>
    WorkItemBadge(
      id: json['id'] as String,
      planeIssueId: json['plane_issue_id'] as String?,
      sequenceId: json['sequence_id'] as String?,
      stateGroup: $enumDecode(_$MessageStateGroupEnumMap, json['state_group']),
      stateName: json['state_name'] as String?,
      priority: $enumDecodeNullable(_$MessagePriorityEnumMap, json['priority']),
    );

Map<String, dynamic> _$WorkItemBadgeToJson(WorkItemBadge instance) =>
    <String, dynamic>{
      'id': instance.id,
      'plane_issue_id': instance.planeIssueId,
      'sequence_id': instance.sequenceId,
      'state_group': _$MessageStateGroupEnumMap[instance.stateGroup]!,
      'state_name': instance.stateName,
      'priority': _$MessagePriorityEnumMap[instance.priority],
    };

const _$MessageStateGroupEnumMap = {
  MessageStateGroup.backlog: 'backlog',
  MessageStateGroup.unstarted: 'unstarted',
  MessageStateGroup.started: 'started',
  MessageStateGroup.completed: 'completed',
  MessageStateGroup.cancelled: 'cancelled',
};

const _$MessagePriorityEnumMap = {
  MessagePriority.urgent: 'urgent',
  MessagePriority.high: 'high',
  MessagePriority.medium: 'medium',
  MessagePriority.low: 'low',
};

Message _$MessageFromJson(Map<String, dynamic> json) => Message(
  id: json['id'] as String,
  channelId: json['channel_id'] as String,
  parentId: json['parent_id'] as String?,
  author: MessageUser.fromJson(json['author'] as Map<String, dynamic>),
  kind: $enumDecode(_$MessageKindEnumMap, json['kind']),
  body: json['body'] as String,
  mentions:
      (json['mentions'] as List<dynamic>?)
          ?.map((e) => Mention.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  attachments:
      (json['attachments'] as List<dynamic>?)
          ?.map((e) => Attachment.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  voice: json['voice'] == null
      ? null
      : VoiceNote.fromJson(json['voice'] as Map<String, dynamic>),
  workItem: json['work_item'] == null
      ? null
      : WorkItemBadge.fromJson(json['work_item'] as Map<String, dynamic>),
  replyCount: (json['reply_count'] as num?)?.toInt() ?? 0,
  createdAt: DateTime.parse(json['created_at'] as String),
  editedAt: json['edited_at'] == null
      ? null
      : DateTime.parse(json['edited_at'] as String),
  deleted: json['deleted'] as bool? ?? false,
);

Map<String, dynamic> _$MessageToJson(Message instance) => <String, dynamic>{
  'id': instance.id,
  'channel_id': instance.channelId,
  'parent_id': instance.parentId,
  'author': instance.author.toJson(),
  'kind': _$MessageKindEnumMap[instance.kind]!,
  'body': instance.body,
  'mentions': instance.mentions.map((e) => e.toJson()).toList(),
  'attachments': instance.attachments.map((e) => e.toJson()).toList(),
  'voice': instance.voice?.toJson(),
  'work_item': instance.workItem?.toJson(),
  'reply_count': instance.replyCount,
  'created_at': instance.createdAt.toIso8601String(),
  'edited_at': instance.editedAt?.toIso8601String(),
  'deleted': instance.deleted,
};

const _$MessageKindEnumMap = {
  MessageKind.chat: 'chat',
  MessageKind.task: 'task',
  MessageKind.bug: 'bug',
};

MessageCreate _$MessageCreateFromJson(Map<String, dynamic> json) =>
    MessageCreate(
      kind:
          $enumDecodeNullable(_$MessageKindEnumMap, json['kind']) ??
          MessageKind.chat,
      body: json['body'] as String?,
      parentId: json['parent_id'] as String?,
      attachmentIds: (json['attachment_ids'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      voiceId: json['voice_id'] as String?,
      mentions: (json['mentions'] as List<dynamic>?)
          ?.map((e) => Mention.fromJson(e as Map<String, dynamic>))
          .toList(),
      clientId: json['client_id'] as String?,
    );

Map<String, dynamic> _$MessageCreateToJson(MessageCreate instance) =>
    <String, dynamic>{
      'kind': _$MessageKindEnumMap[instance.kind]!,
      'body': ?instance.body,
      'parent_id': ?instance.parentId,
      'attachment_ids': ?instance.attachmentIds,
      'voice_id': ?instance.voiceId,
      'mentions': ?instance.mentions?.map((e) => e.toJson()).toList(),
      'client_id': ?instance.clientId,
    };

MessageEdit _$MessageEditFromJson(Map<String, dynamic> json) => MessageEdit(
  body: json['body'] as String,
  mentions: (json['mentions'] as List<dynamic>?)
      ?.map((e) => Mention.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$MessageEditToJson(MessageEdit instance) =>
    <String, dynamic>{
      'body': instance.body,
      'mentions': ?instance.mentions?.map((e) => e.toJson()).toList(),
    };

ReadMarker _$ReadMarkerFromJson(Map<String, dynamic> json) =>
    ReadMarker(lastReadMessageId: json['last_read_message_id'] as String);

Map<String, dynamic> _$ReadMarkerToJson(ReadMarker instance) =>
    <String, dynamic>{'last_read_message_id': instance.lastReadMessageId};

ReadState _$ReadStateFromJson(Map<String, dynamic> json) => ReadState(
  channelId: json['channel_id'] as String,
  lastReadMessageId: json['last_read_message_id'] as String?,
  unreadCount: (json['unread_count'] as num).toInt(),
);

Map<String, dynamic> _$ReadStateToJson(ReadState instance) => <String, dynamic>{
  'channel_id': instance.channelId,
  'last_read_message_id': instance.lastReadMessageId,
  'unread_count': instance.unreadCount,
};

WorkItemFromMessage _$WorkItemFromMessageFromJson(Map<String, dynamic> json) =>
    WorkItemFromMessage(
      kind: $enumDecode(_$WorkItemKindEnumMap, json['kind']),
      title: json['title'] as String?,
      assigneeId: json['assignee_id'] as String?,
      priority: $enumDecodeNullable(_$MessagePriorityEnumMap, json['priority']),
      createInPlane: json['create_in_plane'] as bool?,
      emailAssignee: json['email_assignee'] as bool?,
    );

Map<String, dynamic> _$WorkItemFromMessageToJson(
  WorkItemFromMessage instance,
) => <String, dynamic>{
  'kind': _$WorkItemKindEnumMap[instance.kind]!,
  'title': ?instance.title,
  'assignee_id': ?instance.assigneeId,
  'priority': ?_$MessagePriorityEnumMap[instance.priority],
  'create_in_plane': ?instance.createInPlane,
  'email_assignee': ?instance.emailAssignee,
};

const _$WorkItemKindEnumMap = {
  WorkItemKind.task: 'task',
  WorkItemKind.bug: 'bug',
};

WorkItemRef _$WorkItemRefFromJson(Map<String, dynamic> json) => WorkItemRef(
  id: json['id'] as String,
  title: json['title'] as String,
  stateGroup: $enumDecode(_$MessageStateGroupEnumMap, json['state_group']),
);

Map<String, dynamic> _$WorkItemRefToJson(WorkItemRef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'state_group': _$MessageStateGroupEnumMap[instance.stateGroup]!,
    };
