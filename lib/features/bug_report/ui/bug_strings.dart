import '../../../api/api_exception.dart';
import '../../../api/models.dart';
import '../../../ui/l10n.dart';
import '../../spaces/ui/state_views.dart';
import '../data/bug_report_models.dart';

/// Strings of the bug/task report form.
abstract final class BugStrings {
  static String get header => l10n.bugHeader;
  static String get kindBug => l10n.bugKindBug;
  static String get kindTask => l10n.bugKindTask;

  static String get project => l10n.bugProject;
  static String get noProjects => l10n.bugNoProjects;
  static String get membersLoading => l10n.bugMembersLoading;
  static String get membersFailed => l10n.bugMembersFailed;

  static String get title => l10n.bugTitle;
  static String get titleHint => l10n.bugTitleHint;
  static String get titleRequired => l10n.bugTitleRequired;
  static String get required => l10n.bugRequired;
  static String get titleTooLong => l10n.bugTitleTooLong;

  static String get assignee => l10n.bugAssignee;
  static String get noAssignee => l10n.bugNoAssignee;

  static String get priority => l10n.bugPriority;
  static String get priorityUrgent => l10n.bugPriorityUrgent;
  static String get priorityHigh => l10n.bugPriorityHigh;
  static String get priorityMedium => l10n.bugPriorityMedium;
  static String get priorityLow => l10n.bugPriorityLow;

  static String get description => l10n.bugDescription;
  static String get descriptionHint => l10n.bugDescriptionHint;
  static String get reproSteps => l10n.bugReproSteps;
  static String get reproStepsHint => l10n.bugReproStepsHint;
  static String get attachments => l10n.bugAttachments;

  static String get createInPlane => l10n.bugCreateInPlane;
  static String get createInPlaneHint => l10n.bugCreateInPlaneHint;
  static String get emailAssignee => l10n.bugEmailAssignee;
  static String get emailAssigneeHint => l10n.bugEmailAssigneeHint;

  static String get submitBug => l10n.bugSubmitBug;
  static String get submitTask => l10n.bugSubmitTask;
  static String get sending => l10n.bugSending;
  static String get waitUploads => l10n.bugWaitUploads;
  static String get attachmentFailed => l10n.bugAttachmentFailed;

  static String get created => l10n.bugCreated;
  static String get view => l10n.bugView;
  static String get dismiss => l10n.bugDismiss;
  static String get insertTranscript => l10n.bugInsertTranscript;

  static String get planeUnavailable => l10n.bugPlaneUnavailable;
  static String get validation => l10n.bugValidation;

  static String kindLabel(BugKind k) => switch (k) {
    BugKind.bug => kindBug,
    BugKind.task => kindTask,
  };

  static String priorityLabel(Priority p) => switch (p) {
    Priority.urgent => priorityUrgent,
    Priority.high => priorityHigh,
    Priority.medium => priorityMedium,
    Priority.low => priorityLow,
  };

  /// Message for a failed submit. Input is kept by the caller.
  static String errorMessage(ApiException e) => switch (e.code) {
    ErrorCode.planeUnavailable => planeUnavailable,
    ErrorCode.validationError => validation,
    _ => apiErrorMessage(e),
  };
}
