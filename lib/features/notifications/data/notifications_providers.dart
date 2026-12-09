import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_controller.dart';
import '../../auth/data/auth_providers.dart';
import 'notifications_models.dart';
import 'notifications_repository.dart';
import 'push_service.dart';

/// API failures are shown with a retry button, not retried silently.
Duration? _noRetry(int retryCount, Object error) => null;

/// Realtime event carrying a `Notification` payload.
const notificationCreatedEvent = 'notification.created';

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepository(ref.watch(apiClientProvider)),
);

/// Browser Web Push registration (unsupported stub outside the browser).
final webPushServiceProvider = Provider<WebPushService>(
  (ref) => createWebPushService(),
);

final _userIdProvider = Provider<String?>((ref) {
  final auth = ref.watch(authControllerProvider);
  return auth is AuthSignedIn ? auth.me.id : null;
});

/// Parses the payload of a `notification.created` event; null when malformed.
AppNotification? parseNotificationEvent(Map<String, dynamic> data) {
  try {
    return AppNotification.fromJson(data);
  } catch (_) {
    return null;
  }
}

/// Unread notification count for the header bell. Zero while signed out.
/// Kept fresh by `notification.created` (bump) and by realtime resync (refetch).
final unreadNotificationsProvider =
    AsyncNotifierProvider<UnreadNotificationsController, int>(
      UnreadNotificationsController.new,
      retry: _noRetry,
    );

class UnreadNotificationsController extends AsyncNotifier<int> {
  @override
  Future<int> build() async {
    if (ref.watch(_userIdProvider) == null) return 0;
    final client = ref.watch(realtimeClientProvider);
    final created = client.events
        .where((e) => e.type == notificationCreatedEvent)
        .listen((e) {
          final n = parseNotificationEvent(e.data);
          if (n == null) {
            ref.invalidateSelf();
          } else if (!n.read) {
            bump();
          }
        });
    final resync = client.onResync.listen((_) => ref.invalidateSelf());
    ref.onDispose(() {
      created.cancel();
      resync.cancel();
    });
    return ref.watch(notificationsRepositoryProvider).unreadCount();
  }

  void bump() => state = AsyncData((state.value ?? 0) + 1);

  void decrement() {
    final v = state.value ?? 0;
    state = AsyncData(v > 0 ? v - 1 : 0);
  }

  void clear() => state = const AsyncData(0);
}

/// The loaded part of the notification list.
class NotificationsState {
  const NotificationsState({
    required this.items,
    this.nextCursor,
    this.loadingMore = false,
  });

  final List<AppNotification> items;
  final String? nextCursor;
  final bool loadingMore;

  bool get hasMore => nextCursor != null;
}

final notificationsProvider =
    AsyncNotifierProvider.autoDispose<
      NotificationsController,
      NotificationsState
    >(NotificationsController.new, retry: _noRetry);

/// The notification centre: paginated list, mark read, mark all read and
/// realtime prepend. Mutations throw `ApiException` to the caller.
class NotificationsController extends AsyncNotifier<NotificationsState> {
  @override
  Future<NotificationsState> build() async {
    ref.watch(_userIdProvider);
    final client = ref.watch(realtimeClientProvider);
    final sub = client.events
        .where((e) => e.type == notificationCreatedEvent)
        .listen((e) {
          final n = parseNotificationEvent(e.data);
          if (n == null) {
            ref.invalidateSelf();
          } else {
            prepend(n);
          }
        });
    final resync = client.onResync.listen((_) => ref.invalidateSelf());
    ref.onDispose(() {
      sub.cancel();
      resync.cancel();
    });
    final page = await ref.watch(notificationsRepositoryProvider).listPage();
    return NotificationsState(items: page.items, nextCursor: page.nextCursor);
  }

  /// Adds [n] at the top (ignored when already listed). The unread badge is
  /// bumped by [UnreadNotificationsController] itself.
  void prepend(AppNotification n) {
    final s = state.value;
    if (s == null || s.items.any((e) => e.id == n.id)) return;
    state = AsyncData(
      NotificationsState(
        items: [n, ...s.items],
        nextCursor: s.nextCursor,
        loadingMore: s.loadingMore,
      ),
    );
  }

  Future<void> loadMore() async {
    final s = state.value;
    if (s == null || !s.hasMore || s.loadingMore) return;
    state = AsyncData(
      NotificationsState(
        items: s.items,
        nextCursor: s.nextCursor,
        loadingMore: true,
      ),
    );
    try {
      final page = await ref
          .read(notificationsRepositoryProvider)
          .listPage(cursor: s.nextCursor);
      final cur = state.value ?? s;
      final known = {for (final n in cur.items) n.id};
      state = AsyncData(
        NotificationsState(
          items: [
            ...cur.items,
            for (final n in page.items)
              if (!known.contains(n.id)) n,
          ],
          nextCursor: page.nextCursor,
        ),
      );
    } catch (_) {
      final cur = state.value ?? s;
      state = AsyncData(
        NotificationsState(items: cur.items, nextCursor: cur.nextCursor),
      );
      rethrow;
    }
  }

  /// Marks one notification read (no-op when it already is).
  Future<void> markRead(String id) async {
    final s = state.value;
    final index = s?.items.indexWhere((n) => n.id == id) ?? -1;
    if (s != null && index >= 0 && s.items[index].read) return;
    await ref.read(notificationsRepositoryProvider).markRead(id);
    final cur = state.value;
    if (cur != null) {
      state = AsyncData(
        NotificationsState(
          items: [
            for (final n in cur.items) n.id == id ? n.copyWith(read: true) : n,
          ],
          nextCursor: cur.nextCursor,
          loadingMore: cur.loadingMore,
        ),
      );
    }
    ref.read(unreadNotificationsProvider.notifier).decrement();
  }

  Future<void> markAllRead() async {
    await ref.read(notificationsRepositoryProvider).markAllRead();
    final cur = state.value;
    if (cur != null) {
      state = AsyncData(
        NotificationsState(
          items: [for (final n in cur.items) n.copyWith(read: true)],
          nextCursor: cur.nextCursor,
          loadingMore: cur.loadingMore,
        ),
      );
    }
    ref.read(unreadNotificationsProvider.notifier).clear();
  }
}

/// My notification preferences (load); save with [PrefsController.save].
final notificationPrefsProvider =
    AsyncNotifierProvider.autoDispose<PrefsController, NotificationPrefs>(
      PrefsController.new,
      retry: _noRetry,
    );

class PrefsController extends AsyncNotifier<NotificationPrefs> {
  @override
  Future<NotificationPrefs> build() {
    ref.watch(_userIdProvider);
    return ref.watch(notificationsRepositoryProvider).getPrefs();
  }

  /// PUTs [prefs]; the server's answer becomes the state.
  Future<NotificationPrefs> save(NotificationPrefs prefs) async {
    final saved = await ref
        .read(notificationsRepositoryProvider)
        .setPrefs(prefs);
    state = AsyncData(saved);
    return saved;
  }
}
