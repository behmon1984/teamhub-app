import '../../../api/api_exception.dart';
import '../../../api/models.dart';
import '../../../ui/l10n.dart';
import '../../spaces/ui/state_views.dart';
import '../data/models.dart';

/// Strings of the messages feature.
abstract final class MessagesStrings {
  static String get channelsTitle => l10n.messagesChannelsTitle;
  static String get noChannels => l10n.messagesNoChannels;
  static String get channelFallbackTitle => l10n.messagesChannelFallbackTitle;
  static String get generalChannel => l10n.messagesGeneralChannel;
  static String get projectChannel => l10n.messagesProjectChannel;
  static String get noMessagesYet => l10n.messagesNoMessagesYet;
  static String get noThreadReplies => l10n.messagesNoThreadReplies;
  static String get noLastMessage => l10n.messagesNoLastMessage;
  static String get lastMessage => l10n.messagesLastMessage;

  static String get today => l10n.messagesToday;
  static String get yesterday => l10n.messagesYesterday;

  static String get deleted => l10n.messagesDeleted;
  static String get edited => l10n.messagesEdited;
  static String get me => l10n.messagesMe;
  static String get replies => l10n.messagesReplies;
  static String get replySingle => l10n.messagesReplySingle;
  static String get loadOlderFailed => l10n.messagesLoadOlderFailed;
  static String get loadingOlder => l10n.messagesLoadingOlder;

  static String get threadTitle => l10n.messagesThreadTitle;
  static String get threadParent => l10n.messagesThreadParent;

  static String get hint => l10n.messagesHint;
  static String get hintTask => l10n.messagesHintTask;
  static String get hintBug => l10n.messagesHintBug;
  static String get hintReply => l10n.messagesHintReply;
  static String get kindChat => l10n.messagesKindChat;
  static String get kindTask => l10n.messagesKindTask;
  static String get kindBug => l10n.messagesKindBug;
  static String get send => l10n.messagesSend;
  static String get sendFailed => l10n.messagesSendFailed;
  static String get uploadInProgress => l10n.messagesUploadInProgress;
  static String get viewerReadOnly => l10n.messagesViewerReadOnly;

  static String get actionCopy => l10n.messagesActionCopy;
  static String get actionEdit => l10n.messagesActionEdit;
  static String get actionDelete => l10n.messagesActionDelete;
  static String get actionReply => l10n.messagesActionReply;
  static String get actionConvert => l10n.messagesActionConvert;
  static String get copied => l10n.messagesCopied;
  static String get deleteConfirm => l10n.messagesDeleteConfirm;
  static String get cancel => l10n.messagesCancel;
  static String get save => l10n.messagesSave;

  static String get convertTitle => l10n.messagesConvertTitle;
  static String get convertTitleField => l10n.messagesConvertTitleField;
  static String get convertTask => l10n.messagesConvertTask;
  static String get convertBug => l10n.messagesConvertBug;
  static String get convertCreate => l10n.messagesConvertCreate;
  static String get convertDone => l10n.messagesConvertDone;
  static String get convertConflict => l10n.messagesConvertConflict;
  static String get convertPlaneDown => l10n.messagesConvertPlaneDown;
  static String get openWorkItem => l10n.messagesOpenWorkItem;

  static String get attachment => l10n.messagesAttachment;
  static String get imageFailed => l10n.messagesImageFailed;

  static String kindLabel(MessageKind k) => switch (k) {
    MessageKind.chat => kindChat,
    MessageKind.task => kindTask,
    MessageKind.bug => kindBug,
  };

  static String stateLabel(MessageStateGroup g) => switch (g) {
    MessageStateGroup.backlog => l10n.messagesStateBacklog,
    MessageStateGroup.unstarted => l10n.messagesStateUnstarted,
    MessageStateGroup.started => l10n.messagesStateStarted,
    MessageStateGroup.completed => l10n.messagesStateCompleted,
    MessageStateGroup.cancelled => l10n.messagesStateCancelled,
  };

  static String priorityLabel(MessagePriority p) => switch (p) {
    MessagePriority.urgent => l10n.messagesPriorityUrgent,
    MessagePriority.high => l10n.messagesPriorityHigh,
    MessagePriority.medium => l10n.messagesPriorityMedium,
    MessagePriority.low => l10n.messagesPriorityLow,
  };

  static String mentionHint(String name) => '@$name';
}

/// Message for an error of a message action (adds the conflict and
/// Plane-unavailable cases to [apiErrorMessage]).
String messageActionError(Object error) {
  if (error is ApiException) {
    if (error.status == 409 || error.code == ErrorCode.conflict) {
      return MessagesStrings.convertConflict;
    }
    if (error.status == 502 || error.code == ErrorCode.planeUnavailable) {
      return MessagesStrings.convertPlaneDown;
    }
  }
  return apiErrorMessage(error);
}
