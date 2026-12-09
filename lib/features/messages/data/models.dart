// Wire models of the messaging part of the contract (`Channel`, `Message`,
// `Mention`, `ReadState`, `WorkItemBadge`, ...). Field names are exactly the
// contract's. `Attachment` and `VoiceNote` come from the media feature (F6).
import 'package:json_annotation/json_annotation.dart';

import '../../media/data/media_models.dart';

part 'models.g.dart';

/// `components.schemas.MessageKind`.
@JsonEnum()
enum MessageKind { chat, task, bug }

/// Subset of `MessageKind` that `WorkItemFromMessage.kind` accepts.
@JsonEnum()
enum WorkItemKind { task, bug }

/// `components.schemas.StateGroup`.
@JsonEnum()
enum MessageStateGroup { backlog, unstarted, started, completed, cancelled }

/// `components.schemas.Priority`.
@JsonEnum()
enum MessagePriority { urgent, high, medium, low }

/// `Channel.kind`.
@JsonEnum()
enum ChannelKind { general, project }

/// `components.schemas.Channel` (listChannels).
@JsonSerializable(fieldRename: FieldRename.snake)
class Channel {
  const Channel({
    required this.id,
    required this.spaceId,
    this.projectId,
    required this.kind,
    required this.name,
    required this.unreadCount,
    this.lastMessageAt,
  });

  factory Channel.fromJson(Map<String, dynamic> json) =>
      _$ChannelFromJson(json);

  final String id;
  final String spaceId;
  final String? projectId;
  final ChannelKind kind;
  final String name;
  final int unreadCount;
  final DateTime? lastMessageAt;

  Map<String, dynamic> toJson() => _$ChannelToJson(this);
}

/// `components.schemas.User`.
@JsonSerializable(fieldRename: FieldRename.snake)
class MessageUser {
  const MessageUser({required this.id, required this.name, this.avatarUrl});

  factory MessageUser.fromJson(Map<String, dynamic> json) =>
      _$MessageUserFromJson(json);

  final String id;
  final String name;
  final String? avatarUrl;

  Map<String, dynamic> toJson() => _$MessageUserToJson(this);
}

/// `components.schemas.Mention`: [offset]/[length] address the `@name` text
/// inside `body` in Unicode code points.
@JsonSerializable(fieldRename: FieldRename.snake, includeIfNull: false)
class Mention {
  const Mention({required this.userId, this.offset, this.length});

  factory Mention.fromJson(Map<String, dynamic> json) =>
      _$MentionFromJson(json);

  final String userId;
  final int? offset;
  final int? length;

  Map<String, dynamic> toJson() => _$MentionToJson(this);
}

/// `components.schemas.WorkItemBadge`.
@JsonSerializable(fieldRename: FieldRename.snake)
class WorkItemBadge {
  const WorkItemBadge({
    required this.id,
    this.planeIssueId,
    this.sequenceId,
    required this.stateGroup,
    this.stateName,
    this.priority,
  });

  factory WorkItemBadge.fromJson(Map<String, dynamic> json) =>
      _$WorkItemBadgeFromJson(json);

  final String id;
  final String? planeIssueId;
  final String? sequenceId;
  final MessageStateGroup stateGroup;
  final String? stateName;
  final MessagePriority? priority;

  Map<String, dynamic> toJson() => _$WorkItemBadgeToJson(this);
}

/// `components.schemas.Message`.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class Message {
  const Message({
    required this.id,
    required this.channelId,
    this.parentId,
    required this.author,
    required this.kind,
    required this.body,
    this.mentions = const [],
    this.attachments = const [],
    this.voice,
    this.workItem,
    this.replyCount = 0,
    required this.createdAt,
    this.editedAt,
    this.deleted = false,
  });

  factory Message.fromJson(Map<String, dynamic> json) =>
      _$MessageFromJson(json);

  final String id;
  final String channelId;
  final String? parentId;
  final MessageUser author;
  final MessageKind kind;
  final String body;
  final List<Mention> mentions;
  final List<Attachment> attachments;
  final VoiceNote? voice;
  final WorkItemBadge? workItem;
  final int replyCount;
  final DateTime createdAt;
  final DateTime? editedAt;
  final bool deleted;

  bool get isEdited => editedAt != null && !deleted;

  Message copyWith({
    String? body,
    List<Mention>? mentions,
    VoiceNote? voice,
    WorkItemBadge? workItem,
    int? replyCount,
    DateTime? editedAt,
    bool? deleted,
  }) => Message(
    id: id,
    channelId: channelId,
    parentId: parentId,
    author: author,
    kind: kind,
    body: body ?? this.body,
    mentions: mentions ?? this.mentions,
    attachments: attachments,
    voice: voice ?? this.voice,
    workItem: workItem ?? this.workItem,
    replyCount: replyCount ?? this.replyCount,
    createdAt: createdAt,
    editedAt: editedAt ?? this.editedAt,
    deleted: deleted ?? this.deleted,
  );

  Map<String, dynamic> toJson() => _$MessageToJson(this);
}

/// `components.schemas.MessageCreate`. At least one of [body],
/// [attachmentIds] or [voiceId] is required.
@JsonSerializable(
  fieldRename: FieldRename.snake,
  includeIfNull: false,
  explicitToJson: true,
)
class MessageCreate {
  const MessageCreate({
    this.kind = MessageKind.chat,
    this.body,
    this.parentId,
    this.attachmentIds,
    this.voiceId,
    this.mentions,
    this.clientId,
  });

  factory MessageCreate.fromJson(Map<String, dynamic> json) =>
      _$MessageCreateFromJson(json);

  final MessageKind kind;
  final String? body;
  final String? parentId;
  final List<String>? attachmentIds;
  final String? voiceId;
  final List<Mention>? mentions;

  /// Idempotency key: a repeat returns the original message.
  final String? clientId;

  Map<String, dynamic> toJson() => _$MessageCreateToJson(this);
}

/// `components.schemas.MessageEdit`.
@JsonSerializable(
  fieldRename: FieldRename.snake,
  includeIfNull: false,
  explicitToJson: true,
)
class MessageEdit {
  const MessageEdit({required this.body, this.mentions});

  factory MessageEdit.fromJson(Map<String, dynamic> json) =>
      _$MessageEditFromJson(json);

  final String body;
  final List<Mention>? mentions;

  Map<String, dynamic> toJson() => _$MessageEditToJson(this);
}

/// `components.schemas.ReadMarker`.
@JsonSerializable(fieldRename: FieldRename.snake)
class ReadMarker {
  const ReadMarker({required this.lastReadMessageId});

  factory ReadMarker.fromJson(Map<String, dynamic> json) =>
      _$ReadMarkerFromJson(json);

  final String lastReadMessageId;

  Map<String, dynamic> toJson() => _$ReadMarkerToJson(this);
}

/// `components.schemas.ReadState`.
@JsonSerializable(fieldRename: FieldRename.snake)
class ReadState {
  const ReadState({
    required this.channelId,
    this.lastReadMessageId,
    required this.unreadCount,
  });

  factory ReadState.fromJson(Map<String, dynamic> json) =>
      _$ReadStateFromJson(json);

  final String channelId;
  final String? lastReadMessageId;
  final int unreadCount;

  Map<String, dynamic> toJson() => _$ReadStateToJson(this);
}

/// `components.schemas.WorkItemFromMessage`.
@JsonSerializable(fieldRename: FieldRename.snake, includeIfNull: false)
class WorkItemFromMessage {
  const WorkItemFromMessage({
    required this.kind,
    this.title,
    this.assigneeId,
    this.priority,
    this.createInPlane,
    this.emailAssignee,
  });

  factory WorkItemFromMessage.fromJson(Map<String, dynamic> json) =>
      _$WorkItemFromMessageFromJson(json);

  final WorkItemKind kind;
  final String? title;
  final String? assigneeId;
  final MessagePriority? priority;
  final bool? createInPlane;
  final bool? emailAssignee;

  Map<String, dynamic> toJson() => _$WorkItemFromMessageToJson(this);
}

/// The part of `components.schemas.WorkItem` (response of
/// `POST /v1/messages/{id}/work-item`) this feature needs: enough to build a
/// reference and navigate to the item. The task text calls it WorkItemRef, but
/// the contract returns the full `WorkItem`.
@JsonSerializable(fieldRename: FieldRename.snake)
class WorkItemRef {
  const WorkItemRef({
    required this.id,
    required this.title,
    required this.stateGroup,
  });

  factory WorkItemRef.fromJson(Map<String, dynamic> json) =>
      _$WorkItemRefFromJson(json);

  final String id;
  final String title;
  final MessageStateGroup stateGroup;

  Map<String, dynamic> toJson() => _$WorkItemRefToJson(this);
}
