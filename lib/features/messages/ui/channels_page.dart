import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../ui/format.dart';
import '../../../ui/theme.dart';
import '../../spaces/data/spaces_providers.dart';
import '../../spaces/ui/state_views.dart';
import '../data/messages_providers.dart';
import '../data/models.dart';
import 'messages_strings.dart';

/// Route helpers of the messages feature.
abstract final class MessageRoutes {
  static String channel(String channelId) => '/channels/$channelId';
  static String thread(String channelId, String messageId) =>
      '/channels/$channelId/threads/$messageId';
  static String workItem(String id) => '/work-items/$id';
}

/// Root of the Messages tab: general + per-project channels of the current
/// space with unread badges.
class ChannelsPage extends ConsumerWidget {
  const ChannelsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final space = ref.watch(currentSpaceProvider).value;
    if (space == null) return const LoadingView();
    ref.watch(channelsSyncProvider);
    final channels = ref.watch(channelsProvider(space.id));

    return channels.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(
        error: e,
        onRetry: () => ref.invalidate(channelsProvider(space.id)),
      ),
      data: (list) {
        if (list.isEmpty) {
          return const _EmptyChannels();
        }
        final sorted = sortChannels(list);
        return RefreshIndicator(
          onRefresh: () => ref.refresh(channelsProvider(space.id).future),
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            itemCount: sorted.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xxs),
            itemBuilder: (context, i) {
              final c = sorted[i];
              return ChannelTile(
                channel: c,
                unread: c.unreadCount,
                onTap: () => context.push(MessageRoutes.channel(c.id)),
              );
            },
          ),
        );
      },
    );
  }
}

/// General channel first, then the most recently active.
List<Channel> sortChannels(List<Channel> l) {
  final out = [...l];
  out.sort((a, b) {
    if (a.kind != b.kind) return a.kind == ChannelKind.general ? -1 : 1;
    final at = a.lastMessageAt;
    final bt = b.lastMessageAt;
    if (at != null && bt != null) {
      final c = bt.compareTo(at);
      if (c != 0) return c;
    } else if (at != null || bt != null) {
      return at != null ? -1 : 1;
    }
    return a.name.compareTo(b.name);
  });
  return out;
}

class _EmptyChannels extends StatelessWidget {
  const _EmptyChannels();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Symbols.forum, size: 40, color: colors.textMuted),
            const SizedBox(height: AppSpacing.md),
            Text(
              MessagesStrings.noChannels,
              textAlign: TextAlign.center,
              style: AppText.bodyMd.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class ChannelTile extends StatelessWidget {
  const ChannelTile({
    super.key,
    required this.channel,
    required this.unread,
    required this.onTap,
  });

  final Channel channel;
  final int unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isGeneral = channel.kind == ChannelKind.general;
    final last = channel.lastMessageAt;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
      child: Material(
        color: colors.surface1,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.xl),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.xl),
              border: Border.all(color: colors.borderSubtle),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.brand.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                  ),
                  child: Icon(
                    isGeneral ? Symbols.forum : Symbols.tag,
                    size: 22,
                    color: colors.brand,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        channel.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.headlineSm.copyWith(
                          color: colors.textPrimary,
                          fontWeight: unread > 0
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                      Text(
                        last == null
                            ? MessagesStrings.noLastMessage
                            : '${MessagesStrings.lastMessage}: '
                                  '${formatRelativeTime(last)}',
                        style: AppText.bodySm.copyWith(color: colors.textMuted),
                      ),
                    ],
                  ),
                ),
                if (unread > 0) UnreadBadge(count: unread),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class UnreadBadge extends StatelessWidget {
  const UnreadBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.brand,
        borderRadius: BorderRadius.circular(AppRadii.full),
      ),
      child: Text(
        count > 99 ? '+${localizeDigits(99)}' : localizeDigits(count),
        style: AppText.badgeLabel.copyWith(
          color: Theme.of(context).colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
