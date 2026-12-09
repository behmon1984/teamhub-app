import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fa'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'TeamHub'**
  String get appName;

  /// No description provided for @tabProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get tabProgress;

  /// No description provided for @tabMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get tabMessages;

  /// No description provided for @tabBug.
  ///
  /// In en, this message translates to:
  /// **'Report bug'**
  String get tabBug;

  /// No description provided for @tabAi.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get tabAi;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @tabMessagesUnread.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Messages: {n} unread message} other{Messages: {n} unread messages}}'**
  String tabMessagesUnread(num count, String n);

  /// No description provided for @brandLockupLabel.
  ///
  /// In en, this message translates to:
  /// **'Tarava · TeamHub'**
  String get brandLockupLabel;

  /// No description provided for @percentValue.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String percentValue(String value);

  /// No description provided for @decimalSeparator.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get decimalSeparator;

  /// No description provided for @dateTimeJoined.
  ///
  /// In en, this message translates to:
  /// **'{date}, {time}'**
  String dateTimeJoined(String date, String time);

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{n} minute ago} other{{n} minutes ago}}'**
  String timeMinutesAgo(num count, String n);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{n} hour ago} other{{n} hours ago}}'**
  String timeHoursAgo(num count, String n);

  /// No description provided for @timeYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get timeYesterday;

  /// No description provided for @timeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{n} day ago} other{{n} days ago}}'**
  String timeDaysAgo(num count, String n);

  /// No description provided for @sizeBytes.
  ///
  /// In en, this message translates to:
  /// **'{n} B'**
  String sizeBytes(String n);

  /// No description provided for @sizeKilobytes.
  ///
  /// In en, this message translates to:
  /// **'{n} KB'**
  String sizeKilobytes(String n);

  /// No description provided for @sizeMegabytes.
  ///
  /// In en, this message translates to:
  /// **'{n} MB'**
  String sizeMegabytes(String n);

  /// No description provided for @sizeGigabytes.
  ///
  /// In en, this message translates to:
  /// **'{n} GB'**
  String sizeGigabytes(String n);

  /// No description provided for @jalaliMonth.
  ///
  /// In en, this message translates to:
  /// **'{month, select, m1{Farvardin} m2{Ordibehesht} m3{Khordad} m4{Tir} m5{Mordad} m6{Shahrivar} m7{Mehr} m8{Aban} m9{Azar} m10{Dey} m11{Bahman} m12{Esfand} other{}}'**
  String jalaliMonth(String month);

  /// No description provided for @weekdayName.
  ///
  /// In en, this message translates to:
  /// **'{day, select, d0{Saturday} d1{Sunday} d2{Monday} d3{Tuesday} d4{Wednesday} d5{Thursday} d6{Friday} other{}}'**
  String weekdayName(String day);

  /// No description provided for @weekdayLetter.
  ///
  /// In en, this message translates to:
  /// **'{day, select, d0{Sa} d1{Su} d2{Mo} d3{Tu} d4{We} d5{Th} d6{Fr} other{}}'**
  String weekdayLetter(String day);

  /// No description provided for @unexpectedErrorRetry.
  ///
  /// In en, this message translates to:
  /// **'Something unexpected happened. Try again.'**
  String get unexpectedErrorRetry;

  /// No description provided for @unexpectedError.
  ///
  /// In en, this message translates to:
  /// **'Something unexpected happened.'**
  String get unexpectedError;

  /// No description provided for @authOtpInvalid.
  ///
  /// In en, this message translates to:
  /// **'The code you entered is wrong.'**
  String get authOtpInvalid;

  /// No description provided for @authOtpExpired.
  ///
  /// In en, this message translates to:
  /// **'The code has expired. Request a new one.'**
  String get authOtpExpired;

  /// No description provided for @authInvitationInvalid.
  ///
  /// In en, this message translates to:
  /// **'No invitation found for this account. Sign-in is by admin invitation only.'**
  String get authInvitationInvalid;

  /// No description provided for @authMethodDisabled.
  ///
  /// In en, this message translates to:
  /// **'This sign-in method is currently disabled.'**
  String get authMethodDisabled;

  /// No description provided for @authAttemptsExceeded.
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Request a new code later.'**
  String get authAttemptsExceeded;

  /// No description provided for @authProviderUnavailable.
  ///
  /// In en, this message translates to:
  /// **'A code cannot be sent right now. Try again shortly.'**
  String get authProviderUnavailable;

  /// No description provided for @authEmailChangeNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'The account email cannot be changed.'**
  String get authEmailChangeNotAllowed;

  /// No description provided for @authRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Try again shortly.'**
  String get authRateLimited;

  /// No description provided for @authRateLimitedSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Too many requests. Try again in {n} second.} other{Too many requests. Try again in {n} seconds.}}'**
  String authRateLimitedSeconds(num count, String n);

  /// No description provided for @authValidation.
  ///
  /// In en, this message translates to:
  /// **'The information you entered is not valid.'**
  String get authValidation;

  /// No description provided for @authNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found or no access.'**
  String get authNotFound;

  /// No description provided for @authSessionInvalid.
  ///
  /// In en, this message translates to:
  /// **'Your session is not valid. Sign in again.'**
  String get authSessionInvalid;

  /// No description provided for @authForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have access.'**
  String get authForbidden;

  /// No description provided for @authNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get authNetwork;

  /// No description provided for @loginInviteOnly.
  ///
  /// In en, this message translates to:
  /// **'Sign-in is by admin invitation only'**
  String get loginInviteOnly;

  /// No description provided for @loginEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email.'**
  String get loginEnterEmail;

  /// No description provided for @loginEnterPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number.'**
  String get loginEnterPhone;

  /// No description provided for @loginCodeSentEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter the code sent to {email}. Check your inbox and spam folder.'**
  String loginCodeSentEmail(String email);

  /// No description provided for @loginCodeSentPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter the code sent to {phone}.'**
  String loginCodeSentPhone(String phone);

  /// No description provided for @loginEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get loginEmailLabel;

  /// No description provided for @loginPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get loginPhoneLabel;

  /// No description provided for @loginSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get loginSendCode;

  /// No description provided for @loginSendCodeCountdown.
  ///
  /// In en, this message translates to:
  /// **'Send code ({n})'**
  String loginSendCodeCountdown(String n);

  /// No description provided for @loginCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get loginCodeLabel;

  /// No description provided for @loginSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginSubmit;

  /// No description provided for @loginChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get loginChangeEmail;

  /// No description provided for @loginChangePhone.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get loginChangePhone;

  /// No description provided for @loginResend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get loginResend;

  /// No description provided for @loginResendCountdown.
  ///
  /// In en, this message translates to:
  /// **'Resend ({n})'**
  String loginResendCountdown(String n);

  /// No description provided for @loginPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'09121234567'**
  String get loginPhoneHint;

  /// No description provided for @loginInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'That email is not valid. Example: name@example.com'**
  String get loginInvalidEmail;

  /// No description provided for @loginInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'That mobile number is not valid. Example: 09121234567'**
  String get loginInvalidPhone;

  /// No description provided for @loginCodeLength.
  ///
  /// In en, this message translates to:
  /// **'The code must be 4 to 8 digits.'**
  String get loginCodeLength;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @accountSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountSignOut;

  /// No description provided for @accountRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get accountRetry;

  /// No description provided for @accountNameLength.
  ///
  /// In en, this message translates to:
  /// **'Name must be 1 to 100 characters.'**
  String get accountNameLength;

  /// No description provided for @accountSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get accountSaved;

  /// No description provided for @accountProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get accountProfile;

  /// No description provided for @accountPhone.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get accountPhone;

  /// No description provided for @accountEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get accountEmail;

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get accountName;

  /// No description provided for @accountSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get accountSave;

  /// No description provided for @accountTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get accountTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @accountLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get accountLanguage;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languagePersian.
  ///
  /// In en, this message translates to:
  /// **'فارسی'**
  String get languagePersian;

  /// No description provided for @sessionRevokeTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out device'**
  String get sessionRevokeTitle;

  /// No description provided for @sessionRevokeConfirm.
  ///
  /// In en, this message translates to:
  /// **'End the session on “{device}”?'**
  String sessionRevokeConfirm(String device);

  /// No description provided for @sessionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get sessionCancel;

  /// No description provided for @sessionClose.
  ///
  /// In en, this message translates to:
  /// **'End session'**
  String get sessionClose;

  /// No description provided for @sessionUnknownDevice.
  ///
  /// In en, this message translates to:
  /// **'Unknown device'**
  String get sessionUnknownDevice;

  /// No description provided for @sessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Signed-in devices'**
  String get sessionsTitle;

  /// No description provided for @sessionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No devices.'**
  String get sessionsEmpty;

  /// No description provided for @sessionThisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get sessionThisDevice;

  /// No description provided for @sessionRevokeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sign out this device'**
  String get sessionRevokeTooltip;

  /// No description provided for @adminEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Administration'**
  String get adminEntryTitle;

  /// No description provided for @adminEntryProjects.
  ///
  /// In en, this message translates to:
  /// **'Manage projects'**
  String get adminEntryProjects;

  /// No description provided for @adminEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create, edit and delete space projects'**
  String get adminEntrySubtitle;

  /// No description provided for @adminPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage projects'**
  String get adminPageTitle;

  /// No description provided for @adminNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This section is only available to the super admin.'**
  String get adminNotAllowed;

  /// No description provided for @adminSpaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get adminSpaceLabel;

  /// No description provided for @adminNoSpaces.
  ///
  /// In en, this message translates to:
  /// **'There are no spaces.'**
  String get adminNoSpaces;

  /// No description provided for @adminEmpty.
  ///
  /// In en, this message translates to:
  /// **'No projects in this space yet.'**
  String get adminEmpty;

  /// No description provided for @adminNewProject.
  ///
  /// In en, this message translates to:
  /// **'New project'**
  String get adminNewProject;

  /// No description provided for @adminHiddenBadge.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get adminHiddenBadge;

  /// No description provided for @adminPlaneBadge.
  ///
  /// In en, this message translates to:
  /// **'Linked to Plane'**
  String get adminPlaneBadge;

  /// No description provided for @adminEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get adminEdit;

  /// No description provided for @adminDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get adminDelete;

  /// No description provided for @adminMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get adminMenuTooltip;

  /// No description provided for @adminFormCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'New project'**
  String get adminFormCreateTitle;

  /// No description provided for @adminFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit project'**
  String get adminFormEditTitle;

  /// No description provided for @adminFieldName.
  ///
  /// In en, this message translates to:
  /// **'Project name'**
  String get adminFieldName;

  /// No description provided for @adminFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get adminFieldDescription;

  /// No description provided for @adminFieldPlane.
  ///
  /// In en, this message translates to:
  /// **'Plane project ID (optional)'**
  String get adminFieldPlane;

  /// No description provided for @adminHiddenTitle.
  ///
  /// In en, this message translates to:
  /// **'Hidden project'**
  String get adminHiddenTitle;

  /// No description provided for @adminHiddenHelp.
  ///
  /// In en, this message translates to:
  /// **'Only selected members and the super admin can see it. Other space members cannot see the project.'**
  String get adminHiddenHelp;

  /// No description provided for @adminMembersTitle.
  ///
  /// In en, this message translates to:
  /// **'Project members'**
  String get adminMembersTitle;

  /// No description provided for @adminMembersEmpty.
  ///
  /// In en, this message translates to:
  /// **'This space has no members.'**
  String get adminMembersEmpty;

  /// No description provided for @adminMembersLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load members. Saving will not change the current members.'**
  String get adminMembersLoadFailed;

  /// No description provided for @adminSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get adminSave;

  /// No description provided for @adminCreate.
  ///
  /// In en, this message translates to:
  /// **'Create project'**
  String get adminCreate;

  /// No description provided for @adminCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get adminCancel;

  /// No description provided for @adminRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get adminRetry;

  /// No description provided for @adminNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Project name is required.'**
  String get adminNameRequired;

  /// No description provided for @adminNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Project name can be at most 80 characters.'**
  String get adminNameTooLong;

  /// No description provided for @adminCreated.
  ///
  /// In en, this message translates to:
  /// **'Project created.'**
  String get adminCreated;

  /// No description provided for @adminUpdated.
  ///
  /// In en, this message translates to:
  /// **'Changes saved.'**
  String get adminUpdated;

  /// No description provided for @adminDeleted.
  ///
  /// In en, this message translates to:
  /// **'Project deleted.'**
  String get adminDeleted;

  /// No description provided for @adminDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete project'**
  String get adminDeleteTitle;

  /// No description provided for @adminDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get adminDeleteConfirm;

  /// No description provided for @adminConflict.
  ///
  /// In en, this message translates to:
  /// **'This project cannot be deleted right now. Check its status and try again.'**
  String get adminConflict;

  /// No description provided for @adminDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Delete the project “{name}”? Once deleted it no longer appears in the project list.'**
  String adminDeleteBody(String name);

  /// No description provided for @aiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Connect Claude to TeamHub through the MCP server'**
  String get aiSubtitle;

  /// No description provided for @aiHowToTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect Claude'**
  String get aiHowToTitle;

  /// No description provided for @aiServerUrl.
  ///
  /// In en, this message translates to:
  /// **'MCP server URL'**
  String get aiServerUrl;

  /// No description provided for @aiTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get aiTransport;

  /// No description provided for @aiAuthHeader.
  ///
  /// In en, this message translates to:
  /// **'Authentication header'**
  String get aiAuthHeader;

  /// No description provided for @aiCopyUrl.
  ///
  /// In en, this message translates to:
  /// **'Copy URL'**
  String get aiCopyUrl;

  /// No description provided for @aiCopyHeader.
  ///
  /// In en, this message translates to:
  /// **'Copy header'**
  String get aiCopyHeader;

  /// No description provided for @aiCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get aiCopied;

  /// No description provided for @aiToolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get aiToolsTitle;

  /// No description provided for @aiWriteToolsNote.
  ///
  /// In en, this message translates to:
  /// **'Write tools are recorded in the sync event list.'**
  String get aiWriteToolsNote;

  /// No description provided for @aiStepsTitle.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get aiStepsTitle;

  /// No description provided for @aiStep1.
  ///
  /// In en, this message translates to:
  /// **'Create a new token and copy its value. The token is shown only once.'**
  String get aiStep1;

  /// No description provided for @aiStep2.
  ///
  /// In en, this message translates to:
  /// **'In Claude, go to Settings → Connectors and choose Add custom connector.'**
  String get aiStep2;

  /// No description provided for @aiStep3.
  ///
  /// In en, this message translates to:
  /// **'Enter the server URL above in the address field.'**
  String get aiStep3;

  /// No description provided for @aiStep4.
  ///
  /// In en, this message translates to:
  /// **'Enter the token as a Bearer token: the Authorization header with the value Bearer followed by the token.'**
  String get aiStep4;

  /// No description provided for @aiTokensTitle.
  ///
  /// In en, this message translates to:
  /// **'MCP tokens'**
  String get aiTokensTitle;

  /// No description provided for @aiNewToken.
  ///
  /// In en, this message translates to:
  /// **'New token'**
  String get aiNewToken;

  /// No description provided for @aiNoTokens.
  ///
  /// In en, this message translates to:
  /// **'You have no MCP tokens yet.'**
  String get aiNoTokens;

  /// No description provided for @aiTokenPrefix.
  ///
  /// In en, this message translates to:
  /// **'Prefix'**
  String get aiTokenPrefix;

  /// No description provided for @aiCreatedAt.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get aiCreatedAt;

  /// No description provided for @aiLastUsed.
  ///
  /// In en, this message translates to:
  /// **'Last used'**
  String get aiLastUsed;

  /// No description provided for @aiNeverUsed.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get aiNeverUsed;

  /// No description provided for @aiExpiresAt.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get aiExpiresAt;

  /// No description provided for @aiNoExpiry.
  ///
  /// In en, this message translates to:
  /// **'No expiry date'**
  String get aiNoExpiry;

  /// No description provided for @aiRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get aiRevoke;

  /// No description provided for @aiRevokeTitle.
  ///
  /// In en, this message translates to:
  /// **'Revoke token'**
  String get aiRevokeTitle;

  /// No description provided for @aiRevokeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Revoke this token?'**
  String get aiRevokeConfirm;

  /// No description provided for @aiRevoked.
  ///
  /// In en, this message translates to:
  /// **'Token revoked'**
  String get aiRevoked;

  /// No description provided for @aiCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get aiCancel;

  /// No description provided for @aiCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get aiCreate;

  /// No description provided for @aiClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get aiClose;

  /// No description provided for @aiTokenNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Token name'**
  String get aiTokenNameLabel;

  /// No description provided for @aiTokenNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. claude-desktop'**
  String get aiTokenNameHint;

  /// No description provided for @aiTokenNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a token name'**
  String get aiTokenNameRequired;

  /// No description provided for @aiExpiryLabel.
  ///
  /// In en, this message translates to:
  /// **'Expiry'**
  String get aiExpiryLabel;

  /// No description provided for @aiExpiry30.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get aiExpiry30;

  /// No description provided for @aiExpiry90.
  ///
  /// In en, this message translates to:
  /// **'90 days'**
  String get aiExpiry90;

  /// No description provided for @aiExpiry365.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get aiExpiry365;

  /// No description provided for @aiTokenCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Token created'**
  String get aiTokenCreatedTitle;

  /// No description provided for @aiSecretWarning.
  ///
  /// In en, this message translates to:
  /// **'This token is shown only once.'**
  String get aiSecretWarning;

  /// No description provided for @aiCopyToken.
  ///
  /// In en, this message translates to:
  /// **'Copy token'**
  String get aiCopyToken;

  /// No description provided for @mcpTokenPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'token'**
  String get mcpTokenPlaceholder;

  /// No description provided for @bugHeader.
  ///
  /// In en, this message translates to:
  /// **'Quick entry'**
  String get bugHeader;

  /// No description provided for @bugKindBug.
  ///
  /// In en, this message translates to:
  /// **'New bug report'**
  String get bugKindBug;

  /// No description provided for @bugKindTask.
  ///
  /// In en, this message translates to:
  /// **'New project task'**
  String get bugKindTask;

  /// No description provided for @bugProject.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get bugProject;

  /// No description provided for @bugNoProjects.
  ///
  /// In en, this message translates to:
  /// **'There are no projects in this space'**
  String get bugNoProjects;

  /// No description provided for @bugMembersLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading project members…'**
  String get bugMembersLoading;

  /// No description provided for @bugMembersFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load members'**
  String get bugMembersFailed;

  /// No description provided for @bugTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get bugTitle;

  /// No description provided for @bugTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Live gold price missing from the main widget'**
  String get bugTitleHint;

  /// No description provided for @bugTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Title is required'**
  String get bugTitleRequired;

  /// No description provided for @bugRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get bugRequired;

  /// No description provided for @bugTitleTooLong.
  ///
  /// In en, this message translates to:
  /// **'At most 200 characters allowed'**
  String get bugTitleTooLong;

  /// No description provided for @bugAssignee.
  ///
  /// In en, this message translates to:
  /// **'Assignee'**
  String get bugAssignee;

  /// No description provided for @bugNoAssignee.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get bugNoAssignee;

  /// No description provided for @bugPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get bugPriority;

  /// No description provided for @bugPriorityUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get bugPriorityUrgent;

  /// No description provided for @bugPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get bugPriorityHigh;

  /// No description provided for @bugPriorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get bugPriorityMedium;

  /// No description provided for @bugPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get bugPriorityLow;

  /// No description provided for @bugDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get bugDescription;

  /// No description provided for @bugDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem or the work'**
  String get bugDescriptionHint;

  /// No description provided for @bugReproSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps to reproduce'**
  String get bugReproSteps;

  /// No description provided for @bugReproStepsHint.
  ///
  /// In en, this message translates to:
  /// **'1. … 2. …'**
  String get bugReproStepsHint;

  /// No description provided for @bugAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments and voice'**
  String get bugAttachments;

  /// No description provided for @bugCreateInPlane.
  ///
  /// In en, this message translates to:
  /// **'Create work item in Plane'**
  String get bugCreateInPlane;

  /// No description provided for @bugCreateInPlaneHint.
  ///
  /// In en, this message translates to:
  /// **'Add to the team\'s active cycle'**
  String get bugCreateInPlaneHint;

  /// No description provided for @bugEmailAssignee.
  ///
  /// In en, this message translates to:
  /// **'Quick email notification'**
  String get bugEmailAssignee;

  /// No description provided for @bugEmailAssigneeHint.
  ///
  /// In en, this message translates to:
  /// **'Email the task assignee'**
  String get bugEmailAssigneeHint;

  /// No description provided for @bugSubmitBug.
  ///
  /// In en, this message translates to:
  /// **'Submit bug and sync with Plane'**
  String get bugSubmitBug;

  /// No description provided for @bugSubmitTask.
  ///
  /// In en, this message translates to:
  /// **'Submit task and sync with Plane'**
  String get bugSubmitTask;

  /// No description provided for @bugSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get bugSending;

  /// No description provided for @bugWaitUploads.
  ///
  /// In en, this message translates to:
  /// **'Wait for the attachments to finish uploading'**
  String get bugWaitUploads;

  /// No description provided for @bugAttachmentFailed.
  ///
  /// In en, this message translates to:
  /// **'One or more attachments failed to upload; remove them or try again'**
  String get bugAttachmentFailed;

  /// No description provided for @bugCreated.
  ///
  /// In en, this message translates to:
  /// **'Item created'**
  String get bugCreated;

  /// No description provided for @bugView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get bugView;

  /// No description provided for @bugDismiss.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get bugDismiss;

  /// No description provided for @bugInsertTranscript.
  ///
  /// In en, this message translates to:
  /// **'Insert into text'**
  String get bugInsertTranscript;

  /// No description provided for @bugPlaneUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Plane is unavailable; try again. Your input was kept'**
  String get bugPlaneUnavailable;

  /// No description provided for @bugValidation.
  ///
  /// In en, this message translates to:
  /// **'Some form values are not valid'**
  String get bugValidation;

  /// No description provided for @mediaFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is larger than 10 MB'**
  String get mediaFileTooLarge;

  /// No description provided for @mediaNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found or no access'**
  String get mediaNotFound;

  /// No description provided for @mediaVoiceTooLong.
  ///
  /// In en, this message translates to:
  /// **'The voice note is longer than 5 minutes'**
  String get mediaVoiceTooLong;

  /// No description provided for @mediaUnsupportedMedia.
  ///
  /// In en, this message translates to:
  /// **'This file type is not supported'**
  String get mediaUnsupportedMedia;

  /// No description provided for @mediaOffline.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your internet connection'**
  String get mediaOffline;

  /// No description provided for @mediaRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests; try again shortly'**
  String get mediaRateLimited;

  /// No description provided for @mediaSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired; sign in again'**
  String get mediaSessionExpired;

  /// No description provided for @mediaGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong; try again'**
  String get mediaGeneric;

  /// No description provided for @mediaAttach.
  ///
  /// In en, this message translates to:
  /// **'Add attachment'**
  String get mediaAttach;

  /// No description provided for @mediaAttachImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get mediaAttachImage;

  /// No description provided for @mediaAttachVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get mediaAttachVideo;

  /// No description provided for @mediaAttachAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio file'**
  String get mediaAttachAudio;

  /// No description provided for @mediaAttachFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get mediaAttachFile;

  /// No description provided for @mediaAttachLimit.
  ///
  /// In en, this message translates to:
  /// **'You can attach at most 10 files'**
  String get mediaAttachLimit;

  /// No description provided for @mediaRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get mediaRemove;

  /// No description provided for @mediaRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get mediaRetry;

  /// No description provided for @mediaUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get mediaUploading;

  /// No description provided for @mediaUploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get mediaUploaded;

  /// No description provided for @mediaCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get mediaCancel;

  /// No description provided for @mediaStartRecording.
  ///
  /// In en, this message translates to:
  /// **'Record voice note'**
  String get mediaStartRecording;

  /// No description provided for @mediaStopRecording.
  ///
  /// In en, this message translates to:
  /// **'Finish recording'**
  String get mediaStopRecording;

  /// No description provided for @mediaCancelRecording.
  ///
  /// In en, this message translates to:
  /// **'Cancel recording'**
  String get mediaCancelRecording;

  /// No description provided for @mediaRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get mediaRecording;

  /// No description provided for @mediaSendingVoice.
  ///
  /// In en, this message translates to:
  /// **'Sending voice note…'**
  String get mediaSendingVoice;

  /// No description provided for @mediaRecordingTooShort.
  ///
  /// In en, this message translates to:
  /// **'The recording was too short'**
  String get mediaRecordingTooShort;

  /// No description provided for @mediaMicTitle.
  ///
  /// In en, this message translates to:
  /// **'Microphone access'**
  String get mediaMicTitle;

  /// No description provided for @mediaMicExplain.
  ///
  /// In en, this message translates to:
  /// **'TeamHub needs your phone\'s microphone to record voice notes. Audio is captured only while recording and is kept together with its transcript.'**
  String get mediaMicExplain;

  /// No description provided for @mediaMicContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get mediaMicContinue;

  /// No description provided for @mediaMicDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone access was not granted. Allow it in your device or browser settings.'**
  String get mediaMicDenied;

  /// No description provided for @mediaRecordFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not record audio'**
  String get mediaRecordFailed;

  /// No description provided for @mediaPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get mediaPlay;

  /// No description provided for @mediaPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get mediaPause;

  /// No description provided for @mediaPlayFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not play the voice note'**
  String get mediaPlayFailed;

  /// No description provided for @mediaInsertTranscript.
  ///
  /// In en, this message translates to:
  /// **'Insert into text'**
  String get mediaInsertTranscript;

  /// No description provided for @mediaTranscript.
  ///
  /// In en, this message translates to:
  /// **'Transcript'**
  String get mediaTranscript;

  /// No description provided for @mediaStillConverting.
  ///
  /// In en, this message translates to:
  /// **'Still transcribing…'**
  String get mediaStillConverting;

  /// No description provided for @mediaNoTranscript.
  ///
  /// In en, this message translates to:
  /// **'No speech was detected'**
  String get mediaNoTranscript;

  /// No description provided for @mediaStatusQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get mediaStatusQueued;

  /// No description provided for @mediaStatusProcessing.
  ///
  /// In en, this message translates to:
  /// **'Transcribing'**
  String get mediaStatusProcessing;

  /// No description provided for @mediaStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get mediaStatusDone;

  /// No description provided for @mediaStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get mediaStatusFailed;

  /// No description provided for @mediaVoiceNote.
  ///
  /// In en, this message translates to:
  /// **'Voice note'**
  String get mediaVoiceNote;

  /// No description provided for @mediaDemoTitle.
  ///
  /// In en, this message translates to:
  /// **'Media test (development only)'**
  String get mediaDemoTitle;

  /// No description provided for @mediaDemoHint.
  ///
  /// In en, this message translates to:
  /// **'Write some text…'**
  String get mediaDemoHint;

  /// No description provided for @voiceErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'Transcription took too long'**
  String get voiceErrorTimeout;

  /// No description provided for @voiceErrorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The transcription service is unavailable right now'**
  String get voiceErrorUnavailable;

  /// No description provided for @voiceErrorUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The audio file could not be read'**
  String get voiceErrorUnreadable;

  /// No description provided for @voiceErrorTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The audio file is too large'**
  String get voiceErrorTooLarge;

  /// No description provided for @voiceErrorGone.
  ///
  /// In en, this message translates to:
  /// **'The audio file is no longer available'**
  String get voiceErrorGone;

  /// No description provided for @voiceErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Transcription failed'**
  String get voiceErrorGeneric;

  /// No description provided for @messagesChannelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get messagesChannelsTitle;

  /// No description provided for @messagesNoChannels.
  ///
  /// In en, this message translates to:
  /// **'There are no channels yet.'**
  String get messagesNoChannels;

  /// No description provided for @messagesChannelFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get messagesChannelFallbackTitle;

  /// No description provided for @messagesGeneralChannel.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get messagesGeneralChannel;

  /// No description provided for @messagesProjectChannel.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get messagesProjectChannel;

  /// No description provided for @messagesNoMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Write the first one.'**
  String get messagesNoMessagesYet;

  /// No description provided for @messagesNoThreadReplies.
  ///
  /// In en, this message translates to:
  /// **'No replies yet.'**
  String get messagesNoThreadReplies;

  /// No description provided for @messagesNoLastMessage.
  ///
  /// In en, this message translates to:
  /// **'No messages'**
  String get messagesNoLastMessage;

  /// No description provided for @messagesLastMessage.
  ///
  /// In en, this message translates to:
  /// **'Last message'**
  String get messagesLastMessage;

  /// No description provided for @messagesToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get messagesToday;

  /// No description provided for @messagesYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get messagesYesterday;

  /// No description provided for @messagesDeleted.
  ///
  /// In en, this message translates to:
  /// **'This message was deleted'**
  String get messagesDeleted;

  /// No description provided for @messagesEdited.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get messagesEdited;

  /// No description provided for @messagesMe.
  ///
  /// In en, this message translates to:
  /// **'me'**
  String get messagesMe;

  /// No description provided for @messagesReplies.
  ///
  /// In en, this message translates to:
  /// **'Replies'**
  String get messagesReplies;

  /// No description provided for @messagesReplySingle.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get messagesReplySingle;

  /// No description provided for @messagesLoadOlderFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load earlier messages'**
  String get messagesLoadOlderFailed;

  /// No description provided for @messagesLoadingOlder.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get messagesLoadingOlder;

  /// No description provided for @messagesThreadTitle.
  ///
  /// In en, this message translates to:
  /// **'Thread'**
  String get messagesThreadTitle;

  /// No description provided for @messagesThreadParent.
  ///
  /// In en, this message translates to:
  /// **'Original message'**
  String get messagesThreadParent;

  /// No description provided for @messagesHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message...'**
  String get messagesHint;

  /// No description provided for @messagesHintTask.
  ///
  /// In en, this message translates to:
  /// **'Task title and details...'**
  String get messagesHintTask;

  /// No description provided for @messagesHintBug.
  ///
  /// In en, this message translates to:
  /// **'Bug description, unexpected behaviour and logs...'**
  String get messagesHintBug;

  /// No description provided for @messagesHintReply.
  ///
  /// In en, this message translates to:
  /// **'Write a reply...'**
  String get messagesHintReply;

  /// No description provided for @messagesKindChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get messagesKindChat;

  /// No description provided for @messagesKindTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get messagesKindTask;

  /// No description provided for @messagesKindBug.
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get messagesKindBug;

  /// No description provided for @messagesSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get messagesSend;

  /// No description provided for @messagesSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the message'**
  String get messagesSendFailed;

  /// No description provided for @messagesUploadInProgress.
  ///
  /// In en, this message translates to:
  /// **'Wait for the attachments to finish uploading'**
  String get messagesUploadInProgress;

  /// No description provided for @messagesViewerReadOnly.
  ///
  /// In en, this message translates to:
  /// **'You are a viewer and can only read.'**
  String get messagesViewerReadOnly;

  /// No description provided for @messagesActionCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get messagesActionCopy;

  /// No description provided for @messagesActionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get messagesActionEdit;

  /// No description provided for @messagesActionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get messagesActionDelete;

  /// No description provided for @messagesActionReply.
  ///
  /// In en, this message translates to:
  /// **'Reply in thread'**
  String get messagesActionReply;

  /// No description provided for @messagesActionConvert.
  ///
  /// In en, this message translates to:
  /// **'Convert to task'**
  String get messagesActionConvert;

  /// No description provided for @messagesCopied.
  ///
  /// In en, this message translates to:
  /// **'Text copied'**
  String get messagesCopied;

  /// No description provided for @messagesDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this message?'**
  String get messagesDeleteConfirm;

  /// No description provided for @messagesCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get messagesCancel;

  /// No description provided for @messagesSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get messagesSave;

  /// No description provided for @messagesConvertTitle.
  ///
  /// In en, this message translates to:
  /// **'Convert message to work item'**
  String get messagesConvertTitle;

  /// No description provided for @messagesConvertTitleField.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get messagesConvertTitleField;

  /// No description provided for @messagesConvertTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get messagesConvertTask;

  /// No description provided for @messagesConvertBug.
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get messagesConvertBug;

  /// No description provided for @messagesConvertCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get messagesConvertCreate;

  /// No description provided for @messagesConvertDone.
  ///
  /// In en, this message translates to:
  /// **'Work item created'**
  String get messagesConvertDone;

  /// No description provided for @messagesConvertConflict.
  ///
  /// In en, this message translates to:
  /// **'This message has already been converted'**
  String get messagesConvertConflict;

  /// No description provided for @messagesConvertPlaneDown.
  ///
  /// In en, this message translates to:
  /// **'Plane is unavailable; try again later'**
  String get messagesConvertPlaneDown;

  /// No description provided for @messagesOpenWorkItem.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get messagesOpenWorkItem;

  /// No description provided for @messagesAttachment.
  ///
  /// In en, this message translates to:
  /// **'Attachment'**
  String get messagesAttachment;

  /// No description provided for @messagesImageFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the image'**
  String get messagesImageFailed;

  /// No description provided for @messagesStateBacklog.
  ///
  /// In en, this message translates to:
  /// **'Backlog'**
  String get messagesStateBacklog;

  /// No description provided for @messagesStateUnstarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get messagesStateUnstarted;

  /// No description provided for @messagesStateStarted.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get messagesStateStarted;

  /// No description provided for @messagesStateCompleted.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get messagesStateCompleted;

  /// No description provided for @messagesStateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get messagesStateCancelled;

  /// No description provided for @messagesPriorityUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get messagesPriorityUrgent;

  /// No description provided for @messagesPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High priority'**
  String get messagesPriorityHigh;

  /// No description provided for @messagesPriorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium priority'**
  String get messagesPriorityMedium;

  /// No description provided for @messagesPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low priority'**
  String get messagesPriorityLow;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsBellTooltip.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsBellTooltip;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get notificationsEmpty;

  /// No description provided for @notificationsLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get notificationsLoadMore;

  /// No description provided for @notificationsPreferences.
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get notificationsPreferences;

  /// No description provided for @notificationsActionFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Try again'**
  String get notificationsActionFailed;

  /// No description provided for @notificationsPrefsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get notificationsPrefsTitle;

  /// No description provided for @notificationsChannelsSection.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get notificationsChannelsSection;

  /// No description provided for @notificationsEventsSection.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get notificationsEventsSection;

  /// No description provided for @notificationsInApp.
  ///
  /// In en, this message translates to:
  /// **'In-app notifications'**
  String get notificationsInApp;

  /// No description provided for @notificationsInAppHint.
  ///
  /// In en, this message translates to:
  /// **'Show in the notification centre'**
  String get notificationsInAppHint;

  /// No description provided for @notificationsEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get notificationsEmail;

  /// No description provided for @notificationsEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Send notifications to your email'**
  String get notificationsEmailHint;

  /// No description provided for @notificationsWebPush.
  ///
  /// In en, this message translates to:
  /// **'Browser notifications'**
  String get notificationsWebPush;

  /// No description provided for @notificationsWebPushHint.
  ///
  /// In en, this message translates to:
  /// **'Show notifications in the browser'**
  String get notificationsWebPushHint;

  /// No description provided for @notificationsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get notificationsSave;

  /// No description provided for @notificationsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved'**
  String get notificationsSaved;

  /// No description provided for @notificationsEnableBrowserPush.
  ///
  /// In en, this message translates to:
  /// **'Enable browser notifications'**
  String get notificationsEnableBrowserPush;

  /// No description provided for @notificationsBrowserPushDone.
  ///
  /// In en, this message translates to:
  /// **'Browser notifications enabled'**
  String get notificationsBrowserPushDone;

  /// No description provided for @notificationsBrowserPushDenied.
  ///
  /// In en, this message translates to:
  /// **'The browser did not allow notifications'**
  String get notificationsBrowserPushDenied;

  /// No description provided for @notificationsBrowserPushUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Browser notifications are not enabled on this server'**
  String get notificationsBrowserPushUnavailable;

  /// No description provided for @notificationsBrowserPushFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not enable browser notifications'**
  String get notificationsBrowserPushFailed;

  /// No description provided for @eventMention.
  ///
  /// In en, this message translates to:
  /// **'Mentions'**
  String get eventMention;

  /// No description provided for @eventAssigned.
  ///
  /// In en, this message translates to:
  /// **'Work assigned to me'**
  String get eventAssigned;

  /// No description provided for @eventStatusChanged.
  ///
  /// In en, this message translates to:
  /// **'Work status changes'**
  String get eventStatusChanged;

  /// No description provided for @eventComment.
  ///
  /// In en, this message translates to:
  /// **'New comment'**
  String get eventComment;

  /// No description provided for @eventBugReported.
  ///
  /// In en, this message translates to:
  /// **'Bug report'**
  String get eventBugReported;

  /// No description provided for @eventHandover.
  ///
  /// In en, this message translates to:
  /// **'Handover'**
  String get eventHandover;

  /// No description provided for @eventDigest.
  ///
  /// In en, this message translates to:
  /// **'Periodic digest'**
  String get eventDigest;

  /// No description provided for @eventVoiceFailed.
  ///
  /// In en, this message translates to:
  /// **'Transcription failure'**
  String get eventVoiceFailed;

  /// No description provided for @eventUnknown.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get eventUnknown;

  /// No description provided for @progressDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressDashboardTitle;

  /// No description provided for @progressKpiOpenBugs.
  ///
  /// In en, this message translates to:
  /// **'Open bugs'**
  String get progressKpiOpenBugs;

  /// No description provided for @progressKpiOpenTasks.
  ///
  /// In en, this message translates to:
  /// **'Open tasks'**
  String get progressKpiOpenTasks;

  /// No description provided for @progressKpiDoneThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Done this week'**
  String get progressKpiDoneThisWeek;

  /// No description provided for @progressKpiOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get progressKpiOverdue;

  /// No description provided for @progressKpiUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get progressKpiUnassigned;

  /// No description provided for @progressActiveProjects.
  ///
  /// In en, this message translates to:
  /// **'Active projects'**
  String get progressActiveProjects;

  /// No description provided for @progressNoProjects.
  ///
  /// In en, this message translates to:
  /// **'No projects in this space yet'**
  String get progressNoProjects;

  /// No description provided for @progressCycleProgress.
  ///
  /// In en, this message translates to:
  /// **'Cycle progress'**
  String get progressCycleProgress;

  /// No description provided for @progressCycle.
  ///
  /// In en, this message translates to:
  /// **'Cycle'**
  String get progressCycle;

  /// No description provided for @progressSyncOk.
  ///
  /// In en, this message translates to:
  /// **'In sync with Plane'**
  String get progressSyncOk;

  /// No description provided for @progressSyncLagging.
  ///
  /// In en, this message translates to:
  /// **'Plane sync is slow'**
  String get progressSyncLagging;

  /// No description provided for @progressSyncDown.
  ///
  /// In en, this message translates to:
  /// **'Connection to Plane is down'**
  String get progressSyncDown;

  /// No description provided for @progressLastSync.
  ///
  /// In en, this message translates to:
  /// **'Last sync'**
  String get progressLastSync;

  /// No description provided for @progressNewFeatures.
  ///
  /// In en, this message translates to:
  /// **'Recently completed features'**
  String get progressNewFeatures;

  /// No description provided for @progressFixedBugs.
  ///
  /// In en, this message translates to:
  /// **'Fixed bugs'**
  String get progressFixedBugs;

  /// No description provided for @progressReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get progressReports;

  /// No description provided for @progressWorkItems.
  ///
  /// In en, this message translates to:
  /// **'Work items'**
  String get progressWorkItems;

  /// No description provided for @progressNoWorkItems.
  ///
  /// In en, this message translates to:
  /// **'No work items match these filters'**
  String get progressNoWorkItems;

  /// No description provided for @progressFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get progressFilterAll;

  /// No description provided for @progressFilterMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get progressFilterMine;

  /// No description provided for @progressFilterAnyone.
  ///
  /// In en, this message translates to:
  /// **'All members'**
  String get progressFilterAnyone;

  /// No description provided for @progressFilterKindTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get progressFilterKindTask;

  /// No description provided for @progressFilterKindBug.
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get progressFilterKindBug;

  /// No description provided for @progressFilterState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get progressFilterState;

  /// No description provided for @progressFilterPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get progressFilterPriority;

  /// No description provided for @progressFilterAssignee.
  ///
  /// In en, this message translates to:
  /// **'Assignee'**
  String get progressFilterAssignee;

  /// No description provided for @progressLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get progressLoadMore;

  /// No description provided for @progressLoadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load more'**
  String get progressLoadMoreFailed;

  /// No description provided for @progressTeamPlanning.
  ///
  /// In en, this message translates to:
  /// **'Team planning'**
  String get progressTeamPlanning;

  /// No description provided for @progressTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Work item details'**
  String get progressTaskTitle;

  /// No description provided for @progressEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get progressEdit;

  /// No description provided for @progressState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get progressState;

  /// No description provided for @progressPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get progressPriority;

  /// No description provided for @progressAssignee.
  ///
  /// In en, this message translates to:
  /// **'Assignee'**
  String get progressAssignee;

  /// No description provided for @progressUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get progressUnassigned;

  /// No description provided for @progressCycleLabel.
  ///
  /// In en, this message translates to:
  /// **'Cycle'**
  String get progressCycleLabel;

  /// No description provided for @progressNoCycle.
  ///
  /// In en, this message translates to:
  /// **'No cycle'**
  String get progressNoCycle;

  /// No description provided for @progressDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get progressDueDate;

  /// No description provided for @progressEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimate'**
  String get progressEstimate;

  /// No description provided for @progressLabels.
  ///
  /// In en, this message translates to:
  /// **'Labels'**
  String get progressLabels;

  /// No description provided for @progressCreatedBy.
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get progressCreatedBy;

  /// No description provided for @progressCreatedAt.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get progressCreatedAt;

  /// No description provided for @progressDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get progressDescription;

  /// No description provided for @progressReproSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps to reproduce'**
  String get progressReproSteps;

  /// No description provided for @progressChecklist.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get progressChecklist;

  /// No description provided for @progressAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get progressAttachments;

  /// No description provided for @progressVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice note'**
  String get progressVoice;

  /// No description provided for @progressRelations.
  ///
  /// In en, this message translates to:
  /// **'Dependencies'**
  String get progressRelations;

  /// No description provided for @progressBlockedBy.
  ///
  /// In en, this message translates to:
  /// **'Blocked by'**
  String get progressBlockedBy;

  /// No description provided for @progressBlocks.
  ///
  /// In en, this message translates to:
  /// **'Blocks'**
  String get progressBlocks;

  /// No description provided for @progressNoRelations.
  ///
  /// In en, this message translates to:
  /// **'No dependencies'**
  String get progressNoRelations;

  /// No description provided for @progressAddRelation.
  ///
  /// In en, this message translates to:
  /// **'Add dependency'**
  String get progressAddRelation;

  /// No description provided for @progressRemoveRelation.
  ///
  /// In en, this message translates to:
  /// **'Remove dependency'**
  String get progressRemoveRelation;

  /// No description provided for @progressRemoveRelationConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove this dependency?'**
  String get progressRemoveRelationConfirm;

  /// No description provided for @progressPickWorkItem.
  ///
  /// In en, this message translates to:
  /// **'Choose a work item'**
  String get progressPickWorkItem;

  /// No description provided for @progressSearchWorkItems.
  ///
  /// In en, this message translates to:
  /// **'Search work item titles'**
  String get progressSearchWorkItems;

  /// No description provided for @progressNoPickable.
  ///
  /// In en, this message translates to:
  /// **'No other work item to choose'**
  String get progressNoPickable;

  /// No description provided for @progressComments.
  ///
  /// In en, this message translates to:
  /// **'Discussion'**
  String get progressComments;

  /// No description provided for @progressNoComments.
  ///
  /// In en, this message translates to:
  /// **'No comments yet'**
  String get progressNoComments;

  /// No description provided for @progressCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Write a comment…'**
  String get progressCommentHint;

  /// No description provided for @progressSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get progressSend;

  /// No description provided for @progressOneVoiceOnly.
  ///
  /// In en, this message translates to:
  /// **'Each comment can have only one voice note'**
  String get progressOneVoiceOnly;

  /// No description provided for @progressEdited.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get progressEdited;

  /// No description provided for @progressViewerReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Your role is read-only'**
  String get progressViewerReadOnly;

  /// No description provided for @progressCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get progressCancel;

  /// No description provided for @progressConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get progressConfirm;

  /// No description provided for @progressSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get progressSave;

  /// No description provided for @progressEditSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit and reassign'**
  String get progressEditSheetTitle;

  /// No description provided for @progressHandoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Handover note (optional)'**
  String get progressHandoverTitle;

  /// No description provided for @progressHandoverHint.
  ///
  /// In en, this message translates to:
  /// **'Describe what you are handing over…'**
  String get progressHandoverHint;

  /// No description provided for @progressSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save; the changes were reverted'**
  String get progressSaveFailed;

  /// No description provided for @progressCommentFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the comment'**
  String get progressCommentFailed;

  /// No description provided for @progressRelationFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not change the dependency'**
  String get progressRelationFailed;

  /// No description provided for @progressNoChanges.
  ///
  /// In en, this message translates to:
  /// **'Nothing changed'**
  String get progressNoChanges;

  /// No description provided for @progressUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading file…'**
  String get progressUploading;

  /// No description provided for @progressTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'Team planning'**
  String get progressTeamTitle;

  /// No description provided for @progressNoTeamData.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show'**
  String get progressNoTeamData;

  /// No description provided for @progressDoneOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{done} of {total} item} other{{done} of {total} items}}'**
  String progressDoneOfTotal(num count, String done, String total);

  /// No description provided for @progressPercentComplete.
  ///
  /// In en, this message translates to:
  /// **'{percent} complete'**
  String progressPercentComplete(String percent);

  /// No description provided for @progressActiveCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{n} active item} other{{n} active items}}'**
  String progressActiveCount(num count, String n);

  /// No description provided for @progressWorkloadShare.
  ///
  /// In en, this message translates to:
  /// **'Share of active work: {percent}'**
  String progressWorkloadShare(String percent);

  /// No description provided for @progressPointsValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{n} point} other{{n} points}}'**
  String progressPointsValue(num count, String n);

  /// No description provided for @progressStateBacklog.
  ///
  /// In en, this message translates to:
  /// **'Backlog'**
  String get progressStateBacklog;

  /// No description provided for @progressStateUnstarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get progressStateUnstarted;

  /// No description provided for @progressStateStarted.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get progressStateStarted;

  /// No description provided for @progressStateCompleted.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get progressStateCompleted;

  /// No description provided for @progressStateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get progressStateCancelled;

  /// No description provided for @progressPriorityUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get progressPriorityUrgent;

  /// No description provided for @progressPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get progressPriorityHigh;

  /// No description provided for @progressPriorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get progressPriorityMedium;

  /// No description provided for @progressPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get progressPriorityLow;

  /// No description provided for @progressKindTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get progressKindTask;

  /// No description provided for @progressKindBug.
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get progressKindBug;

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reportsTitle;

  /// No description provided for @reportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly report, project progress and sync events'**
  String get reportsSubtitle;

  /// No description provided for @reportsWeekStarting.
  ///
  /// In en, this message translates to:
  /// **'Week starting {date}'**
  String reportsWeekStarting(String date);

  /// No description provided for @reportsNoSpace.
  ///
  /// In en, this message translates to:
  /// **'No workspace selected.'**
  String get reportsNoSpace;

  /// No description provided for @reportsRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get reportsRetry;

  /// No description provided for @reportsSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync status'**
  String get reportsSyncTitle;

  /// No description provided for @reportsSyncOk.
  ///
  /// In en, this message translates to:
  /// **'In sync'**
  String get reportsSyncOk;

  /// No description provided for @reportsSyncLagging.
  ///
  /// In en, this message translates to:
  /// **'Lagging'**
  String get reportsSyncLagging;

  /// No description provided for @reportsSyncDown.
  ///
  /// In en, this message translates to:
  /// **'Down'**
  String get reportsSyncDown;

  /// No description provided for @reportsLastWebhook.
  ///
  /// In en, this message translates to:
  /// **'Last webhook'**
  String get reportsLastWebhook;

  /// No description provided for @reportsLastReconcile.
  ///
  /// In en, this message translates to:
  /// **'Last reconcile'**
  String get reportsLastReconcile;

  /// No description provided for @reportsPendingEvents.
  ///
  /// In en, this message translates to:
  /// **'Pending events'**
  String get reportsPendingEvents;

  /// No description provided for @reportsNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get reportsNever;

  /// No description provided for @reportsKpiTitle.
  ///
  /// In en, this message translates to:
  /// **'Indicators'**
  String get reportsKpiTitle;

  /// No description provided for @reportsKpiOpenBugs.
  ///
  /// In en, this message translates to:
  /// **'Open bugs'**
  String get reportsKpiOpenBugs;

  /// No description provided for @reportsKpiOpenTasks.
  ///
  /// In en, this message translates to:
  /// **'Open tasks'**
  String get reportsKpiOpenTasks;

  /// No description provided for @reportsKpiDoneThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Done this week'**
  String get reportsKpiDoneThisWeek;

  /// No description provided for @reportsKpiOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get reportsKpiOverdue;

  /// No description provided for @reportsKpiUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get reportsKpiUnassigned;

  /// No description provided for @reportsProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Project progress'**
  String get reportsProgressTitle;

  /// No description provided for @reportsNoProjects.
  ///
  /// In en, this message translates to:
  /// **'No projects to show.'**
  String get reportsNoProjects;

  /// No description provided for @reportsDoneOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String reportsDoneOfTotal(String done, String total);

  /// No description provided for @reportsDigestTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly project report'**
  String get reportsDigestTitle;

  /// No description provided for @reportsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get reportsCompleted;

  /// No description provided for @reportsOpened.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get reportsOpened;

  /// No description provided for @reportsOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get reportsOverdue;

  /// No description provided for @reportsNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get reportsNothing;

  /// No description provided for @reportsEventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync events'**
  String get reportsEventsTitle;

  /// No description provided for @reportsNoEvents.
  ///
  /// In en, this message translates to:
  /// **'No events yet.'**
  String get reportsNoEvents;

  /// No description provided for @reportsLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get reportsLoadMore;

  /// No description provided for @reportsLoadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load more events'**
  String get reportsLoadMoreFailed;

  /// No description provided for @reportsSourcePlaneWebhook.
  ///
  /// In en, this message translates to:
  /// **'Plane webhook'**
  String get reportsSourcePlaneWebhook;

  /// No description provided for @reportsSourceReconcile.
  ///
  /// In en, this message translates to:
  /// **'Reconcile'**
  String get reportsSourceReconcile;

  /// No description provided for @reportsSourceMcp.
  ///
  /// In en, this message translates to:
  /// **'MCP'**
  String get reportsSourceMcp;

  /// No description provided for @reportsSourceSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get reportsSourceSystem;

  /// No description provided for @reportsSourceStt.
  ///
  /// In en, this message translates to:
  /// **'Speech to text'**
  String get reportsSourceStt;

  /// No description provided for @reportsStateBacklog.
  ///
  /// In en, this message translates to:
  /// **'Backlog'**
  String get reportsStateBacklog;

  /// No description provided for @reportsStateUnstarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get reportsStateUnstarted;

  /// No description provided for @reportsStateStarted.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get reportsStateStarted;

  /// No description provided for @reportsStateCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get reportsStateCompleted;

  /// No description provided for @reportsStateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get reportsStateCancelled;

  /// No description provided for @spacesNoSpaces.
  ///
  /// In en, this message translates to:
  /// **'You are not a member of any space yet. Ask an admin to invite you.'**
  String get spacesNoSpaces;

  /// No description provided for @spacesLogout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get spacesLogout;

  /// No description provided for @spacesRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get spacesRetry;

  /// No description provided for @spacesSwitchSpace.
  ///
  /// In en, this message translates to:
  /// **'Switch space'**
  String get spacesSwitchSpace;

  /// No description provided for @spacesSpaceSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Workspace'**
  String get spacesSpaceSheetTitle;

  /// No description provided for @spacesNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found or no access'**
  String get spacesNotFound;

  /// No description provided for @spacesForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have access'**
  String get spacesForbidden;

  /// No description provided for @spacesNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get spacesNetwork;

  /// No description provided for @spacesGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get spacesGeneric;

  /// No description provided for @spacesRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get spacesRoleAdmin;

  /// No description provided for @spacesRoleMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get spacesRoleMember;

  /// No description provided for @spacesRoleViewer.
  ///
  /// In en, this message translates to:
  /// **'Viewer'**
  String get spacesRoleViewer;

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes and to-dos'**
  String get notesTitle;

  /// No description provided for @notesActionTooltip.
  ///
  /// In en, this message translates to:
  /// **'Notes and to-dos'**
  String get notesActionTooltip;

  /// No description provided for @notesTodosTitle.
  ///
  /// In en, this message translates to:
  /// **'My daily to-dos'**
  String get notesTodosTitle;

  /// No description provided for @notesNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notebook'**
  String get notesNotesTitle;

  /// No description provided for @notesAddTodo.
  ///
  /// In en, this message translates to:
  /// **'Add to-do'**
  String get notesAddTodo;

  /// No description provided for @notesTodoHint.
  ///
  /// In en, this message translates to:
  /// **'New to-do…'**
  String get notesTodoHint;

  /// No description provided for @notesNoTodos.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for this day'**
  String get notesNoTodos;

  /// No description provided for @notesNoNotes.
  ///
  /// In en, this message translates to:
  /// **'You have no notes'**
  String get notesNoNotes;

  /// No description provided for @notesToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notesToday;

  /// No description provided for @notesPrevWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get notesPrevWeek;

  /// No description provided for @notesNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get notesNextWeek;

  /// No description provided for @notesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get notesEdit;

  /// No description provided for @notesDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get notesDelete;

  /// No description provided for @notesMoveDay.
  ///
  /// In en, this message translates to:
  /// **'Move to another day'**
  String get notesMoveDay;

  /// No description provided for @notesSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get notesSave;

  /// No description provided for @notesCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get notesCancel;

  /// No description provided for @notesNewNote.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get notesNewNote;

  /// No description provided for @notesEditNote.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get notesEditNote;

  /// No description provided for @notesNoteTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get notesNoteTitleHint;

  /// No description provided for @notesNoteBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Note text…'**
  String get notesNoteBodyHint;

  /// No description provided for @notesToTask.
  ///
  /// In en, this message translates to:
  /// **'Convert to task'**
  String get notesToTask;

  /// No description provided for @notesChooseProject.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get notesChooseProject;

  /// No description provided for @notesKind.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get notesKind;

  /// No description provided for @notesKindTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get notesKindTask;

  /// No description provided for @notesKindBug.
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get notesKindBug;

  /// No description provided for @notesCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get notesCreate;

  /// No description provided for @notesCreated.
  ///
  /// In en, this message translates to:
  /// **'Created:'**
  String get notesCreated;

  /// No description provided for @notesOpenWorkItem.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get notesOpenWorkItem;

  /// No description provided for @notesNoProjects.
  ///
  /// In en, this message translates to:
  /// **'No project to choose'**
  String get notesNoProjects;

  /// No description provided for @notesFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Try again'**
  String get notesFailed;

  /// No description provided for @notesLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get notesLoadMore;

  /// No description provided for @notesConfirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete?'**
  String get notesConfirmDelete;

  /// No description provided for @missingApiUrl.
  ///
  /// In en, this message translates to:
  /// **'This build has no server address. Rebuild the app with --dart-define=TEAMHUB_API_URL=https://your-server'**
  String get missingApiUrl;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
