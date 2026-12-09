import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../ui/format.dart';
import '../data/notifications_providers.dart';
import 'notifications_strings.dart';

/// Route of the notification centre.
const notificationsPath = '/notifications';

/// Header bell with the unread badge (add to `shellActions`). A failed count
/// request shows the bell without a badge.
class NotificationsAction extends ConsumerWidget {
  const NotificationsAction({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(unreadNotificationsProvider).value ?? 0;
    return IconButton(
      key: const Key('notifications-action'),
      tooltip: NotificationsStrings.bellTooltip,
      onPressed: () => context.push(notificationsPath),
      icon: Badge(
        key: const Key('notifications-badge'),
        isLabelVisible: count > 0,
        label: Text(
          count > 99 ? '+${localizeDigits(99)}' : localizeDigits(count),
        ),
        child: const Icon(Symbols.notifications),
      ),
    );
  }
}
