import '../../../api/api_exception.dart';
import '../../../api/models.dart';
import '../../../ui/l10n.dart';
import '../data/media_repository.dart';

/// Strings of the media toolkit.
abstract final class MediaStrings {
  static String get fileTooLarge => l10n.mediaFileTooLarge;
  static String get notFound => l10n.mediaNotFound;
  static String get voiceTooLong => l10n.mediaVoiceTooLong;
  static String get unsupportedMedia => l10n.mediaUnsupportedMedia;
  static String get offline => l10n.mediaOffline;
  static String get rateLimited => l10n.mediaRateLimited;
  static String get sessionExpired => l10n.mediaSessionExpired;
  static String get generic => l10n.mediaGeneric;

  static String get attach => l10n.mediaAttach;
  static String get attachImage => l10n.mediaAttachImage;
  static String get attachVideo => l10n.mediaAttachVideo;
  static String get attachAudio => l10n.mediaAttachAudio;
  static String get attachFile => l10n.mediaAttachFile;
  static String get attachLimit => l10n.mediaAttachLimit;
  static String get remove => l10n.mediaRemove;
  static String get retry => l10n.mediaRetry;
  static String get uploading => l10n.mediaUploading;
  static String get uploaded => l10n.mediaUploaded;
  static String get cancel => l10n.mediaCancel;

  static String get startRecording => l10n.mediaStartRecording;
  static String get stopRecording => l10n.mediaStopRecording;
  static String get cancelRecording => l10n.mediaCancelRecording;
  static String get recording => l10n.mediaRecording;
  static String get sendingVoice => l10n.mediaSendingVoice;
  static String get recordingTooShort => l10n.mediaRecordingTooShort;
  static String get micTitle => l10n.mediaMicTitle;
  static String get micExplain => l10n.mediaMicExplain;
  static String get micContinue => l10n.mediaMicContinue;
  static String get micDenied => l10n.mediaMicDenied;
  static String get recordFailed => l10n.mediaRecordFailed;

  static String get play => l10n.mediaPlay;
  static String get pause => l10n.mediaPause;
  static String get playFailed => l10n.mediaPlayFailed;
  static String get insertTranscript => l10n.mediaInsertTranscript;
  static String get transcript => l10n.mediaTranscript;
  static String get stillConverting => l10n.mediaStillConverting;
  static String get noTranscript => l10n.mediaNoTranscript;
  static String get statusQueued => l10n.mediaStatusQueued;
  static String get statusProcessing => l10n.mediaStatusProcessing;
  static String get statusDone => l10n.mediaStatusDone;
  static String get statusFailed => l10n.mediaStatusFailed;
  static String get voiceNote => l10n.mediaVoiceNote;

  /// Stable `VoiceNote.error` codes -> message.
  static String voiceError(String? code) => switch (code) {
    'stt_timeout' => l10n.voiceErrorTimeout,
    'stt_unavailable' => l10n.voiceErrorUnavailable,
    'audio_unreadable' => l10n.voiceErrorUnreadable,
    'audio_too_large' => l10n.voiceErrorTooLarge,
    'audio_gone' => l10n.voiceErrorGone,
    _ => l10n.voiceErrorGeneric,
  };
}

/// Message for anything the media code can throw.
String mediaErrorMessage(Object error) {
  if (error is FileTooLargeException) return MediaStrings.fileTooLarge;
  if (error is UnsupportedFileTypeException) {
    return MediaStrings.unsupportedMedia;
  }
  if (error is! ApiException) return MediaStrings.generic;
  if (error.isNetwork) return MediaStrings.offline;
  return switch (error.code) {
    ErrorCode.notFound => MediaStrings.notFound,
    ErrorCode.voiceTooLong => MediaStrings.voiceTooLong,
    ErrorCode.payloadTooLarge => MediaStrings.fileTooLarge,
    ErrorCode.unsupportedMediaType => MediaStrings.unsupportedMedia,
    ErrorCode.rateLimited => MediaStrings.rateLimited,
    ErrorCode.unauthenticated ||
    ErrorCode.tokenExpired ||
    ErrorCode.tokenReused => MediaStrings.sessionExpired,
    _ =>
      error.status == 404
          ? MediaStrings.notFound
          : error.status == 413
          ? MediaStrings.fileTooLarge
          : error.status == 415
          ? MediaStrings.unsupportedMedia
          : MediaStrings.generic,
  };
}
