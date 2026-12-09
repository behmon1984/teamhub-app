import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../ui/format.dart';
import '../../../ui/theme.dart';
import '../../spaces/ui/state_views.dart';
import '../data/notifications_models.dart';
import '../data/notifications_providers.dart';
import 'notifications_strings.dart';

/// In-app path a notification opens, or null when its target has no screen.
/// A `message` target carries only a message id (no channel id), so it opens
/// the messages tab.
String? notificationRoute(AppNotification n) {
  final t = n.target;
  final id = t?.id;
  if (t == null || id == null || id.isEmpty) return null;
  return switch (t.kind) {
    NotificationTargetKind.workItem => '/work-items/$id',
    NotificationTargetKind.message => '/messages',
    _ => null,
  };
}

/// `/notifications`: notification centre.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  Future<void> _markAll(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(notificationsProvider.notifier).markAllRead();
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(NotificationsStrings.actionFailed)),
      );
    }
  }

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    AppNotification n,
  ) async {
    final router = GoRouter.of(context);
    final route = notificationRoute(n);
    try {
      await ref.read(notificationsProvider.notifier).markRead(n.id);
    } catch (_) {
      // Marking read is best effort; still follow the link.
    }
    if (route != null) router.push(route);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(notificationsProvider);
    final unread = ref.watch(unreadNotificationsProvider).value ?? 0;
    final colors = context.appColors;

    Widget body;
    if (async.hasValue) {
      final s = async.requireValue;
      body = s.items.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [SizedBox(height: 120), _Empty()],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.base),
              itemCount: s.items.length + (s.hasMore ? 1 : 0),
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, i) {
                if (i == s.items.length) {
                  return Center(
                    child: s.loadingMore
                        ? const Padding(
                            padding: EdgeInsets.all(AppSpacing.sm),
                            child: CircularProgressIndicator(),
                          )
                        : TextButton(
                            key: const Key('notifications-load-more'),
                            onPressed: () => ref
                                .read(notificationsProvider.notifier)
                                .loadMore()
                                .catchError((_) {}),
                            child: Text(NotificationsStrings.loadMore),
                          ),
                  );
                }
                final n = s.items[i];
                return NotificationCard(
                  notification: n,
                  onTap: () => _open(context, ref, n),
                );
              },
            );
      body = RefreshIndicator(
        onRefresh: () => ref.refresh(notificationsProvider.future),
        child: body,
      );
    } else if (async.hasError) {
      body = ErrorView(
        error: async.error!,
        onRetry: () => ref.invalidate(notificationsProvider),
      );
    } else {
      body = const LoadingView();
    }

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(NotificationsStrings.title),
        actions: [
          TextButton(
            key: const Key('notifications-mark-all'),
            onPressed: unread > 0 ? () => _markAll(context, ref) : null,
            child: Text(NotificationsStrings.markAllRead),
          ),
          IconButton(
            key: const Key('notifications-prefs'),
            tooltip: NotificationsStrings.preferences,
            onPressed: () => context.push('/notifications/preferences'),
            icon: const Icon(Symbols.tune),
          ),
        ],
      ),
      body: body,
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      children: [
        Icon(Symbols.notifications_off, size: 40, color: colors.textMuted),
        const SizedBox(height: AppSpacing.md),
        Text(
          NotificationsStrings.empty,
          style: AppText.bodyMd.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }
}

IconData _iconFor(NotificationType t) => switch (t) {
  NotificationType.mention => Symbols.alternate_email,
  NotificationType.assigned => Symbols.assignment_ind,
  NotificationType.statusChanged => Symbols.swap_horiz,
  NotificationType.comment => Symbols.chat_bubble,
  NotificationType.bugReported => Symbols.pest_control,
  NotificationType.handover => Symbols.handshake,
  NotificationType.digest => Symbols.summarize,
  NotificationType.voiceFailed => Symbols.mic_off,
  NotificationType.unknown => Symbols.notifications,
};

/// One notification row, in the card style of the notes mockup.
class NotificationCard extends StatelessWidget {
  const NotificationCard({
    super.key,
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final n = notification;
    final body = n.body;
    return Material(
      color: n.read ? colors.surfaceContainerLow : colors.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadii.xl),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.xl),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.xl),
            border: Border.all(
              color: n.read ? colors.borderSubtle : colors.borderBrand,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                _iconFor(n.type),
                size: 22,
                color: n.read ? colors.textMuted : colors.brand,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          NotificationsStrings.typeLabel(n.type),
                          style: AppText.labelCode.copyWith(
                            color: colors.statusSync,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          formatRelativeTime(n.createdAt),
                          style: AppText.bodySm.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      n.title,
                      style: AppText.bodyMd.copyWith(
                        color: colors.textPrimary,
                        fontWeight: n.read ? FontWeight.w400 : FontWeight.w700,
                      ),
                    ),
                    if (body != null && body.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        body,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.bodySm.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!n.read) ...[
                const SizedBox(width: AppSpacing.sm),
                Container(
                  key: const Key('notification-unread-dot'),
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(
                    color: colors.brand,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
