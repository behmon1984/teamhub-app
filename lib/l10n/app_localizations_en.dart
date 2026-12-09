// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'TeamHub';

  @override
  String get tabProgress => 'Progress';

  @override
  String get tabMessages => 'Messages';

  @override
  String get tabBug => 'Report bug';

  @override
  String get tabAi => 'AI';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String tabMessagesUnread(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Messages: $n unread messages',
      one: 'Messages: $n unread message',
    );
    return '$_temp0';
  }

  @override
  String get brandLockupLabel => 'Tarava · TeamHub';

  @override
  String percentValue(String value) {
    return '$value%';
  }

  @override
  String get decimalSeparator => '.';

  @override
  String dateTimeJoined(String date, String time) {
    return '$date, $time';
  }

  @override
  String get timeJustNow => 'Just now';

  @override
  String timeMinutesAgo(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n minutes ago',
      one: '$n minute ago',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n hours ago',
      one: '$n hour ago',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'Yesterday';

  @override
  String timeDaysAgo(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n days ago',
      one: '$n day ago',
    );
    return '$_temp0';
  }

  @override
  String sizeBytes(String n) {
    return '$n B';
  }

  @override
  String sizeKilobytes(String n) {
    return '$n KB';
  }

  @override
  String sizeMegabytes(String n) {
    return '$n MB';
  }

  @override
  String sizeGigabytes(String n) {
    return '$n GB';
  }

  @override
  String jalaliMonth(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'm1': 'Farvardin',
      'm2': 'Ordibehesht',
      'm3': 'Khordad',
      'm4': 'Tir',
      'm5': 'Mordad',
      'm6': 'Shahrivar',
      'm7': 'Mehr',
      'm8': 'Aban',
      'm9': 'Azar',
      'm10': 'Dey',
      'm11': 'Bahman',
      'm12': 'Esfand',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String weekdayName(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'd0': 'Saturday',
      'd1': 'Sunday',
      'd2': 'Monday',
      'd3': 'Tuesday',
      'd4': 'Wednesday',
      'd5': 'Thursday',
      'd6': 'Friday',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String weekdayLetter(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'd0': 'Sa',
      'd1': 'Su',
      'd2': 'Mo',
      'd3': 'Tu',
      'd4': 'We',
      'd5': 'Th',
      'd6': 'Fr',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get unexpectedErrorRetry =>
      'Something unexpected happened. Try again.';

  @override
  String get unexpectedError => 'Something unexpected happened.';

  @override
  String get authOtpInvalid => 'The code you entered is wrong.';

  @override
  String get authOtpExpired => 'The code has expired. Request a new one.';

  @override
  String get authInvitationInvalid =>
      'No invitation found for this account. Sign-in is by admin invitation only.';

  @override
  String get authMethodDisabled => 'This sign-in method is currently disabled.';

  @override
  String get authAttemptsExceeded =>
      'Too many failed attempts. Request a new code later.';

  @override
  String get authProviderUnavailable =>
      'A code cannot be sent right now. Try again shortly.';

  @override
  String get authEmailChangeNotAllowed =>
      'The account email cannot be changed.';

  @override
  String get authRateLimited => 'Too many requests. Try again shortly.';

  @override
  String authRateLimitedSeconds(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Too many requests. Try again in $n seconds.',
      one: 'Too many requests. Try again in $n second.',
    );
    return '$_temp0';
  }

  @override
  String get authValidation => 'The information you entered is not valid.';

  @override
  String get authNotFound => 'Not found or no access.';

  @override
  String get authSessionInvalid => 'Your session is not valid. Sign in again.';

  @override
  String get authForbidden => 'You do not have access.';

  @override
  String get authNetwork => 'No internet connection.';

  @override
  String get loginInviteOnly => 'Sign-in is by admin invitation only';

  @override
  String get loginEnterEmail => 'Enter your email.';

  @override
  String get loginEnterPhone => 'Enter your mobile number.';

  @override
  String loginCodeSentEmail(String email) {
    return 'Enter the code sent to $email. Check your inbox and spam folder.';
  }

  @override
  String loginCodeSentPhone(String phone) {
    return 'Enter the code sent to $phone.';
  }

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginPhoneLabel => 'Mobile number';

  @override
  String get loginSendCode => 'Send code';

  @override
  String loginSendCodeCountdown(String n) {
    return 'Send code ($n)';
  }

  @override
  String get loginCodeLabel => 'Verification code';

  @override
  String get loginSubmit => 'Sign in';

  @override
  String get loginChangeEmail => 'Change email';

  @override
  String get loginChangePhone => 'Change number';

  @override
  String get loginResend => 'Resend';

  @override
  String loginResendCountdown(String n) {
    return 'Resend ($n)';
  }

  @override
  String get loginPhoneHint => '09121234567';

  @override
  String get loginInvalidEmail =>
      'That email is not valid. Example: name@example.com';

  @override
  String get loginInvalidPhone =>
      'That mobile number is not valid. Example: 09121234567';

  @override
  String get loginCodeLength => 'The code must be 4 to 8 digits.';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountRetry => 'Try again';

  @override
  String get accountNameLength => 'Name must be 1 to 100 characters.';

  @override
  String get accountSaved => 'Saved.';

  @override
  String get accountProfile => 'Profile';

  @override
  String get accountPhone => 'Mobile number';

  @override
  String get accountEmail => 'Email';

  @override
  String get accountName => 'Name';

  @override
  String get accountSave => 'Save';

  @override
  String get accountTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get accountLanguage => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePersian => 'فارسی';

  @override
  String get sessionRevokeTitle => 'Sign out device';

  @override
  String sessionRevokeConfirm(String device) {
    return 'End the session on “$device”?';
  }

  @override
  String get sessionCancel => 'Cancel';

  @override
  String get sessionClose => 'End session';

  @override
  String get sessionUnknownDevice => 'Unknown device';

  @override
  String get sessionsTitle => 'Signed-in devices';

  @override
  String get sessionsEmpty => 'No devices.';

  @override
  String get sessionThisDevice => 'This device';

  @override
  String get sessionRevokeTooltip => 'Sign out this device';

  @override
  String get adminEntryTitle => 'Administration';

  @override
  String get adminEntryProjects => 'Manage projects';

  @override
  String get adminEntrySubtitle => 'Create, edit and delete space projects';

  @override
  String get adminPageTitle => 'Manage projects';

  @override
  String get adminNotAllowed =>
      'This section is only available to the super admin.';

  @override
  String get adminSpaceLabel => 'Space';

  @override
  String get adminNoSpaces => 'There are no spaces.';

  @override
  String get adminEmpty => 'No projects in this space yet.';

  @override
  String get adminNewProject => 'New project';

  @override
  String get adminHiddenBadge => 'Hidden';

  @override
  String get adminPlaneBadge => 'Linked to Plane';

  @override
  String get adminEdit => 'Edit';

  @override
  String get adminDelete => 'Delete';

  @override
  String get adminMenuTooltip => 'Options';

  @override
  String get adminFormCreateTitle => 'New project';

  @override
  String get adminFormEditTitle => 'Edit project';

  @override
  String get adminFieldName => 'Project name';

  @override
  String get adminFieldDescription => 'Description (optional)';

  @override
  String get adminFieldPlane => 'Plane project ID (optional)';

  @override
  String get adminHiddenTitle => 'Hidden project';

  @override
  String get adminHiddenHelp =>
      'Only selected members and the super admin can see it. Other space members cannot see the project.';

  @override
  String get adminMembersTitle => 'Project members';

  @override
  String get adminMembersEmpty => 'This space has no members.';

  @override
  String get adminMembersLoadFailed =>
      'Could not load members. Saving will not change the current members.';

  @override
  String get adminSave => 'Save';

  @override
  String get adminCreate => 'Create project';

  @override
  String get adminCancel => 'Cancel';

  @override
  String get adminRetry => 'Try again';

  @override
  String get adminNameRequired => 'Project name is required.';

  @override
  String get adminNameTooLong => 'Project name can be at most 80 characters.';

  @override
  String get adminCreated => 'Project created.';

  @override
  String get adminUpdated => 'Changes saved.';

  @override
  String get adminDeleted => 'Project deleted.';

  @override
  String get adminDeleteTitle => 'Delete project';

  @override
  String get adminDeleteConfirm => 'Delete';

  @override
  String get adminConflict =>
      'This project cannot be deleted right now. Check its status and try again.';

  @override
  String adminDeleteBody(String name) {
    return 'Delete the project “$name”? Once deleted it no longer appears in the project list.';
  }

  @override
  String get aiSubtitle => 'Connect Claude to TeamHub through the MCP server';

  @override
  String get aiHowToTitle => 'Connect Claude';

  @override
  String get aiServerUrl => 'MCP server URL';

  @override
  String get aiTransport => 'Transport';

  @override
  String get aiAuthHeader => 'Authentication header';

  @override
  String get aiCopyUrl => 'Copy URL';

  @override
  String get aiCopyHeader => 'Copy header';

  @override
  String get aiCopied => 'Copied';

  @override
  String get aiToolsTitle => 'Tools';

  @override
  String get aiWriteToolsNote =>
      'Write tools are recorded in the sync event list.';

  @override
  String get aiStepsTitle => 'Steps';

  @override
  String get aiStep1 =>
      'Create a new token and copy its value. The token is shown only once.';

  @override
  String get aiStep2 =>
      'In Claude, go to Settings → Connectors and choose Add custom connector.';

  @override
  String get aiStep3 => 'Enter the server URL above in the address field.';

  @override
  String get aiStep4 =>
      'Enter the token as a Bearer token: the Authorization header with the value Bearer followed by the token.';

  @override
  String get aiTokensTitle => 'MCP tokens';

  @override
  String get aiNewToken => 'New token';

  @override
  String get aiNoTokens => 'You have no MCP tokens yet.';

  @override
  String get aiTokenPrefix => 'Prefix';

  @override
  String get aiCreatedAt => 'Created';

  @override
  String get aiLastUsed => 'Last used';

  @override
  String get aiNeverUsed => 'Never';

  @override
  String get aiExpiresAt => 'Expires';

  @override
  String get aiNoExpiry => 'No expiry date';

  @override
  String get aiRevoke => 'Revoke';

  @override
  String get aiRevokeTitle => 'Revoke token';

  @override
  String get aiRevokeConfirm => 'Revoke this token?';

  @override
  String get aiRevoked => 'Token revoked';

  @override
  String get aiCancel => 'Cancel';

  @override
  String get aiCreate => 'Create';

  @override
  String get aiClose => 'Close';

  @override
  String get aiTokenNameLabel => 'Token name';

  @override
  String get aiTokenNameHint => 'e.g. claude-desktop';

  @override
  String get aiTokenNameRequired => 'Enter a token name';

  @override
  String get aiExpiryLabel => 'Expiry';

  @override
  String get aiExpiry30 => '30 days';

  @override
  String get aiExpiry90 => '90 days';

  @override
  String get aiExpiry365 => '1 year';

  @override
  String get aiTokenCreatedTitle => 'Token created';

  @override
  String get aiSecretWarning => 'This token is shown only once.';

  @override
  String get aiCopyToken => 'Copy token';

  @override
  String get mcpTokenPlaceholder => 'token';

  @override
  String get bugHeader => 'Quick entry';

  @override
  String get bugKindBug => 'New bug report';

  @override
  String get bugKindTask => 'New project task';

  @override
  String get bugProject => 'Project';

  @override
  String get bugNoProjects => 'There are no projects in this space';

  @override
  String get bugMembersLoading => 'Loading project members…';

  @override
  String get bugMembersFailed => 'Could not load members';

  @override
  String get bugTitle => 'Title';

  @override
  String get bugTitleHint =>
      'e.g. Live gold price missing from the main widget';

  @override
  String get bugTitleRequired => 'Title is required';

  @override
  String get bugRequired => 'Required';

  @override
  String get bugTitleTooLong => 'At most 200 characters allowed';

  @override
  String get bugAssignee => 'Assignee';

  @override
  String get bugNoAssignee => 'Unassigned';

  @override
  String get bugPriority => 'Priority';

  @override
  String get bugPriorityUrgent => 'Urgent';

  @override
  String get bugPriorityHigh => 'High';

  @override
  String get bugPriorityMedium => 'Medium';

  @override
  String get bugPriorityLow => 'Low';

  @override
  String get bugDescription => 'Description';

  @override
  String get bugDescriptionHint => 'Describe the problem or the work';

  @override
  String get bugReproSteps => 'Steps to reproduce';

  @override
  String get bugReproStepsHint => '1. … 2. …';

  @override
  String get bugAttachments => 'Attachments and voice';

  @override
  String get bugCreateInPlane => 'Create work item in Plane';

  @override
  String get bugCreateInPlaneHint => 'Add to the team\'s active cycle';

  @override
  String get bugEmailAssignee => 'Quick email notification';

  @override
  String get bugEmailAssigneeHint => 'Email the task assignee';

  @override
  String get bugSubmitBug => 'Submit bug and sync with Plane';

  @override
  String get bugSubmitTask => 'Submit task and sync with Plane';

  @override
  String get bugSending => 'Sending…';

  @override
  String get bugWaitUploads => 'Wait for the attachments to finish uploading';

  @override
  String get bugAttachmentFailed =>
      'One or more attachments failed to upload; remove them or try again';

  @override
  String get bugCreated => 'Item created';

  @override
  String get bugView => 'View';

  @override
  String get bugDismiss => 'Close';

  @override
  String get bugInsertTranscript => 'Insert into text';

  @override
  String get bugPlaneUnavailable =>
      'Plane is unavailable; try again. Your input was kept';

  @override
  String get bugValidation => 'Some form values are not valid';

  @override
  String get mediaFileTooLarge => 'The file is larger than 10 MB';

  @override
  String get mediaNotFound => 'Not found or no access';

  @override
  String get mediaVoiceTooLong => 'The voice note is longer than 5 minutes';

  @override
  String get mediaUnsupportedMedia => 'This file type is not supported';

  @override
  String get mediaOffline =>
      'Could not reach the server. Check your internet connection';

  @override
  String get mediaRateLimited => 'Too many requests; try again shortly';

  @override
  String get mediaSessionExpired => 'Your session has expired; sign in again';

  @override
  String get mediaGeneric => 'Something went wrong; try again';

  @override
  String get mediaAttach => 'Add attachment';

  @override
  String get mediaAttachImage => 'Image';

  @override
  String get mediaAttachVideo => 'Video';

  @override
  String get mediaAttachAudio => 'Audio file';

  @override
  String get mediaAttachFile => 'File';

  @override
  String get mediaAttachLimit => 'You can attach at most 10 files';

  @override
  String get mediaRemove => 'Remove';

  @override
  String get mediaRetry => 'Try again';

  @override
  String get mediaUploading => 'Uploading…';

  @override
  String get mediaUploaded => 'Uploaded';

  @override
  String get mediaCancel => 'Cancel';

  @override
  String get mediaStartRecording => 'Record voice note';

  @override
  String get mediaStopRecording => 'Finish recording';

  @override
  String get mediaCancelRecording => 'Cancel recording';

  @override
  String get mediaRecording => 'Recording';

  @override
  String get mediaSendingVoice => 'Sending voice note…';

  @override
  String get mediaRecordingTooShort => 'The recording was too short';

  @override
  String get mediaMicTitle => 'Microphone access';

  @override
  String get mediaMicExplain =>
      'TeamHub needs your phone\'s microphone to record voice notes. Audio is captured only while recording and is kept together with its transcript.';

  @override
  String get mediaMicContinue => 'Continue';

  @override
  String get mediaMicDenied =>
      'Microphone access was not granted. Allow it in your device or browser settings.';

  @override
  String get mediaRecordFailed => 'Could not record audio';

  @override
  String get mediaPlay => 'Play';

  @override
  String get mediaPause => 'Pause';

  @override
  String get mediaPlayFailed => 'Could not play the voice note';

  @override
  String get mediaInsertTranscript => 'Insert into text';

  @override
  String get mediaTranscript => 'Transcript';

  @override
  String get mediaStillConverting => 'Still transcribing…';

  @override
  String get mediaNoTranscript => 'No speech was detected';

  @override
  String get mediaStatusQueued => 'Queued';

  @override
  String get mediaStatusProcessing => 'Transcribing';

  @override
  String get mediaStatusDone => 'Ready';

  @override
  String get mediaStatusFailed => 'Error';

  @override
  String get mediaVoiceNote => 'Voice note';

  @override
  String get mediaDemoTitle => 'Media test (development only)';

  @override
  String get mediaDemoHint => 'Write some text…';

  @override
  String get voiceErrorTimeout => 'Transcription took too long';

  @override
  String get voiceErrorUnavailable =>
      'The transcription service is unavailable right now';

  @override
  String get voiceErrorUnreadable => 'The audio file could not be read';

  @override
  String get voiceErrorTooLarge => 'The audio file is too large';

  @override
  String get voiceErrorGone => 'The audio file is no longer available';

  @override
  String get voiceErrorGeneric => 'Transcription failed';

  @override
  String get messagesChannelsTitle => 'Chats';

  @override
  String get messagesNoChannels => 'There are no channels yet.';

  @override
  String get messagesChannelFallbackTitle => 'Chat';

  @override
  String get messagesGeneralChannel => 'General';

  @override
  String get messagesProjectChannel => 'Project';

  @override
  String get messagesNoMessagesYet => 'No messages yet. Write the first one.';

  @override
  String get messagesNoThreadReplies => 'No replies yet.';

  @override
  String get messagesNoLastMessage => 'No messages';

  @override
  String get messagesLastMessage => 'Last message';

  @override
  String get messagesToday => 'Today';

  @override
  String get messagesYesterday => 'Yesterday';

  @override
  String get messagesDeleted => 'This message was deleted';

  @override
  String get messagesEdited => 'edited';

  @override
  String get messagesMe => 'me';

  @override
  String get messagesReplies => 'Replies';

  @override
  String get messagesReplySingle => 'Reply';

  @override
  String get messagesLoadOlderFailed => 'Could not load earlier messages';

  @override
  String get messagesLoadingOlder => 'Loading…';

  @override
  String get messagesThreadTitle => 'Thread';

  @override
  String get messagesThreadParent => 'Original message';

  @override
  String get messagesHint => 'Write a message...';

  @override
  String get messagesHintTask => 'Task title and details...';

  @override
  String get messagesHintBug =>
      'Bug description, unexpected behaviour and logs...';

  @override
  String get messagesHintReply => 'Write a reply...';

  @override
  String get messagesKindChat => 'Chat';

  @override
  String get messagesKindTask => 'Task';

  @override
  String get messagesKindBug => 'Bug';

  @override
  String get messagesSend => 'Send';

  @override
  String get messagesSendFailed => 'Could not send the message';

  @override
  String get messagesUploadInProgress =>
      'Wait for the attachments to finish uploading';

  @override
  String get messagesViewerReadOnly => 'You are a viewer and can only read.';

  @override
  String get messagesActionCopy => 'Copy text';

  @override
  String get messagesActionEdit => 'Edit';

  @override
  String get messagesActionDelete => 'Delete';

  @override
  String get messagesActionReply => 'Reply in thread';

  @override
  String get messagesActionConvert => 'Convert to task';

  @override
  String get messagesCopied => 'Text copied';

  @override
  String get messagesDeleteConfirm => 'Delete this message?';

  @override
  String get messagesCancel => 'Cancel';

  @override
  String get messagesSave => 'Save';

  @override
  String get messagesConvertTitle => 'Convert message to work item';

  @override
  String get messagesConvertTitleField => 'Title';

  @override
  String get messagesConvertTask => 'Task';

  @override
  String get messagesConvertBug => 'Bug';

  @override
  String get messagesConvertCreate => 'Create';

  @override
  String get messagesConvertDone => 'Work item created';

  @override
  String get messagesConvertConflict =>
      'This message has already been converted';

  @override
  String get messagesConvertPlaneDown =>
      'Plane is unavailable; try again later';

  @override
  String get messagesOpenWorkItem => 'View';

  @override
  String get messagesAttachment => 'Attachment';

  @override
  String get messagesImageFailed => 'Could not load the image';

  @override
  String get messagesStateBacklog => 'Backlog';

  @override
  String get messagesStateUnstarted => 'Not started';

  @override
  String get messagesStateStarted => 'In progress';

  @override
  String get messagesStateCompleted => 'Done';

  @override
  String get messagesStateCancelled => 'Cancelled';

  @override
  String get messagesPriorityUrgent => 'Urgent';

  @override
  String get messagesPriorityHigh => 'High priority';

  @override
  String get messagesPriorityMedium => 'Medium priority';

  @override
  String get messagesPriorityLow => 'Low priority';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsBellTooltip => 'Notifications';

  @override
  String get notificationsMarkAllRead => 'Mark all read';

  @override
  String get notificationsEmpty => 'No notifications';

  @override
  String get notificationsLoadMore => 'Show more';

  @override
  String get notificationsPreferences => 'Notification settings';

  @override
  String get notificationsActionFailed => 'That did not work. Try again';

  @override
  String get notificationsPrefsTitle => 'Notification settings';

  @override
  String get notificationsChannelsSection => 'Delivery';

  @override
  String get notificationsEventsSection => 'Events';

  @override
  String get notificationsInApp => 'In-app notifications';

  @override
  String get notificationsInAppHint => 'Show in the notification centre';

  @override
  String get notificationsEmail => 'Email';

  @override
  String get notificationsEmailHint => 'Send notifications to your email';

  @override
  String get notificationsWebPush => 'Browser notifications';

  @override
  String get notificationsWebPushHint => 'Show notifications in the browser';

  @override
  String get notificationsSave => 'Save';

  @override
  String get notificationsSaved => 'Settings saved';

  @override
  String get notificationsEnableBrowserPush => 'Enable browser notifications';

  @override
  String get notificationsBrowserPushDone => 'Browser notifications enabled';

  @override
  String get notificationsBrowserPushDenied =>
      'The browser did not allow notifications';

  @override
  String get notificationsBrowserPushUnavailable =>
      'Browser notifications are not enabled on this server';

  @override
  String get notificationsBrowserPushFailed =>
      'Could not enable browser notifications';

  @override
  String get eventMention => 'Mentions';

  @override
  String get eventAssigned => 'Work assigned to me';

  @override
  String get eventStatusChanged => 'Work status changes';

  @override
  String get eventComment => 'New comment';

  @override
  String get eventBugReported => 'Bug report';

  @override
  String get eventHandover => 'Handover';

  @override
  String get eventDigest => 'Periodic digest';

  @override
  String get eventVoiceFailed => 'Transcription failure';

  @override
  String get eventUnknown => 'Notification';

  @override
  String get progressDashboardTitle => 'Progress';

  @override
  String get progressKpiOpenBugs => 'Open bugs';

  @override
  String get progressKpiOpenTasks => 'Open tasks';

  @override
  String get progressKpiDoneThisWeek => 'Done this week';

  @override
  String get progressKpiOverdue => 'Overdue';

  @override
  String get progressKpiUnassigned => 'Unassigned';

  @override
  String get progressActiveProjects => 'Active projects';

  @override
  String get progressNoProjects => 'No projects in this space yet';

  @override
  String get progressCycleProgress => 'Cycle progress';

  @override
  String get progressCycle => 'Cycle';

  @override
  String get progressSyncOk => 'In sync with Plane';

  @override
  String get progressSyncLagging => 'Plane sync is slow';

  @override
  String get progressSyncDown => 'Connection to Plane is down';

  @override
  String get progressLastSync => 'Last sync';

  @override
  String get progressNewFeatures => 'Recently completed features';

  @override
  String get progressFixedBugs => 'Fixed bugs';

  @override
  String get progressReports => 'Reports';

  @override
  String get progressWorkItems => 'Work items';

  @override
  String get progressNoWorkItems => 'No work items match these filters';

  @override
  String get progressFilterAll => 'All';

  @override
  String get progressFilterMine => 'Mine';

  @override
  String get progressFilterAnyone => 'All members';

  @override
  String get progressFilterKindTask => 'Task';

  @override
  String get progressFilterKindBug => 'Bug';

  @override
  String get progressFilterState => 'State';

  @override
  String get progressFilterPriority => 'Priority';

  @override
  String get progressFilterAssignee => 'Assignee';

  @override
  String get progressLoadMore => 'Load more';

  @override
  String get progressLoadMoreFailed => 'Could not load more';

  @override
  String get progressTeamPlanning => 'Team planning';

  @override
  String get progressTaskTitle => 'Work item details';

  @override
  String get progressEdit => 'Edit';

  @override
  String get progressState => 'State';

  @override
  String get progressPriority => 'Priority';

  @override
  String get progressAssignee => 'Assignee';

  @override
  String get progressUnassigned => 'Unassigned';

  @override
  String get progressCycleLabel => 'Cycle';

  @override
  String get progressNoCycle => 'No cycle';

  @override
  String get progressDueDate => 'Due date';

  @override
  String get progressEstimate => 'Estimate';

  @override
  String get progressLabels => 'Labels';

  @override
  String get progressCreatedBy => 'Created by';

  @override
  String get progressCreatedAt => 'Created';

  @override
  String get progressDescription => 'Description';

  @override
  String get progressReproSteps => 'Steps to reproduce';

  @override
  String get progressChecklist => 'Checklist';

  @override
  String get progressAttachments => 'Attachments';

  @override
  String get progressVoice => 'Voice note';

  @override
  String get progressRelations => 'Dependencies';

  @override
  String get progressBlockedBy => 'Blocked by';

  @override
  String get progressBlocks => 'Blocks';

  @override
  String get progressNoRelations => 'No dependencies';

  @override
  String get progressAddRelation => 'Add dependency';

  @override
  String get progressRemoveRelation => 'Remove dependency';

  @override
  String get progressRemoveRelationConfirm => 'Remove this dependency?';

  @override
  String get progressPickWorkItem => 'Choose a work item';

  @override
  String get progressSearchWorkItems => 'Search work item titles';

  @override
  String get progressNoPickable => 'No other work item to choose';

  @override
  String get progressComments => 'Discussion';

  @override
  String get progressNoComments => 'No comments yet';

  @override
  String get progressCommentHint => 'Write a comment…';

  @override
  String get progressSend => 'Send';

  @override
  String get progressOneVoiceOnly =>
      'Each comment can have only one voice note';

  @override
  String get progressEdited => 'edited';

  @override
  String get progressViewerReadOnly => 'Your role is read-only';

  @override
  String get progressCancel => 'Cancel';

  @override
  String get progressConfirm => 'Confirm';

  @override
  String get progressSave => 'Save';

  @override
  String get progressEditSheetTitle => 'Edit and reassign';

  @override
  String get progressHandoverTitle => 'Handover note (optional)';

  @override
  String get progressHandoverHint => 'Describe what you are handing over…';

  @override
  String get progressSaveFailed => 'Could not save; the changes were reverted';

  @override
  String get progressCommentFailed => 'Could not send the comment';

  @override
  String get progressRelationFailed => 'Could not change the dependency';

  @override
  String get progressNoChanges => 'Nothing changed';

  @override
  String get progressUploading => 'Uploading file…';

  @override
  String get progressTeamTitle => 'Team planning';

  @override
  String get progressNoTeamData => 'Nothing to show';

  @override
  String progressDoneOfTotal(num count, String done, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$done of $total items',
      one: '$done of $total item',
    );
    return '$_temp0';
  }

  @override
  String progressPercentComplete(String percent) {
    return '$percent complete';
  }

  @override
  String progressActiveCount(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n active items',
      one: '$n active item',
    );
    return '$_temp0';
  }

  @override
  String progressWorkloadShare(String percent) {
    return 'Share of active work: $percent';
  }

  @override
  String progressPointsValue(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n points',
      one: '$n point',
    );
    return '$_temp0';
  }

  @override
  String get progressStateBacklog => 'Backlog';

  @override
  String get progressStateUnstarted => 'Not started';

  @override
  String get progressStateStarted => 'In progress';

  @override
  String get progressStateCompleted => 'Done';

  @override
  String get progressStateCancelled => 'Cancelled';

  @override
  String get progressPriorityUrgent => 'Urgent';

  @override
  String get progressPriorityHigh => 'High';

  @override
  String get progressPriorityMedium => 'Medium';

  @override
  String get progressPriorityLow => 'Low';

  @override
  String get progressKindTask => 'Task';

  @override
  String get progressKindBug => 'Bug';

  @override
  String get reportsTitle => 'Reports';

  @override
  String get reportsSubtitle =>
      'Weekly report, project progress and sync events';

  @override
  String reportsWeekStarting(String date) {
    return 'Week starting $date';
  }

  @override
  String get reportsNoSpace => 'No workspace selected.';

  @override
  String get reportsRetry => 'Try again';

  @override
  String get reportsSyncTitle => 'Sync status';

  @override
  String get reportsSyncOk => 'In sync';

  @override
  String get reportsSyncLagging => 'Lagging';

  @override
  String get reportsSyncDown => 'Down';

  @override
  String get reportsLastWebhook => 'Last webhook';

  @override
  String get reportsLastReconcile => 'Last reconcile';

  @override
  String get reportsPendingEvents => 'Pending events';

  @override
  String get reportsNever => 'Never';

  @override
  String get reportsKpiTitle => 'Indicators';

  @override
  String get reportsKpiOpenBugs => 'Open bugs';

  @override
  String get reportsKpiOpenTasks => 'Open tasks';

  @override
  String get reportsKpiDoneThisWeek => 'Done this week';

  @override
  String get reportsKpiOverdue => 'Overdue';

  @override
  String get reportsKpiUnassigned => 'Unassigned';

  @override
  String get reportsProgressTitle => 'Project progress';

  @override
  String get reportsNoProjects => 'No projects to show.';

  @override
  String reportsDoneOfTotal(String done, String total) {
    return '$done of $total';
  }

  @override
  String get reportsDigestTitle => 'Weekly project report';

  @override
  String get reportsCompleted => 'Completed';

  @override
  String get reportsOpened => 'Opened';

  @override
  String get reportsOverdue => 'Overdue';

  @override
  String get reportsNothing => 'Nothing here';

  @override
  String get reportsEventsTitle => 'Sync events';

  @override
  String get reportsNoEvents => 'No events yet.';

  @override
  String get reportsLoadMore => 'Show more';

  @override
  String get reportsLoadMoreFailed => 'Could not load more events';

  @override
  String get reportsSourcePlaneWebhook => 'Plane webhook';

  @override
  String get reportsSourceReconcile => 'Reconcile';

  @override
  String get reportsSourceMcp => 'MCP';

  @override
  String get reportsSourceSystem => 'System';

  @override
  String get reportsSourceStt => 'Speech to text';

  @override
  String get reportsStateBacklog => 'Backlog';

  @override
  String get reportsStateUnstarted => 'Not started';

  @override
  String get reportsStateStarted => 'In progress';

  @override
  String get reportsStateCompleted => 'Completed';

  @override
  String get reportsStateCancelled => 'Cancelled';

  @override
  String get spacesNoSpaces =>
      'You are not a member of any space yet. Ask an admin to invite you.';

  @override
  String get spacesLogout => 'Sign out';

  @override
  String get spacesRetry => 'Try again';

  @override
  String get spacesSwitchSpace => 'Switch space';

  @override
  String get spacesSpaceSheetTitle => 'Workspace';

  @override
  String get spacesNotFound => 'Not found or no access';

  @override
  String get spacesForbidden => 'You do not have access';

  @override
  String get spacesNetwork => 'No internet connection';

  @override
  String get spacesGeneric => 'Something went wrong';

  @override
  String get spacesRoleAdmin => 'Admin';

  @override
  String get spacesRoleMember => 'Member';

  @override
  String get spacesRoleViewer => 'Viewer';

  @override
  String get notesTitle => 'Notes and to-dos';

  @override
  String get notesActionTooltip => 'Notes and to-dos';

  @override
  String get notesTodosTitle => 'My daily to-dos';

  @override
  String get notesNotesTitle => 'Notebook';

  @override
  String get notesAddTodo => 'Add to-do';

  @override
  String get notesTodoHint => 'New to-do…';

  @override
  String get notesNoTodos => 'Nothing planned for this day';

  @override
  String get notesNoNotes => 'You have no notes';

  @override
  String get notesToday => 'Today';

  @override
  String get notesPrevWeek => 'Previous week';

  @override
  String get notesNextWeek => 'Next week';

  @override
  String get notesEdit => 'Edit';

  @override
  String get notesDelete => 'Delete';

  @override
  String get notesMoveDay => 'Move to another day';

  @override
  String get notesSave => 'Save';

  @override
  String get notesCancel => 'Cancel';

  @override
  String get notesNewNote => 'New note';

  @override
  String get notesEditNote => 'Edit note';

  @override
  String get notesNoteTitleHint => 'Title (optional)';

  @override
  String get notesNoteBodyHint => 'Note text…';

  @override
  String get notesToTask => 'Convert to task';

  @override
  String get notesChooseProject => 'Project';

  @override
  String get notesKind => 'Type';

  @override
  String get notesKindTask => 'Task';

  @override
  String get notesKindBug => 'Bug';

  @override
  String get notesCreate => 'Create';

  @override
  String get notesCreated => 'Created:';

  @override
  String get notesOpenWorkItem => 'View';

  @override
  String get notesNoProjects => 'No project to choose';

  @override
  String get notesFailed => 'That did not work. Try again';

  @override
  String get notesLoadMore => 'Show more';

  @override
  String get notesConfirmDelete => 'Delete?';

  @override
  String get missingApiUrl =>
      'This build has no server address. Rebuild the app with --dart-define=TEAMHUB_API_URL=https://your-server';
}
