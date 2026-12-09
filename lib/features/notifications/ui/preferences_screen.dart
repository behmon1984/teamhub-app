import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../api/api_exception.dart';
import '../../../ui/theme.dart';
import '../../spaces/ui/state_views.dart';
import '../data/notifications_models.dart';
import '../data/notifications_providers.dart';
import 'notifications_strings.dart';

/// `/notifications/preferences`: every `NotificationPrefs` field.
class PreferencesScreen extends ConsumerWidget {
  const PreferencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(notificationPrefsProvider);
    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(title: Text(NotificationsStrings.prefsTitle)),
      body: async.when(
        data: (prefs) => PrefsForm(initial: prefs),
        error: (e, _) => ErrorView(
          error: e,
          onRetry: () => ref.invalidate(notificationPrefsProvider),
        ),
        loading: () => const LoadingView(),
      ),
    );
  }
}

class PrefsForm extends ConsumerStatefulWidget {
  const PrefsForm({super.key, required this.initial});

  final NotificationPrefs initial;

  @override
  ConsumerState<PrefsForm> createState() => _PrefsFormState();
}

class _PrefsFormState extends ConsumerState<PrefsForm> {
  late NotificationPrefs _prefs = widget.initial;
  bool _saving = false;
  bool _pushBusy = false;

  void _toast(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(notificationPrefsProvider.notifier).save(_prefs);
      if (mounted) _toast(NotificationsStrings.saved);
    } catch (e) {
      if (mounted) _toast(apiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _enablePush() async {
    final push = ref.read(webPushServiceProvider);
    final repo = ref.read(notificationsRepositoryProvider);
    setState(() => _pushBusy = true);
    try {
      final key = await repo.vapidKey();
      final sub = await push.subscribe(key);
      if (sub == null) {
        _toast(NotificationsStrings.browserPushDenied);
        return;
      }
      await repo.registerPush(sub);
      if (mounted) setState(() => _prefs = _prefs.copyWith(webPush: true));
      _toast(NotificationsStrings.browserPushDone);
    } on ApiException catch (e) {
      _toast(
        e.status == 404
            ? NotificationsStrings.browserPushUnavailable
            : apiErrorMessage(e),
      );
    } catch (_) {
      _toast(NotificationsStrings.browserPushFailed);
    } finally {
      if (mounted) setState(() => _pushBusy = false);
    }
  }

  void _toggleEvent(String event, bool on) {
    final events = [..._prefs.events]..remove(event);
    if (on) events.add(event);
    // Keep the contract's display order.
    events.sort(
      (a, b) => notificationEventTypes
          .indexOf(a)
          .compareTo(notificationEventTypes.indexOf(b)),
    );
    setState(() => _prefs = _prefs.copyWith(events: events));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final showPush = kIsWeb && ref.watch(webPushServiceProvider).isSupported;
    Widget section(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.base,
        AppSpacing.lg,
        AppSpacing.base,
        AppSpacing.xs,
      ),
      child: Text(
        t,
        style: AppText.headlineSm.copyWith(color: colors.textPrimary),
      ),
    );
    return ListView(
      children: [
        section(NotificationsStrings.channelsSection),
        SwitchListTile(
          key: const Key('pref-in-app'),
          title: Text(NotificationsStrings.inApp),
          subtitle: Text(NotificationsStrings.inAppHint),
          value: _prefs.inApp,
          onChanged: (v) => setState(() => _prefs = _prefs.copyWith(inApp: v)),
        ),
        SwitchListTile(
          key: const Key('pref-email'),
          title: Text(NotificationsStrings.email),
          subtitle: Text(NotificationsStrings.emailHint),
          value: _prefs.email,
          onChanged: (v) => setState(() => _prefs = _prefs.copyWith(email: v)),
        ),
        SwitchListTile(
          key: const Key('pref-web-push'),
          title: Text(NotificationsStrings.webPush),
          subtitle: Text(NotificationsStrings.webPushHint),
          value: _prefs.webPush,
          onChanged: (v) =>
              setState(() => _prefs = _prefs.copyWith(webPush: v)),
        ),
        if (showPush)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton(
                key: const Key('pref-enable-browser-push'),
                onPressed: _pushBusy ? null : _enablePush,
                child: Text(NotificationsStrings.enableBrowserPush),
              ),
            ),
          ),
        section(NotificationsStrings.eventsSection),
        for (final e in notificationEventTypes)
          SwitchListTile(
            key: Key('pref-event-$e'),
            title: Text(NotificationsStrings.eventLabel(e)),
            value: _prefs.events.contains(e),
            onChanged: (v) => _toggleEvent(e, v),
          ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.base),
          child: FilledButton(
            key: const Key('pref-save'),
            onPressed: _saving ? null : _save,
            child: Text(NotificationsStrings.save),
          ),
        ),
      ],
    );
  }
}
