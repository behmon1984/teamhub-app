import '../../../api/api_client.dart';
import '../../../api/endpoints.dart';
import '../../../api/pagination.dart';
import 'notifications_models.dart';

/// Notification centre, preferences and Web Push registration. Every failure
/// is an `ApiException`.
class NotificationsRepository {
  NotificationsRepository(this._api);

  final ApiClient _api;

  Future<CursorPage<AppNotification>> listPage({
    String? cursor,
    int limit = 30,
    bool? unreadOnly,
  }) {
    return _api.sendFor(
      Endpoints.notifications,
      (json) => CursorPage.fromJson(json, AppNotification.fromJson),
      query: <String, dynamic>{
        'limit': limit,
        'cursor': ?cursor,
        'unread_only': ?unreadOnly,
      },
    );
  }

  Future<int> unreadCount() => _api.sendFor(
    Endpoints.notificationsUnreadCount,
    (json) => (json['count'] as num?)?.toInt() ?? 0,
  );

  Future<void> markRead(String id) async {
    await _api.send(
      Endpoints.notificationRead,
      pathParams: {'notification_id': id},
    );
  }

  Future<void> markAllRead() async {
    await _api.send(Endpoints.notificationsReadAll);
  }

  Future<NotificationPrefs> getPrefs() =>
      _api.sendFor(Endpoints.notificationPrefs, NotificationPrefs.fromJson);

  Future<NotificationPrefs> setPrefs(NotificationPrefs prefs) => _api.sendFor(
    Endpoints.setNotificationPrefs,
    NotificationPrefs.fromJson,
    data: prefs.toJson(),
  );

  /// VAPID public key (404 when Web Push is not configured on the server).
  Future<String> vapidKey() =>
      _api.sendFor(Endpoints.vapidKey, (json) => json['public_key'] as String);

  Future<void> registerPush(PushSubscriptionIn sub) async {
    await _api.send(Endpoints.createPushSubscription, data: sub.toJson());
  }
}
