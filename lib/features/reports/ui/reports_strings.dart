import '../../../ui/l10n.dart';
import '../data/reports_models.dart';

/// Strings of the reports screen.
abstract final class ReportsStrings {
  static String get title => l10n.reportsTitle;
  static String get subtitle => l10n.reportsSubtitle;
  static String get noSpace => l10n.reportsNoSpace;
  static String get retry => l10n.reportsRetry;

  static String get syncTitle => l10n.reportsSyncTitle;
  static String get syncOk => l10n.reportsSyncOk;
  static String get syncLagging => l10n.reportsSyncLagging;
  static String get syncDown => l10n.reportsSyncDown;
  static String get lastWebhook => l10n.reportsLastWebhook;
  static String get lastReconcile => l10n.reportsLastReconcile;
  static String get pendingEvents => l10n.reportsPendingEvents;
  static String get never => l10n.reportsNever;

  static String get kpiTitle => l10n.reportsKpiTitle;
  static String get kpiOpenBugs => l10n.reportsKpiOpenBugs;
  static String get kpiOpenTasks => l10n.reportsKpiOpenTasks;
  static String get kpiDoneThisWeek => l10n.reportsKpiDoneThisWeek;
  static String get kpiOverdue => l10n.reportsKpiOverdue;
  static String get kpiUnassigned => l10n.reportsKpiUnassigned;

  static String get progressTitle => l10n.reportsProgressTitle;
  static String get noProjects => l10n.reportsNoProjects;

  static String get digestTitle => l10n.reportsDigestTitle;
  static String get completed => l10n.reportsCompleted;
  static String get opened => l10n.reportsOpened;
  static String get overdue => l10n.reportsOverdue;
  static String get nothing => l10n.reportsNothing;

  static String get eventsTitle => l10n.reportsEventsTitle;
  static String get noEvents => l10n.reportsNoEvents;
  static String get loadMore => l10n.reportsLoadMore;
  static String get loadMoreFailed => l10n.reportsLoadMoreFailed;

  static String get sourcePlaneWebhook => l10n.reportsSourcePlaneWebhook;
  static String get sourceReconcile => l10n.reportsSourceReconcile;
  static String get sourceMcp => l10n.reportsSourceMcp;
  static String get sourceSystem => l10n.reportsSourceSystem;
  static String get sourceStt => l10n.reportsSourceStt;

  static String syncStatus(SyncStatus status) => switch (status) {
    SyncStatus.ok => syncOk,
    SyncStatus.lagging => syncLagging,
    SyncStatus.down => syncDown,
  };

  static String stateGroup(StateGroup? group) => switch (group) {
    StateGroup.backlog => l10n.reportsStateBacklog,
    StateGroup.unstarted => l10n.reportsStateUnstarted,
    StateGroup.started => l10n.reportsStateStarted,
    StateGroup.completed => l10n.reportsStateCompleted,
    StateGroup.cancelled => l10n.reportsStateCancelled,
    null => '',
  };

  static String source(String wire) => switch (wire) {
    'plane_webhook' => sourcePlaneWebhook,
    'reconcile' => sourceReconcile,
    'mcp' => sourceMcp,
    'system' => sourceSystem,
    'stt' => sourceStt,
    _ => wire,
  };
}
