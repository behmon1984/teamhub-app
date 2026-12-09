// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Space _$SpaceFromJson(Map<String, dynamic> json) => Space(
  id: json['id'] as String,
  name: json['name'] as String,
  myRole: $enumDecode(_$RoleEnumMap, json['my_role']),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$SpaceToJson(Space instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'my_role': _$RoleEnumMap[instance.myRole]!,
  'created_at': instance.createdAt?.toIso8601String(),
};

const _$RoleEnumMap = {
  Role.admin: 'admin',
  Role.member: 'member',
  Role.viewer: 'viewer',
};

Project _$ProjectFromJson(Map<String, dynamic> json) => Project(
  id: json['id'] as String,
  spaceId: json['space_id'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  hidden: json['hidden'] as bool?,
  planeProjectId: json['plane_project_id'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$ProjectToJson(Project instance) => <String, dynamic>{
  'id': instance.id,
  'space_id': instance.spaceId,
  'name': instance.name,
  'description': instance.description,
  'hidden': instance.hidden,
  'plane_project_id': instance.planeProjectId,
  'created_at': instance.createdAt?.toIso8601String(),
};

Member _$MemberFromJson(Map<String, dynamic> json) => Member(
  userId: json['user_id'] as String,
  name: json['name'] as String,
  phone: json['phone'] as String?,
  email: json['email'] as String?,
  role: $enumDecode(_$RoleEnumMap, json['role']),
  planeMemberId: json['plane_member_id'] as String?,
  joinedAt: json['joined_at'] == null
      ? null
      : DateTime.parse(json['joined_at'] as String),
);

Map<String, dynamic> _$MemberToJson(Member instance) => <String, dynamic>{
  'user_id': instance.userId,
  'name': instance.name,
  'phone': instance.phone,
  'email': instance.email,
  'role': _$RoleEnumMap[instance.role]!,
  'plane_member_id': instance.planeMemberId,
  'joined_at': instance.joinedAt?.toIso8601String(),
};

ChannelUnread _$ChannelUnreadFromJson(Map<String, dynamic> json) =>
    ChannelUnread(
      channelId: json['channel_id'] as String,
      unreadCount: (json['unread_count'] as num).toInt(),
      mentionCount: (json['mention_count'] as num?)?.toInt(),
    );

Map<String, dynamic> _$ChannelUnreadToJson(ChannelUnread instance) =>
    <String, dynamic>{
      'channel_id': instance.channelId,
      'unread_count': instance.unreadCount,
      'mention_count': instance.mentionCount,
    };

UnreadCounts _$UnreadCountsFromJson(Map<String, dynamic> json) => UnreadCounts(
  total: (json['total'] as num).toInt(),
  channels: (json['channels'] as List<dynamic>)
      .map((e) => ChannelUnread.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$UnreadCountsToJson(UnreadCounts instance) =>
    <String, dynamic>{
      'total': instance.total,
      'channels': instance.channels.map((e) => e.toJson()).toList(),
    };
