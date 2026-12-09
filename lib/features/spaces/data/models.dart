// Wire models for spaces, projects, members and unread counts. Field names
// are exactly the contract's (snake_case on the wire).
import 'package:json_annotation/json_annotation.dart';

part 'models.g.dart';

/// `components.schemas.Role`.
@JsonEnum()
enum Role { admin, member, viewer }

/// `components.schemas.Space` (listSpaces / getSpace).
@JsonSerializable(fieldRename: FieldRename.snake)
class Space {
  const Space({
    required this.id,
    required this.name,
    required this.myRole,
    this.createdAt,
  });

  factory Space.fromJson(Map<String, dynamic> json) => _$SpaceFromJson(json);

  final String id;
  final String name;
  final Role myRole;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => _$SpaceToJson(this);
}

/// `components.schemas.Project`.
@JsonSerializable(fieldRename: FieldRename.snake)
class Project {
  const Project({
    required this.id,
    required this.spaceId,
    required this.name,
    this.description,
    this.hidden,
    this.planeProjectId,
    this.createdAt,
  });

  factory Project.fromJson(Map<String, dynamic> json) =>
      _$ProjectFromJson(json);

  final String id;
  final String spaceId;
  final String name;
  final String? description;
  final bool? hidden;

  /// Present only for superadmin.
  final String? planeProjectId;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => _$ProjectToJson(this);
}

/// `components.schemas.Member` (space and project members).
@JsonSerializable(fieldRename: FieldRename.snake)
class Member {
  const Member({
    required this.userId,
    required this.name,
    this.phone,
    this.email,
    required this.role,
    this.planeMemberId,
    this.joinedAt,
  });

  factory Member.fromJson(Map<String, dynamic> json) => _$MemberFromJson(json);

  final String userId;
  final String name;

  /// Only visible to space admins and superadmin.
  final String? phone;

  /// Only returned by the `/v1/admin` member operations.
  final String? email;
  final Role role;
  final String? planeMemberId;
  final DateTime? joinedAt;

  Map<String, dynamic> toJson() => _$MemberToJson(this);
}

/// One entry of `UnreadCounts.channels`.
@JsonSerializable(fieldRename: FieldRename.snake)
class ChannelUnread {
  const ChannelUnread({
    required this.channelId,
    required this.unreadCount,
    this.mentionCount,
  });

  factory ChannelUnread.fromJson(Map<String, dynamic> json) =>
      _$ChannelUnreadFromJson(json);

  final String channelId;
  final int unreadCount;
  final int? mentionCount;

  Map<String, dynamic> toJson() => _$ChannelUnreadToJson(this);
}

/// `components.schemas.UnreadCounts` (GET /v1/unread).
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class UnreadCounts {
  const UnreadCounts({required this.total, required this.channels});

  factory UnreadCounts.fromJson(Map<String, dynamic> json) =>
      _$UnreadCountsFromJson(json);

  static const empty = UnreadCounts(total: 0, channels: []);

  final int total;
  final List<ChannelUnread> channels;

  /// Unread messages in [channelId] (0 when not listed).
  int unreadIn(String channelId) {
    for (final c in channels) {
      if (c.channelId == channelId) return c.unreadCount;
    }
    return 0;
  }

  Map<String, dynamic> toJson() => _$UnreadCountsToJson(this);
}
