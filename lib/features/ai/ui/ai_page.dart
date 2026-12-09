import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../api/api_exception.dart';
import '../../../ui/format.dart';
import '../../../ui/l10n.dart';
import '../../../ui/strings.dart';
import '../../../ui/theme.dart';
import '../../spaces/ui/state_views.dart';
import '../data/mcp_models.dart';
import '../data/mcp_providers.dart';
import 'ai_strings.dart';
import 'mcp_how_to_card.dart';
import 'mcp_token_dialogs.dart';

/// Tab 4 (AI): MCP tokens and the connector how-to. The in-app AI
/// console of the mockup is out of scope (THUB-19).
class AiPage extends ConsumerWidget {
  const AiPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final tokens = ref.watch(mcpTokensProvider);
    return Scaffold(
      backgroundColor: colors.background,
      body: RefreshIndicator(
        onRefresh: () => ref
            .refresh(mcpTokensProvider.future)
            .then<void>((_) {}, onError: (Object _) {}),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.base),
          children: [
            Text(
              Strings.tabAi,
              style: AppText.headlineLgMobile.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              AiStrings.subtitle,
              style: AppText.bodySm.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.lg),
            const McpHowToCard(),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: Text(
                    AiStrings.tokensTitle,
                    style: AppText.headlineSm.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => _createToken(context, ref),
                  icon: const Icon(Symbols.add),
                  label: Text(AiStrings.newToken),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            _TokenList(tokens: tokens),
          ],
        ),
      ),
    );
  }

  Future<void> _createToken(BuildContext context, WidgetRef ref) async {
    final input = await showDialog<McpTokenCreate>(
      context: context,
      builder: (_) => const CreateTokenDialog(),
    );
    if (input == null || !context.mounted) return;
    try {
      // The secret goes straight from the response into the dialog; it is
      // not kept in any provider or log.
      final created = await ref.read(mcpTokensRepositoryProvider).create(input);
      if (!context.mounted) return;
      ref.invalidate(mcpTokensProvider);
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => SecretTokenDialog(secret: created.secret),
      );
    } on ApiException catch (e) {
      if (!context.mounted) return;
      _snack(context, apiErrorMessage(e));
    } catch (_) {
      if (!context.mounted) return;
      _snack(context, l10n.unexpectedErrorRetry);
    }
  }
}

/// Token list with loading / empty / error states.
class _TokenList extends ConsumerWidget {
  const _TokenList({required this.tokens});

  final AsyncValue<List<McpToken>> tokens;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return tokens.when(
      loading: () => const SizedBox(height: 120, child: LoadingView()),
      error: (error, _) => SizedBox(
        height: 220,
        child: ErrorView(
          error: error,
          onRetry: () => ref.invalidate(mcpTokensProvider),
        ),
      ),
      data: (items) {
        if (items.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Center(
              child: Text(
                AiStrings.noTokens,
                style: AppText.bodyMd.copyWith(
                  color: context.appColors.textSecondary,
                ),
              ),
            ),
          );
        }
        return Column(
          children: [
            for (final token in items)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _TokenTile(
                  token: token,
                  onRevoke: () => _revoke(context, ref, token),
                ),
              ),
          ],
        );
      },
    );
  }

  Future<void> _revoke(
    BuildContext context,
    WidgetRef ref,
    McpToken token,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => RevokeTokenDialog(token: token),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(mcpTokensRepositoryProvider).revoke(token.id);
      if (!context.mounted) return;
      ref.invalidate(mcpTokensProvider);
      _snack(context, AiStrings.revoked);
    } on ApiException catch (e) {
      if (!context.mounted) return;
      _snack(context, apiErrorMessage(e));
    }
  }
}

class _TokenTile extends StatelessWidget {
  const _TokenTile({required this.token, required this.onRevoke});

  final McpToken token;
  final VoidCallback onRevoke;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final meta = TextStyle(color: colors.textSecondary);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadii.xl),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.base,
          AppSpacing.sm,
          AppSpacing.xs,
          AppSpacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    token.name,
                    style: AppText.headlineSm.copyWith(
                      color: colors.textPrimary,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    '${AiStrings.tokenPrefix}: ${token.prefix}',
                    textDirection: TextDirection.ltr,
                    style: AppText.labelCode.copyWith(color: colors.textMuted),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    '${AiStrings.createdAt}: ${_date(token.createdAt)}',
                    style: AppText.bodySm.merge(meta),
                  ),
                  Text(
                    '${AiStrings.lastUsed}: '
                    '${token.lastUsedAt == null ? AiStrings.neverUsed : formatDateTime(token.lastUsedAt!)}',
                    style: AppText.bodySm.merge(meta),
                  ),
                  if (token.expiresAt != null)
                    Text(
                      '${AiStrings.expiresAt}: ${formatDate(token.expiresAt!)}',
                      style: AppText.bodySm.merge(meta),
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: AiStrings.revoke,
              icon: Icon(Symbols.delete, color: colors.statusCritical),
              onPressed: onRevoke,
            ),
          ],
        ),
      ),
    );
  }

  static String _date(DateTime? date) =>
      date == null ? '—' : formatDateTime(date);
}

void _snack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
