import '../../../ui/l10n.dart';
import '../data/notifications_models.dart';

/// Strings of the notifications feature.
abstract final class NotificationsStrings {
  static String get title => l10n.notificationsTitle;
  static String get bellTooltip => l10n.notificationsBellTooltip;
  static String get markAllRead => l10n.notificationsMarkAllRead;
  static String get empty => l10n.notificationsEmpty;
  static String get loadMore => l10n.notificationsLoadMore;
  static String get preferences => l10n.notificationsPreferences;
  static String get actionFailed => l10n.notificationsActionFailed;

  // Preferences
  static String get prefsTitle => l10n.notificationsPrefsTitle;
  static String get channelsSection => l10n.notificationsChannelsSection;
  static String get eventsSection => l10n.notificationsEventsSection;
  static String get inApp => l10n.notificationsInApp;
  static String get inAppHint => l10n.notificationsInAppHint;
  static String get email => l10n.notificationsEmail;
  static String get emailHint => l10n.notificationsEmailHint;
  static String get webPush => l10n.notificationsWebPush;
  static String get webPushHint => l10n.notificationsWebPushHint;
  static String get save => l10n.notificationsSave;
  static String get saved => l10n.notificationsSaved;
  static String get enableBrowserPush => l10n.notificationsEnableBrowserPush;
  static String get browserPushDone => l10n.notificationsBrowserPushDone;
  static String get browserPushDenied => l10n.notificationsBrowserPushDenied;
  static String get browserPushUnavailable =>
      l10n.notificationsBrowserPushUnavailable;
  static String get browserPushFailed => l10n.notificationsBrowserPushFailed;

  /// Label of an event / notification type (wire value).
  static String eventLabel(String event) => switch (event) {
    'mention' => l10n.eventMention,
    'assigned' => l10n.eventAssigned,
    'status_changed' => l10n.eventStatusChanged,
    'comment' => l10n.eventComment,
    'bug_reported' => l10n.eventBugReported,
    'handover' => l10n.eventHandover,
    'digest' => l10n.eventDigest,
    'voice_failed' => l10n.eventVoiceFailed,
    _ => event,
  };

  static String typeLabel(NotificationType t) => switch (t) {
    NotificationType.mention => eventLabel('mention'),
    NotificationType.assigned => eventLabel('assigned'),
    NotificationType.statusChanged => eventLabel('status_changed'),
    NotificationType.comment => eventLabel('comment'),
    NotificationType.bugReported => eventLabel('bug_reported'),
    NotificationType.handover => eventLabel('handover'),
    NotificationType.digest => eventLabel('digest'),
    NotificationType.voiceFailed => eventLabel('voice_failed'),
    NotificationType.unknown => l10n.eventUnknown,
  };
}
