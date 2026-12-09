import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../api/api_exception.dart';
import '../../../api/models.dart';
import '../../../ui/format.dart';
import '../../../ui/l10n.dart';
import '../../../ui/theme.dart';
import '../../../router.dart' show AppRoutes;
import '../../admin/ui/admin_strings.dart';
import '../../auth/data/auth_controller.dart';
import '../../auth/ui/auth_errors.dart';
import '../data/account_repository.dart';

/// /account: profile, theme, language, device sessions, logout.
class AccountPage extends ConsumerWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final me = ref.watch(meProvider);
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        toolbarHeight: 64,
        titleSpacing: AppSpacing.base,
        title: Text(
          l10n.accountTitle,
          style: AppText.headlineLgMobile.copyWith(color: colors.textPrimary),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.base),
        children: [
          me.when(
            data: (m) => _ProfileCard(me: m),
            loading: () => const _Loading(),
            error: (e, _) => _ErrorBox(
              error: e,
              onRetry: () => ref.invalidate(meProvider),
              keyPrefix: 'me',
            ),
          ),
          if (me.value?.isSuperadmin ?? false) ...[
            const SizedBox(height: AppSpacing.lg),
            const _AdminCard(),
          ],
          const SizedBox(height: AppSpacing.lg),
          const _ThemeCard(),
          const SizedBox(height: AppSpacing.lg),
          const _LanguageCard(),
          const SizedBox(height: AppSpacing.lg),
          const _SessionsCard(),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              key: const Key('logout'),
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.statusCritical,
                side: BorderSide(color: colors.statusCritical),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                ),
              ),
              onPressed: () =>
                  ref.read(authControllerProvider.notifier).signOut(),
              icon: const Icon(Symbols.logout),
              label: Text(l10n.accountSignOut),
            ),
          ),
        ],
      ),
    );
  }
}

String _message(Object e) =>
    e is ApiException ? apiErrorMessage(e) : l10n.unexpectedError;

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(AppSpacing.lg),
    child: Center(child: CircularProgressIndicator()),
  );
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({
    required this.error,
    required this.onRetry,
    required this.keyPrefix,
  });

  final Object error;
  final VoidCallback onRetry;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      children: [
        Text(
          _message(error),
          key: Key('$keyPrefix-error'),
          textAlign: TextAlign.center,
          style: AppText.bodyMd.copyWith(color: colors.statusCritical),
        ),
        TextButton(
          key: Key('$keyPrefix-retry'),
          onPressed: onRetry,
          child: Text(l10n.accountRetry),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: colors.brand),
              const SizedBox(width: 6),
              Text(
                title,
                style: AppText.headlineSm.copyWith(color: colors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _ProfileCard extends ConsumerStatefulWidget {
  const _ProfileCard({required this.me});

  final Me me;

  @override
  ConsumerState<_ProfileCard> createState() => _ProfileCardState();
}

class _ProfileCardState extends ConsumerState<_ProfileCard> {
  late final _name = TextEditingController(text: widget.me.name);
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty || name.length > 100) {
      setState(() => _error = l10n.accountNameLength);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      final updated = await ref
          .read(accountRepositoryProvider)
          .updateMe(MePatch(name: name));
      ref.read(authControllerProvider.notifier).updateMe(updated);
      ref.invalidate(meProvider);
      messenger.showSnackBar(SnackBar(content: Text(l10n.accountSaved)));
    } on ApiException catch (e) {
      _error = apiErrorMessage(e);
    } catch (_) {
      _error = l10n.unexpectedErrorRetry;
    }
    if (mounted) setState(() => _saving = false);
  }

  /// A sign-in identifier: shown, never edited.
  List<Widget> _readOnly(
    BuildContext context,
    String label,
    String value,
    Key key,
  ) {
    final colors = context.appColors;
    return [
      Text(label, style: AppText.badgeLabel.copyWith(color: colors.textMuted)),
      Text(
        value,
        key: key,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.start,
        style: AppText.bodyLg.copyWith(color: colors.textPrimary),
      ),
      const SizedBox(height: AppSpacing.md),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return _Section(
      icon: Symbols.person,
      title: l10n.accountProfile,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.me.phone case final phone?)
            ..._readOnly(
              context,
              l10n.accountPhone,
              localizeDigits(phone),
              const Key('me-phone'),
            ),
          if (widget.me.email case final email?)
            ..._readOnly(
              context,
              l10n.accountEmail,
              email,
              const Key('me-email'),
            ),
          TextField(
            key: const Key('name-field'),
            controller: _name,
            decoration: InputDecoration(labelText: l10n.accountName),
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              _error!,
              key: const Key('profile-error'),
              style: AppText.bodySm.copyWith(color: colors.statusCritical),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 44,
            child: FilledButton(
              key: const Key('save-profile'),
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.accountSave),
            ),
          ),
        ],
      ),
    );
  }
}

/// Superadmin only: entry to the project management page.
class _AdminCard extends StatelessWidget {
  const _AdminCard();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return _Section(
      icon: Symbols.admin_panel_settings,
      title: AdminStrings.entryTitle,
      child: InkWell(
        key: const Key('open-admin-projects'),
        borderRadius: BorderRadius.circular(AppRadii.lg),
        onTap: () => context.push(AppRoutes.adminProjects),
        child: Row(
          children: [
            Icon(Symbols.folder_managed, color: colors.brand),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AdminStrings.entryProjects,
                    style: AppText.bodyMd.copyWith(color: colors.textPrimary),
                  ),
                  Text(
                    AdminStrings.entrySubtitle,
                    style: AppText.bodySm.copyWith(color: colors.textMuted),
                  ),
                ],
              ),
            ),
            // Points forward; mirrored automatically in RTL.
            const Icon(Symbols.chevron_right),
          ],
        ),
      ),
    );
  }
}

class _ThemeCard extends ConsumerWidget {
  const _ThemeCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    return _Section(
      icon: Symbols.palette,
      title: l10n.accountTheme,
      child: SegmentedButton<ThemeMode>(
        key: const Key('theme-switch'),
        showSelectedIcon: false,
        segments: [
          ButtonSegment(value: ThemeMode.system, label: Text(l10n.themeSystem)),
          ButtonSegment(value: ThemeMode.dark, label: Text(l10n.themeDark)),
          ButtonSegment(value: ThemeMode.light, label: Text(l10n.themeLight)),
        ],
        selected: {mode},
        onSelectionChanged: (s) =>
            ref.read(themeModeProvider.notifier).set(s.first),
      ),
    );
  }
}

/// English / Persian; each is named in its own language.
class _LanguageCard extends ConsumerWidget {
  const _LanguageCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    return _Section(
      icon: Symbols.language,
      title: l10n.accountLanguage,
      child: SegmentedButton<Locale>(
        key: const Key('language-switch'),
        showSelectedIcon: false,
        segments: [
          ButtonSegment(
            value: englishLocale,
            label: Text(l10n.languageEnglish),
          ),
          ButtonSegment(
            value: persianLocale,
            label: Text(l10n.languagePersian),
          ),
        ],
        selected: {locale},
        onSelectionChanged: (s) =>
            ref.read(localeProvider.notifier).set(s.first),
      ),
    );
  }
}

class _SessionsCard extends ConsumerWidget {
  const _SessionsCard();

  Future<void> _revoke(
    BuildContext context,
    WidgetRef ref,
    DeviceSession s,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.sessionRevokeTitle),
        content: Text(
          l10n.sessionRevokeConfirm(s.deviceName ?? l10n.sessionUnknownDevice),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.sessionCancel),
          ),
          TextButton(
            key: const Key('confirm-revoke'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.sessionClose),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(accountRepositoryProvider).revokeSession(s.id);
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.unexpectedErrorRetry)),
      );
    }
    ref.invalidate(sessionsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final sessions = ref.watch(sessionsProvider);
    return _Section(
      icon: Symbols.devices,
      title: l10n.sessionsTitle,
      child: sessions.when(
        loading: () => const _Loading(),
        error: (e, _) => _ErrorBox(
          error: e,
          keyPrefix: 'sessions',
          onRetry: () => ref.invalidate(sessionsProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return Text(
              l10n.sessionsEmpty,
              key: const Key('sessions-empty'),
              style: AppText.bodyMd.copyWith(color: colors.textSecondary),
            );
          }
          return Column(
            children: [
              for (final s in items)
                ListTile(
                  key: Key('session-${s.id}'),
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    s.current ? Symbols.smartphone : Symbols.devices_other,
                    color: s.current ? colors.brand : colors.textMuted,
                  ),
                  title: Text(
                    s.deviceName ?? l10n.sessionUnknownDevice,
                    style: AppText.bodyMd.copyWith(color: colors.textPrimary),
                  ),
                  subtitle: Text(
                    formatRelativeTime(s.lastUsedAt ?? s.createdAt),
                    style: AppText.bodySm.copyWith(color: colors.textMuted),
                  ),
                  trailing: s.current
                      ? Text(
                          l10n.sessionThisDevice,
                          style: AppText.badgeLabel.copyWith(
                            color: colors.statusCompleted,
                          ),
                        )
                      : IconButton(
                          key: Key('revoke-${s.id}'),
                          tooltip: l10n.sessionRevokeTooltip,
                          icon: Icon(
                            Symbols.logout,
                            color: colors.statusCritical,
                          ),
                          onPressed: () => _revoke(context, ref, s),
                        ),
                ),
            ],
          );
        },
      ),
    );
  }
}
