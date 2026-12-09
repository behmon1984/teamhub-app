import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../ui/format.dart';
import '../../../ui/theme.dart';
import '../../spaces/data/models.dart';
import '../../spaces/data/spaces_providers.dart';
import '../../spaces/ui/state_views.dart';
import '../data/messages_providers.dart';
import '../data/models.dart';
import 'channels_page.dart' show MessageRoutes;
import 'message_actions.dart';
import 'message_bubble.dart';
import 'message_composer.dart';
import 'messages_strings.dart';

/// A channel (newest message at the bottom, older pages load on scroll up) or,
/// with [threadParentId], one message's thread.
class ChannelPage extends ConsumerStatefulWidget {
  const ChannelPage({super.key, required this.channelId, this.threadParentId});

  final String channelId;
  final String? threadParentId;

  @override
  ConsumerState<ChannelPage> createState() => _ChannelPageState();
}

class _ChannelPageState extends ConsumerState<ChannelPage> {
  final _scroll = ScrollController();
  bool _checkQueued = false;

  MessageListKey get _key =>
      (channelId: widget.channelId, parentId: widget.threadParentId);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_checkScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Older page near the top; read marker when the bottom (newest) is shown.
  void _checkScroll() {
    if (!_scroll.hasClients) return;
    final p = _scroll.position;
    final notifier = ref.read(messageListProvider(_key).notifier);
    final olderFailed = ref.read(messageListProvider(_key)).value?.olderError;
    if (olderFailed == null && p.pixels >= p.maxScrollExtent - 300) {
      notifier.loadOlder();
    }
    if (p.pixels <= 80) notifier.newestVisible();
  }

  void _queueCheck() {
    if (_checkQueued) return;
    _checkQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkQueued = false;
      if (mounted) _checkScroll();
    });
  }

  String _title(String? spaceId) {
    if (widget.threadParentId != null) return MessagesStrings.threadTitle;
    if (spaceId != null) {
      final list = ref.watch(channelsProvider(spaceId)).value;
      if (list != null) {
        for (final c in list) {
          if (c.id == widget.channelId) return c.name;
        }
      }
    }
    return MessagesStrings.channelFallbackTitle;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final space = ref.watch(currentSpaceProvider).value;
    final me = ref.watch(currentUserIdProvider);
    final state = ref.watch(messageListProvider(_key));
    final canPost = space != null && space.myRole != Role.viewer;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(
          _title(space?.id),
          style: AppText.headlineSm.copyWith(color: colors.textPrimary),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: state.when(
              loading: () => const LoadingView(),
              error: (e, _) => ErrorView(
                error: e,
                onRetry: () => ref.invalidate(messageListProvider(_key)),
              ),
              data: (s) => _buildList(context, s, me, canPost),
            ),
          ),
          if (space != null)
            if (canPost)
              MessageComposer(
                key: ValueKey('composer-${_key.channelId}-${_key.parentId}'),
                listKey: _key,
                spaceId: space.id,
              )
            else
              _ReadOnlyBar(),
        ],
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    MessageListState s,
    String? me,
    bool canPost,
  ) {
    final colors = context.appColors;
    final isThread = widget.threadParentId != null;
    final parent = isThread
        ? ref
              .watch(
                messageListProvider((
                  channelId: widget.channelId,
                  parentId: null,
                )),
              )
              .value
              ?.messages
              .where((m) => m.id == widget.threadParentId)
              .firstOrNull
        : null;

    if (s.messages.isEmpty && parent == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Text(
            isThread
                ? MessagesStrings.noThreadReplies
                : MessagesStrings.noMessagesYet,
            textAlign: TextAlign.center,
            style: AppText.bodyMd.copyWith(color: colors.textSecondary),
          ),
        ),
      );
    }

    _queueCheck();
    final messages = s.messages;
    // reverse: index 0 is the newest message, at the bottom. A thread's
    // parent is the last item (top); the footer row shows older-page state.
    final hasParent = parent != null;
    final hasFooter = s.hasOlder || s.olderError != null;
    final count = messages.length + (hasParent ? 1 : 0) + (hasFooter ? 1 : 0);

    return ListView.builder(
      controller: _scroll,
      reverse: true,
      padding: const EdgeInsets.all(AppSpacing.base),
      itemCount: count,
      itemBuilder: (context, i) {
        if (i < messages.length) {
          final m = messages[i];
          final older = i + 1 < messages.length ? messages[i + 1] : null;
          final showDay =
              (older == null && !s.hasOlder && !hasParent) ||
              (older != null && !_sameDay(older.createdAt, m.createdAt));
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showDay) DaySeparator(date: m.createdAt),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: _bubble(m, me, canPost),
              ),
            ],
          );
        }
        var j = i - messages.length;
        if (hasParent) {
          if (j == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _bubble(parent, me, canPost, isParent: true),
            );
          }
          j--;
        }
        return _OlderFooter(
          loading: s.loadingOlder,
          failed: s.olderError != null,
          onRetry: () =>
              ref.read(messageListProvider(_key).notifier).loadOlder(),
        );
      },
    );
  }

  Widget _bubble(Message m, String? me, bool canPost, {bool isParent = false}) {
    final mine = m.author.id == me;
    return MessageBubble(
      key: ValueKey('msg-${m.id}'),
      message: m,
      isMine: mine,
      onOpenThread: widget.threadParentId == null
          ? () => context.push(MessageRoutes.thread(m.channelId, m.id))
          : null,
      onOpenWorkItem: (id) => context.push(MessageRoutes.workItem(id)),
      onLongPress: () => showMessageActions(
        context,
        ref,
        message: m,
        isMine: mine,
        canPost: canPost,
        // The thread's parent belongs to the channel list, not the thread.
        listKey: isParent
            ? (channelId: widget.channelId, parentId: null)
            : _key,
      ),
    );
  }

  static bool _sameDay(DateTime a, DateTime b) {
    final x = a.toLocal();
    final y = b.toLocal();
    return x.year == y.year && x.month == y.month && x.day == y.day;
  }
}

/// Day label between messages of different days.
class DaySeparator extends StatelessWidget {
  const DaySeparator({super.key, required this.date, this.now});

  final DateTime date;
  final DateTime? now;

  String get label {
    final n = (now ?? DateTime.now()).toLocal();
    final d = date.toLocal();
    final today = DateTime(n.year, n.month, n.day);
    final that = DateTime(d.year, d.month, d.day);
    final days = today.difference(that).inDays;
    if (days == 0) return MessagesStrings.today;
    if (days == 1) return MessagesStrings.yesterday;
    return formatDate(date);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: BorderRadius.circular(AppRadii.full),
          ),
          child: Text(
            label,
            style: AppText.bodySm.copyWith(color: colors.textSecondary),
          ),
        ),
      ),
    );
  }
}

class _OlderFooter extends StatelessWidget {
  const _OlderFooter({
    required this.loading,
    required this.failed,
    required this.onRetry,
  });

  final bool loading;
  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Center(
        child: failed
            ? TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Symbols.refresh, size: 18),
                label: Text(MessagesStrings.loadOlderFailed),
              )
            : loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(
                MessagesStrings.loadingOlder,
                style: AppText.bodySm.copyWith(color: colors.textMuted),
              ),
      ),
    );
  }
}

class _ReadOnlyBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: colors.surface1,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.base),
          child: Text(
            MessagesStrings.viewerReadOnly,
            textAlign: TextAlign.center,
            style: AppText.bodySm.copyWith(color: colors.textMuted),
          ),
        ),
      ),
    );
  }
}
