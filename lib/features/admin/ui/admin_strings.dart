import '../../../ui/l10n.dart';

/// Strings of the superadmin project management screens.
abstract final class AdminStrings {
  static String get entryTitle => l10n.adminEntryTitle;
  static String get entryProjects => l10n.adminEntryProjects;
  static String get entrySubtitle => l10n.adminEntrySubtitle;

  static String get pageTitle => l10n.adminPageTitle;
  static String get notAllowed => l10n.adminNotAllowed;
  static String get spaceLabel => l10n.adminSpaceLabel;
  static String get noSpaces => l10n.adminNoSpaces;
  static String get empty => l10n.adminEmpty;
  static String get newProject => l10n.adminNewProject;
  static String get hiddenBadge => l10n.adminHiddenBadge;
  static String get planeBadge => l10n.adminPlaneBadge;
  static String get edit => l10n.adminEdit;
  static String get delete => l10n.adminDelete;
  static String get menuTooltip => l10n.adminMenuTooltip;

  static String get formCreateTitle => l10n.adminFormCreateTitle;
  static String get formEditTitle => l10n.adminFormEditTitle;
  static String get fieldName => l10n.adminFieldName;
  static String get fieldDescription => l10n.adminFieldDescription;
  static String get fieldPlane => l10n.adminFieldPlane;
  static String get hiddenTitle => l10n.adminHiddenTitle;
  static String get hiddenHelp => l10n.adminHiddenHelp;
  static String get membersTitle => l10n.adminMembersTitle;
  static String get membersEmpty => l10n.adminMembersEmpty;
  static String get membersLoadFailed => l10n.adminMembersLoadFailed;
  static String get save => l10n.adminSave;
  static String get create => l10n.adminCreate;
  static String get cancel => l10n.adminCancel;
  static String get retry => l10n.adminRetry;
  static String get nameRequired => l10n.adminNameRequired;
  static String get nameTooLong => l10n.adminNameTooLong;

  static String get created => l10n.adminCreated;
  static String get updated => l10n.adminUpdated;
  static String get deleted => l10n.adminDeleted;

  static String get deleteTitle => l10n.adminDeleteTitle;
  static String get deleteConfirm => l10n.adminDeleteConfirm;
  static String get conflict => l10n.adminConflict;

  static String deleteBody(String name) => l10n.adminDeleteBody(name);
}
