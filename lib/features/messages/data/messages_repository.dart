import '../../../api/api_client.dart';
import '../../../api/endpoints.dart';
import '../../../api/pagination.dart';
import 'models.dart';

/// Channels and messages. Every failure is an `ApiException`.
///
/// The contract's `listMessages` takes `cursor`, `limit`, `since` and
/// `parent_id` only (there is no `before` / `after`): the default order is
/// newest first and `cursor` walks towards older messages; with `since` the
/// result is ascending and includes edits and tombstones.
class MessagesRepository {
  MessagesRepository(this._api, {this.pageSize = 30});

  final ApiClient _api;

  /// `limit` sent with every list call (contract: 1..100, default 30).
  final int pageSize;

  /// All channels of [spaceId] (general + per project) with unread counts.
  Future<List<Channel>> listChannels(String spaceId) {
    return fetchAllPages<Channel>((cursor) async {
      return _api.sendFor(
        Endpoints.spaceChannels,
        (json) => CursorPage.fromJson(json, Channel.fromJson),
        pathParams: {'space_id': spaceId},
        query: <String, dynamic>{'limit': 100, 'cursor': ?cursor},
      );
    });
  }

  /// One page of messages, newest first. [parentId] lists a thread's replies.
  Future<CursorPage<Message>> listMessages(
    String channelId, {
    String? cursor,
    String? parentId,
    int? limit,
  }) {
    return _api.sendFor(
      Endpoints.listMessages,
      (json) => CursorPage.fromJson(json, Message.fromJson),
      pathParams: {'channel_id': channelId},
      query: <String, dynamic>{
        'limit': limit ?? pageSize,
        'cursor': ?cursor,
        'parent_id': ?parentId,
      },
    );
  }

  /// Everything created / edited / deleted after [since], ascending
  /// (polling fallback and realtime resync).
  Future<List<Message>> listMessagesSince(
    String channelId,
    DateTime since, {
    String? parentId,
  }) {
    return fetchAllPages<Message>((cursor) async {
      return _api.sendFor(
        Endpoints.listMessages,
        (json) => CursorPage.fromJson(json, Message.fromJson),
        pathParams: {'channel_id': channelId},
        query: <String, dynamic>{
          'limit': 100,
          'since': since.toUtc().toIso8601String(),
          'cursor': ?cursor,
          'parent_id': ?parentId,
        },
      );
    }, maxPages: 10);
  }

  Future<Message> postMessage(String channelId, MessageCreate body) =>
      _api.sendFor(
        Endpoints.postMessage,
        Message.fromJson,
        pathParams: {'channel_id': channelId},
        data: body.toJson(),
      );

  /// Edit own message.
  Future<Message> editMessage(String messageId, MessageEdit body) =>
      _api.sendFor(
        Endpoints.editMessage,
        Message.fromJson,
        pathParams: {'message_id': messageId},
        data: body.toJson(),
      );

  /// Delete own message (204).
  Future<void> deleteMessage(String messageId) async {
    await _api.send(
      Endpoints.deleteMessage,
      pathParams: {'message_id': messageId},
    );
  }

  Future<ReadState> markRead(String channelId, String lastReadMessageId) =>
      _api.sendFor(
        Endpoints.markChannelRead,
        ReadState.fromJson,
        pathParams: {'channel_id': channelId},
        data: ReadMarker(lastReadMessageId: lastReadMessageId).toJson(),
      );

  /// Converts a message to a task / bug.
  Future<WorkItemRef> createWorkItem(
    String messageId,
    WorkItemFromMessage body,
  ) => _api.sendFor(
    Endpoints.messageToWorkItem,
    WorkItemRef.fromJson,
    pathParams: {'message_id': messageId},
    data: body.toJson(),
  );
}
