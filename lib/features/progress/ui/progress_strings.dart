import '../../../ui/l10n.dart';
import '../data/progress_models.dart';

/// Strings of the progress feature.
abstract final class ProgressStrings {
  static String get dashboardTitle => l10n.progressDashboardTitle;
  static String get kpiOpenBugs => l10n.progressKpiOpenBugs;
  static String get kpiOpenTasks => l10n.progressKpiOpenTasks;
  static String get kpiDoneThisWeek => l10n.progressKpiDoneThisWeek;
  static String get kpiOverdue => l10n.progressKpiOverdue;
  static String get kpiUnassigned => l10n.progressKpiUnassigned;
  static String get activeProjects => l10n.progressActiveProjects;
  static String get noProjects => l10n.progressNoProjects;
  static String get cycleProgress => l10n.progressCycleProgress;
  static String get cycle => l10n.progressCycle;
  static String get syncOk => l10n.progressSyncOk;
  static String get syncLagging => l10n.progressSyncLagging;
  static String get syncDown => l10n.progressSyncDown;
  static String get lastSync => l10n.progressLastSync;
  static String get newFeatures => l10n.progressNewFeatures;
  static String get fixedBugs => l10n.progressFixedBugs;
  static String get reports => l10n.progressReports;

  static String get workItems => l10n.progressWorkItems;
  static String get noWorkItems => l10n.progressNoWorkItems;
  static String get filterAll => l10n.progressFilterAll;
  static String get filterMine => l10n.progressFilterMine;
  static String get filterAnyone => l10n.progressFilterAnyone;
  static String get filterKindTask => l10n.progressFilterKindTask;
  static String get filterKindBug => l10n.progressFilterKindBug;
  static String get filterState => l10n.progressFilterState;
  static String get filterPriority => l10n.progressFilterPriority;
  static String get filterAssignee => l10n.progressFilterAssignee;
  static String get loadMore => l10n.progressLoadMore;
  static String get loadMoreFailed => l10n.progressLoadMoreFailed;
  static String get teamPlanning => l10n.progressTeamPlanning;

  static String get taskTitle => l10n.progressTaskTitle;
  static String get edit => l10n.progressEdit;
  static String get state => l10n.progressState;
  static String get priority => l10n.progressPriority;
  static String get assignee => l10n.progressAssignee;
  static String get unassigned => l10n.progressUnassigned;
  static String get cycleLabel => l10n.progressCycleLabel;
  static String get noCycle => l10n.progressNoCycle;
  static String get dueDate => l10n.progressDueDate;
  static String get estimate => l10n.progressEstimate;
  static String get labels => l10n.progressLabels;
  static String get createdBy => l10n.progressCreatedBy;
  static String get createdAt => l10n.progressCreatedAt;
  static String get description => l10n.progressDescription;
  static String get reproSteps => l10n.progressReproSteps;
  static String get checklist => l10n.progressChecklist;
  static String get attachments => l10n.progressAttachments;
  static String get voice => l10n.progressVoice;
  static String get relations => l10n.progressRelations;
  static String get blockedBy => l10n.progressBlockedBy;
  static String get blocks => l10n.progressBlocks;
  static String get noRelations => l10n.progressNoRelations;
  static String get addRelation => l10n.progressAddRelation;
  static String get removeRelation => l10n.progressRemoveRelation;
  static String get removeRelationConfirm => l10n.progressRemoveRelationConfirm;
  static String get pickWorkItem => l10n.progressPickWorkItem;
  static String get searchWorkItems => l10n.progressSearchWorkItems;
  static String get noPickable => l10n.progressNoPickable;
  static String get comments => l10n.progressComments;
  static String get noComments => l10n.progressNoComments;
  static String get commentHint => l10n.progressCommentHint;
  static String get send => l10n.progressSend;
  static String get oneVoiceOnly => l10n.progressOneVoiceOnly;
  static String get edited => l10n.progressEdited;
  static String get viewerReadOnly => l10n.progressViewerReadOnly;

  static String get cancel => l10n.progressCancel;
  static String get confirm => l10n.progressConfirm;
  static String get save => l10n.progressSave;
  static String get editSheetTitle => l10n.progressEditSheetTitle;
  static String get handoverTitle => l10n.progressHandoverTitle;
  static String get handoverHint => l10n.progressHandoverHint;
  static String get saveFailed => l10n.progressSaveFailed;
  static String get commentFailed => l10n.progressCommentFailed;
  static String get relationFailed => l10n.progressRelationFailed;
  static String get noChanges => l10n.progressNoChanges;
  static String get uploading => l10n.progressUploading;

  static String get teamTitle => l10n.progressTeamTitle;
  static String get noTeamData => l10n.progressNoTeamData;

  static String stateGroup(StateGroup g) => switch (g) {
    StateGroup.backlog => l10n.progressStateBacklog,
    StateGroup.unstarted => l10n.progressStateUnstarted,
    StateGroup.started => l10n.progressStateStarted,
    StateGroup.completed => l10n.progressStateCompleted,
    StateGroup.cancelled => l10n.progressStateCancelled,
  };

  static String priorityLabel(Priority p) => switch (p) {
    Priority.urgent => l10n.progressPriorityUrgent,
    Priority.high => l10n.progressPriorityHigh,
    Priority.medium => l10n.progressPriorityMedium,
    Priority.low => l10n.progressPriorityLow,
  };

  static String kind(WorkItemKind k) => switch (k) {
    WorkItemKind.task => l10n.progressKindTask,
    WorkItemKind.bug => l10n.progressKindBug,
  };
}
