// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appName => 'تیم‌هاب';

  @override
  String get tabProgress => 'پیشرفت';

  @override
  String get tabMessages => 'پیام‌ها';

  @override
  String get tabBug => 'گزارش باگ';

  @override
  String get tabAi => 'هوش مصنوعی';

  @override
  String get loginTitle => 'ورود';

  @override
  String get comingSoon => 'به‌زودی';

  @override
  String tabMessagesUnread(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'پیام‌ها: $n پیام خوانده‌نشده',
    );
    return '$_temp0';
  }

  @override
  String get brandLockupLabel => 'تراوا · تیم‌هاب';

  @override
  String percentValue(String value) {
    return '$value٪';
  }

  @override
  String get decimalSeparator => '٫';

  @override
  String dateTimeJoined(String date, String time) {
    return '$date، $time';
  }

  @override
  String get timeJustNow => 'همین الان';

  @override
  String timeMinutesAgo(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n دقیقه پیش',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n ساعت پیش',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'دیروز';

  @override
  String timeDaysAgo(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n روز پیش',
    );
    return '$_temp0';
  }

  @override
  String sizeBytes(String n) {
    return '$n بایت';
  }

  @override
  String sizeKilobytes(String n) {
    return '$n کیلوبایت';
  }

  @override
  String sizeMegabytes(String n) {
    return '$n مگابایت';
  }

  @override
  String sizeGigabytes(String n) {
    return '$n گیگابایت';
  }

  @override
  String jalaliMonth(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'm1': 'فروردین',
      'm2': 'اردیبهشت',
      'm3': 'خرداد',
      'm4': 'تیر',
      'm5': 'مرداد',
      'm6': 'شهریور',
      'm7': 'مهر',
      'm8': 'آبان',
      'm9': 'آذر',
      'm10': 'دی',
      'm11': 'بهمن',
      'm12': 'اسفند',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String weekdayName(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'd0': 'شنبه',
      'd1': 'یک‌شنبه',
      'd2': 'دوشنبه',
      'd3': 'سه‌شنبه',
      'd4': 'چهارشنبه',
      'd5': 'پنج‌شنبه',
      'd6': 'جمعه',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String weekdayLetter(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'd0': 'ش',
      'd1': 'ی',
      'd2': 'د',
      'd3': 'س',
      'd4': 'چ',
      'd5': 'پ',
      'd6': 'ج',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get unexpectedErrorRetry => 'خطای غیرمنتظره رخ داد. دوباره تلاش کنید.';

  @override
  String get unexpectedError => 'خطای غیرمنتظره رخ داد.';

  @override
  String get authOtpInvalid => 'کد واردشده نادرست است.';

  @override
  String get authOtpExpired => 'کد منقضی شده است. کد جدید دریافت کنید.';

  @override
  String get authInvitationInvalid =>
      'دعوتی برای این حساب پیدا نشد. ورود فقط با دعوت مدیر ممکن است.';

  @override
  String get authMethodDisabled => 'این روش ورود در حال حاضر غیرفعال است.';

  @override
  String get authAttemptsExceeded =>
      'تعداد تلاش‌های ناموفق زیاد است. بعداً کد جدید دریافت کنید.';

  @override
  String get authProviderUnavailable =>
      'ارسال کد در حال حاضر ممکن نیست. کمی بعد دوباره تلاش کنید.';

  @override
  String get authEmailChangeNotAllowed => 'ایمیل حساب قابل تغییر نیست.';

  @override
  String get authRateLimited =>
      'تعداد درخواست‌ها زیاد است. کمی بعد دوباره تلاش کنید.';

  @override
  String authRateLimitedSeconds(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعداد درخواست‌ها زیاد است. $n ثانیه دیگر دوباره تلاش کنید.',
    );
    return '$_temp0';
  }

  @override
  String get authValidation => 'اطلاعات واردشده معتبر نیست.';

  @override
  String get authNotFound => 'پیدا نشد یا دسترسی ندارید.';

  @override
  String get authSessionInvalid => 'نشست شما معتبر نیست. دوباره وارد شوید.';

  @override
  String get authForbidden => 'دسترسی لازم را ندارید.';

  @override
  String get authNetwork => 'اتصال به اینترنت برقرار نیست.';

  @override
  String get loginInviteOnly => 'ورود فقط با دعوت مدیر ممکن است';

  @override
  String get loginEnterEmail => 'ایمیل خود را وارد کنید.';

  @override
  String get loginEnterPhone => 'شمارهٔ موبایل خود را وارد کنید.';

  @override
  String loginCodeSentEmail(String email) {
    return 'کد ارسال‌شده به $email را وارد کنید. صندوق ورودی و پوشهٔ هرزنامه (Spam) را بررسی کنید.';
  }

  @override
  String loginCodeSentPhone(String phone) {
    return 'کد ارسال‌شده به $phone را وارد کنید.';
  }

  @override
  String get loginEmailLabel => 'ایمیل';

  @override
  String get loginPhoneLabel => 'شمارهٔ موبایل';

  @override
  String get loginSendCode => 'ارسال کد';

  @override
  String loginSendCodeCountdown(String n) {
    return 'ارسال کد ($n)';
  }

  @override
  String get loginCodeLabel => 'کد تأیید';

  @override
  String get loginSubmit => 'ورود';

  @override
  String get loginChangeEmail => 'تغییر ایمیل';

  @override
  String get loginChangePhone => 'تغییر شماره';

  @override
  String get loginResend => 'ارسال دوباره';

  @override
  String loginResendCountdown(String n) {
    return 'ارسال دوباره ($n)';
  }

  @override
  String get loginPhoneHint => '۰۹۱۲۱۲۳۴۵۶۷۸';

  @override
  String get loginInvalidEmail => 'ایمیل معتبر نیست. مثال: name@example.com';

  @override
  String get loginInvalidPhone => 'شمارهٔ موبایل معتبر نیست. مثال: ۰۹۱۲۱۲۳۴۵۶۷';

  @override
  String get loginCodeLength => 'کد باید ۴ تا ۸ رقم باشد.';

  @override
  String get accountTitle => 'حساب کاربری';

  @override
  String get accountSignOut => 'خروج';

  @override
  String get accountRetry => 'تلاش دوباره';

  @override
  String get accountNameLength => 'نام باید بین ۱ تا ۱۰۰ نویسه باشد.';

  @override
  String get accountSaved => 'ذخیره شد.';

  @override
  String get accountProfile => 'مشخصات';

  @override
  String get accountPhone => 'شمارهٔ موبایل';

  @override
  String get accountEmail => 'ایمیل';

  @override
  String get accountName => 'نام';

  @override
  String get accountSave => 'ذخیره';

  @override
  String get accountTheme => 'پوسته';

  @override
  String get themeSystem => 'سیستم';

  @override
  String get themeDark => 'تیره';

  @override
  String get themeLight => 'روشن';

  @override
  String get accountLanguage => 'زبان';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePersian => 'فارسی';

  @override
  String get sessionRevokeTitle => 'خروج دستگاه';

  @override
  String sessionRevokeConfirm(String device) {
    return 'نشست «$device» بسته شود؟';
  }

  @override
  String get sessionCancel => 'انصراف';

  @override
  String get sessionClose => 'بستن نشست';

  @override
  String get sessionUnknownDevice => 'دستگاه ناشناس';

  @override
  String get sessionsTitle => 'دستگاه‌های وارد‌شده';

  @override
  String get sessionsEmpty => 'دستگاهی ثبت نشده است.';

  @override
  String get sessionThisDevice => 'این دستگاه';

  @override
  String get sessionRevokeTooltip => 'خروج این دستگاه';

  @override
  String get adminEntryTitle => 'مدیریت';

  @override
  String get adminEntryProjects => 'مدیریت پروژه‌ها';

  @override
  String get adminEntrySubtitle => 'ساخت، ویرایش و حذف پروژه‌های فضا';

  @override
  String get adminPageTitle => 'مدیریت پروژه‌ها';

  @override
  String get adminNotAllowed => 'این بخش فقط برای مدیر کل در دسترس است.';

  @override
  String get adminSpaceLabel => 'فضا';

  @override
  String get adminNoSpaces => 'هیچ فضایی وجود ندارد.';

  @override
  String get adminEmpty => 'هنوز پروژه‌ای در این فضا نیست.';

  @override
  String get adminNewProject => 'پروژهٔ جدید';

  @override
  String get adminHiddenBadge => 'مخفی';

  @override
  String get adminPlaneBadge => 'متصل به Plane';

  @override
  String get adminEdit => 'ویرایش';

  @override
  String get adminDelete => 'حذف';

  @override
  String get adminMenuTooltip => 'گزینه‌ها';

  @override
  String get adminFormCreateTitle => 'پروژهٔ جدید';

  @override
  String get adminFormEditTitle => 'ویرایش پروژه';

  @override
  String get adminFieldName => 'نام پروژه';

  @override
  String get adminFieldDescription => 'توضیحات (اختیاری)';

  @override
  String get adminFieldPlane => 'شناسهٔ پروژه در Plane (اختیاری)';

  @override
  String get adminHiddenTitle => 'پروژهٔ مخفی';

  @override
  String get adminHiddenHelp =>
      'فقط اعضای انتخاب‌شده و مدیر کل آن را می‌بینند. بقیهٔ اعضای فضا پروژه را نمی‌بینند.';

  @override
  String get adminMembersTitle => 'اعضای پروژه';

  @override
  String get adminMembersEmpty => 'این فضا عضوی ندارد.';

  @override
  String get adminMembersLoadFailed =>
      'فهرست اعضا بارگذاری نشد. ذخیره، اعضای فعلی را تغییر نمی‌دهد.';

  @override
  String get adminSave => 'ذخیره';

  @override
  String get adminCreate => 'ساخت پروژه';

  @override
  String get adminCancel => 'انصراف';

  @override
  String get adminRetry => 'تلاش دوباره';

  @override
  String get adminNameRequired => 'نام پروژه الزامی است.';

  @override
  String get adminNameTooLong => 'نام پروژه حداکثر ۸۰ نویسه می‌تواند باشد.';

  @override
  String get adminCreated => 'پروژه ساخته شد.';

  @override
  String get adminUpdated => 'تغییرات ذخیره شد.';

  @override
  String get adminDeleted => 'پروژه حذف شد.';

  @override
  String get adminDeleteTitle => 'حذف پروژه';

  @override
  String get adminDeleteConfirm => 'حذف';

  @override
  String get adminConflict =>
      'این پروژه الان قابل حذف نیست. وضعیت آن را بررسی و دوباره تلاش کنید.';

  @override
  String adminDeleteBody(String name) {
    return 'پروژهٔ «$name» حذف شود؟ پس از حذف، دیگر در فهرست پروژه‌ها نمایش داده نمی‌شود.';
  }

  @override
  String get aiSubtitle => 'اتصال Claude به TeamHub از طریق سرور MCP';

  @override
  String get aiHowToTitle => 'اتصال Claude';

  @override
  String get aiServerUrl => 'نشانی سرور MCP';

  @override
  String get aiTransport => 'نوع اتصال';

  @override
  String get aiAuthHeader => 'هدر احراز هویت';

  @override
  String get aiCopyUrl => 'کپی نشانی';

  @override
  String get aiCopyHeader => 'کپی هدر';

  @override
  String get aiCopied => 'کپی شد';

  @override
  String get aiToolsTitle => 'ابزارها';

  @override
  String get aiWriteToolsNote =>
      'ابزارهای نوشتن در فهرست رویدادهای همگام‌سازی ثبت می‌شوند.';

  @override
  String get aiStepsTitle => 'مراحل';

  @override
  String get aiStep1 =>
      'یک توکن جدید بسازید و مقدار آن را کپی کنید. توکن فقط یک بار نمایش داده می‌شود.';

  @override
  String get aiStep2 =>
      'در Claude به Settings ← Connectors بروید و Add custom connector را بزنید.';

  @override
  String get aiStep3 => 'نشانی سرور بالا را در فیلد آدرس وارد کنید.';

  @override
  String get aiStep4 =>
      'توکن را به‌عنوان Bearer token وارد کنید؛ یعنی هدر Authorization با مقدار Bearer و توکن.';

  @override
  String get aiTokensTitle => 'توکن‌های MCP';

  @override
  String get aiNewToken => 'توکن جدید';

  @override
  String get aiNoTokens => 'هنوز توکن MCP ندارید.';

  @override
  String get aiTokenPrefix => 'پیشوند';

  @override
  String get aiCreatedAt => 'ساخته شده';

  @override
  String get aiLastUsed => 'آخرین استفاده';

  @override
  String get aiNeverUsed => 'هرگز';

  @override
  String get aiExpiresAt => 'انقضا';

  @override
  String get aiNoExpiry => 'بدون تاریخ انقضا';

  @override
  String get aiRevoke => 'ابطال';

  @override
  String get aiRevokeTitle => 'ابطال توکن';

  @override
  String get aiRevokeConfirm => 'این توکن ابطال شود؟';

  @override
  String get aiRevoked => 'توکن ابطال شد';

  @override
  String get aiCancel => 'انصراف';

  @override
  String get aiCreate => 'ساختن';

  @override
  String get aiClose => 'بستن';

  @override
  String get aiTokenNameLabel => 'نام توکن';

  @override
  String get aiTokenNameHint => 'مثلاً claude-desktop';

  @override
  String get aiTokenNameRequired => 'نام توکن را وارد کنید';

  @override
  String get aiExpiryLabel => 'تاریخ انقضا';

  @override
  String get aiExpiry30 => '۳۰ روز';

  @override
  String get aiExpiry90 => '۹۰ روز';

  @override
  String get aiExpiry365 => '۱ سال';

  @override
  String get aiTokenCreatedTitle => 'توکن ساخته شد';

  @override
  String get aiSecretWarning => 'این توکن فقط یک بار نمایش داده می‌شود.';

  @override
  String get aiCopyToken => 'کپی توکن';

  @override
  String get mcpTokenPlaceholder => 'توکن';

  @override
  String get bugHeader => 'ورود سریع داده';

  @override
  String get bugKindBug => 'گزارش باگ جدید';

  @override
  String get bugKindTask => 'تسک جدید پروژه';

  @override
  String get bugProject => 'پروژه';

  @override
  String get bugNoProjects => 'در این فضا پروژه‌ای وجود ندارد';

  @override
  String get bugMembersLoading => 'در حال بارگذاری اعضای پروژه…';

  @override
  String get bugMembersFailed => 'فهرست اعضا بارگذاری نشد';

  @override
  String get bugTitle => 'عنوان';

  @override
  String get bugTitleHint => 'مثلاً: عدم نمایش نرخ لحظه‌ای طلا در ویجت اصلی';

  @override
  String get bugTitleRequired => 'عنوان الزامی است';

  @override
  String get bugRequired => 'اجباری';

  @override
  String get bugTitleTooLong => 'حداکثر ۲۰۰ نویسه مجاز است';

  @override
  String get bugAssignee => 'مسئول';

  @override
  String get bugNoAssignee => 'بدون مسئول';

  @override
  String get bugPriority => 'اولویت';

  @override
  String get bugPriorityUrgent => 'فوری';

  @override
  String get bugPriorityHigh => 'بالا';

  @override
  String get bugPriorityMedium => 'متوسط';

  @override
  String get bugPriorityLow => 'کم';

  @override
  String get bugDescription => 'توضیحات';

  @override
  String get bugDescriptionHint => 'شرح مشکل یا کار مورد نظر';

  @override
  String get bugReproSteps => 'مراحل بازتولید';

  @override
  String get bugReproStepsHint => '۱. … ۲. …';

  @override
  String get bugAttachments => 'ضمیمه و ویس';

  @override
  String get bugCreateInPlane => 'ساخت Work Item در Plane';

  @override
  String get bugCreateInPlaneHint => 'ثبت در چرخه‌ی فعال تیم';

  @override
  String get bugEmailAssignee => 'اطلاع‌رسانی ایمیلی سریع';

  @override
  String get bugEmailAssigneeHint => 'ارسال ایمیل به مسئول تسک';

  @override
  String get bugSubmitBug => 'ثبت باگ و همگام‌سازی با Plane';

  @override
  String get bugSubmitTask => 'ثبت تسک و همگام‌سازی با Plane';

  @override
  String get bugSending => 'در حال ارسال…';

  @override
  String get bugWaitUploads => 'صبر کنید تا بارگذاری ضمیمه‌ها تمام شود';

  @override
  String get bugAttachmentFailed =>
      'بارگذاری یک یا چند ضمیمه ناموفق بود؛ آن را حذف یا دوباره امتحان کنید';

  @override
  String get bugCreated => 'آیتم با موفقیت ثبت شد';

  @override
  String get bugView => 'مشاهده';

  @override
  String get bugDismiss => 'بستن';

  @override
  String get bugInsertTranscript => 'درج در متن';

  @override
  String get bugPlaneUnavailable =>
      'Plane در دسترس نیست؛ دوباره تلاش کنید. اطلاعات فرم حفظ شد';

  @override
  String get bugValidation => 'برخی مقادیر فرم معتبر نیستند';

  @override
  String get mediaFileTooLarge => 'حجم فایل بیشتر از ۱۰ مگابایت است';

  @override
  String get mediaNotFound => 'پیدا نشد یا دسترسی ندارید';

  @override
  String get mediaVoiceTooLong => 'مدت ویس بیشتر از ۵ دقیقه است';

  @override
  String get mediaUnsupportedMedia => 'این نوع فایل پشتیبانی نمی‌شود';

  @override
  String get mediaOffline => 'اتصال به سرور برقرار نشد. اینترنت را بررسی کنید';

  @override
  String get mediaRateLimited =>
      'تعداد درخواست‌ها زیاد است؛ کمی بعد دوباره تلاش کنید';

  @override
  String get mediaSessionExpired => 'نشست شما منقضی شده است؛ دوباره وارد شوید';

  @override
  String get mediaGeneric => 'خطایی رخ داد؛ دوباره تلاش کنید';

  @override
  String get mediaAttach => 'افزودن ضمیمه';

  @override
  String get mediaAttachImage => 'تصویر';

  @override
  String get mediaAttachVideo => 'ویدیو';

  @override
  String get mediaAttachAudio => 'فایل صوتی';

  @override
  String get mediaAttachFile => 'فایل';

  @override
  String get mediaAttachLimit => 'حداکثر ۱۰ فایل می‌توان ضمیمه کرد';

  @override
  String get mediaRemove => 'حذف';

  @override
  String get mediaRetry => 'تلاش دوباره';

  @override
  String get mediaUploading => 'در حال بارگذاری…';

  @override
  String get mediaUploaded => 'بارگذاری شد';

  @override
  String get mediaCancel => 'لغو';

  @override
  String get mediaStartRecording => 'شروع ضبط ویس';

  @override
  String get mediaStopRecording => 'پایان ضبط';

  @override
  String get mediaCancelRecording => 'لغو ضبط';

  @override
  String get mediaRecording => 'در حال ضبط';

  @override
  String get mediaSendingVoice => 'در حال ارسال ویس…';

  @override
  String get mediaRecordingTooShort => 'ضبط خیلی کوتاه بود';

  @override
  String get mediaMicTitle => 'دسترسی به میکروفون';

  @override
  String get mediaMicExplain =>
      'برای ضبط ویس، تیم‌هاب به میکروفون گوشی شما نیاز دارد. صدا فقط هنگام ضبط گرفته می‌شود و همراه متن پیاده‌شده‌اش نگهداری می‌شود.';

  @override
  String get mediaMicContinue => 'ادامه';

  @override
  String get mediaMicDenied =>
      'دسترسی به میکروفون داده نشد. از تنظیمات دستگاه یا مرورگر اجازه دهید.';

  @override
  String get mediaRecordFailed => 'ضبط صدا ممکن نشد';

  @override
  String get mediaPlay => 'پخش';

  @override
  String get mediaPause => 'توقف';

  @override
  String get mediaPlayFailed => 'پخش ویس ممکن نشد';

  @override
  String get mediaInsertTranscript => 'درج در متن';

  @override
  String get mediaTranscript => 'متن پیاده‌شده';

  @override
  String get mediaStillConverting => 'هنوز در حال تبدیل…';

  @override
  String get mediaNoTranscript => 'متنی تشخیص داده نشد';

  @override
  String get mediaStatusQueued => 'در صف';

  @override
  String get mediaStatusProcessing => 'در حال تبدیل';

  @override
  String get mediaStatusDone => 'آماده';

  @override
  String get mediaStatusFailed => 'خطا';

  @override
  String get mediaVoiceNote => 'ویس';

  @override
  String get mediaDemoTitle => 'آزمایش رسانه (فقط توسعه)';

  @override
  String get mediaDemoHint => 'متن را بنویسید…';

  @override
  String get voiceErrorTimeout => 'تبدیل گفتار به متن زمان زیادی طول کشید';

  @override
  String get voiceErrorUnavailable => 'سرویس تبدیل گفتار فعلاً در دسترس نیست';

  @override
  String get voiceErrorUnreadable => 'فایل صوتی خوانده نشد';

  @override
  String get voiceErrorTooLarge => 'حجم فایل صوتی زیاد است';

  @override
  String get voiceErrorGone => 'فایل صوتی دیگر در دسترس نیست';

  @override
  String get voiceErrorGeneric => 'تبدیل گفتار به متن ناموفق بود';

  @override
  String get messagesChannelsTitle => 'گفتگوها';

  @override
  String get messagesNoChannels => 'هنوز کانالی وجود ندارد.';

  @override
  String get messagesChannelFallbackTitle => 'گفتگو';

  @override
  String get messagesGeneralChannel => 'عمومی';

  @override
  String get messagesProjectChannel => 'پروژه';

  @override
  String get messagesNoMessagesYet =>
      'هنوز پیامی ارسال نشده. اولین پیام را بنویسید.';

  @override
  String get messagesNoThreadReplies => 'هنوز پاسخی ثبت نشده.';

  @override
  String get messagesNoLastMessage => 'بدون پیام';

  @override
  String get messagesLastMessage => 'آخرین پیام';

  @override
  String get messagesToday => 'امروز';

  @override
  String get messagesYesterday => 'دیروز';

  @override
  String get messagesDeleted => 'این پیام حذف شد';

  @override
  String get messagesEdited => 'ویرایش‌شده';

  @override
  String get messagesMe => 'من';

  @override
  String get messagesReplies => 'پاسخ‌ها';

  @override
  String get messagesReplySingle => 'پاسخ';

  @override
  String get messagesLoadOlderFailed => 'بارگذاری پیام‌های قبلی ناموفق بود';

  @override
  String get messagesLoadingOlder => 'در حال بارگذاری…';

  @override
  String get messagesThreadTitle => 'رشته گفتگو';

  @override
  String get messagesThreadParent => 'پیام اصلی';

  @override
  String get messagesHint => 'پیام خود را بنویسید...';

  @override
  String get messagesHintTask => 'عنوان تسک و شرح کار...';

  @override
  String get messagesHintBug => 'شرح باگ، رفتار غیرمنتظره و لاگ...';

  @override
  String get messagesHintReply => 'پاسخ خود را بنویسید...';

  @override
  String get messagesKindChat => 'گفتگو';

  @override
  String get messagesKindTask => 'تسک';

  @override
  String get messagesKindBug => 'باگ';

  @override
  String get messagesSend => 'ارسال';

  @override
  String get messagesSendFailed => 'ارسال پیام ناموفق بود';

  @override
  String get messagesUploadInProgress => 'منتظر پایان بارگذاری ضمیمه‌ها بمانید';

  @override
  String get messagesViewerReadOnly =>
      'نقش شما مشاهده‌گر است و فقط می‌توانید بخوانید.';

  @override
  String get messagesActionCopy => 'کپی متن';

  @override
  String get messagesActionEdit => 'ویرایش';

  @override
  String get messagesActionDelete => 'حذف';

  @override
  String get messagesActionReply => 'پاسخ در رشته';

  @override
  String get messagesActionConvert => 'تبدیل به تسک';

  @override
  String get messagesCopied => 'متن کپی شد';

  @override
  String get messagesDeleteConfirm => 'این پیام حذف شود؟';

  @override
  String get messagesCancel => 'انصراف';

  @override
  String get messagesSave => 'ذخیره';

  @override
  String get messagesConvertTitle => 'تبدیل پیام به کار';

  @override
  String get messagesConvertTitleField => 'عنوان';

  @override
  String get messagesConvertTask => 'تسک';

  @override
  String get messagesConvertBug => 'باگ';

  @override
  String get messagesConvertCreate => 'ایجاد';

  @override
  String get messagesConvertDone => 'کار ساخته شد';

  @override
  String get messagesConvertConflict => 'این پیام قبلاً تبدیل شده است';

  @override
  String get messagesConvertPlaneDown =>
      'سرویس Plane در دسترس نیست؛ بعداً تلاش کنید';

  @override
  String get messagesOpenWorkItem => 'مشاهده';

  @override
  String get messagesAttachment => 'ضمیمه';

  @override
  String get messagesImageFailed => 'تصویر بارگذاری نشد';

  @override
  String get messagesStateBacklog => 'در انتظار';

  @override
  String get messagesStateUnstarted => 'شروع‌نشده';

  @override
  String get messagesStateStarted => 'در حال انجام';

  @override
  String get messagesStateCompleted => 'انجام‌شده';

  @override
  String get messagesStateCancelled => 'لغو‌شده';

  @override
  String get messagesPriorityUrgent => 'فوری';

  @override
  String get messagesPriorityHigh => 'اولویت بالا';

  @override
  String get messagesPriorityMedium => 'اولویت متوسط';

  @override
  String get messagesPriorityLow => 'اولویت پایین';

  @override
  String get notificationsTitle => 'اعلان‌ها';

  @override
  String get notificationsBellTooltip => 'اعلان‌ها';

  @override
  String get notificationsMarkAllRead => 'همه خوانده شد';

  @override
  String get notificationsEmpty => 'اعلانی ندارید';

  @override
  String get notificationsLoadMore => 'نمایش بیشتر';

  @override
  String get notificationsPreferences => 'تنظیمات اعلان';

  @override
  String get notificationsActionFailed => 'انجام نشد. دوباره تلاش کنید';

  @override
  String get notificationsPrefsTitle => 'تنظیمات اعلان‌ها';

  @override
  String get notificationsChannelsSection => 'روش دریافت';

  @override
  String get notificationsEventsSection => 'رویدادها';

  @override
  String get notificationsInApp => 'اعلان درون‌برنامه';

  @override
  String get notificationsInAppHint => 'نمایش در مرکز اعلان‌ها';

  @override
  String get notificationsEmail => 'ایمیل';

  @override
  String get notificationsEmailHint => 'ارسال اعلان به ایمیل شما';

  @override
  String get notificationsWebPush => 'اعلان مرورگر';

  @override
  String get notificationsWebPushHint => 'نمایش اعلان در مرورگر';

  @override
  String get notificationsSave => 'ذخیره';

  @override
  String get notificationsSaved => 'تنظیمات ذخیره شد';

  @override
  String get notificationsEnableBrowserPush => 'فعال‌سازی اعلان مرورگر';

  @override
  String get notificationsBrowserPushDone => 'اعلان مرورگر فعال شد';

  @override
  String get notificationsBrowserPushDenied =>
      'اجازهٔ اعلان در مرورگر داده نشد';

  @override
  String get notificationsBrowserPushUnavailable =>
      'اعلان مرورگر روی این سرور فعال نیست';

  @override
  String get notificationsBrowserPushFailed =>
      'فعال‌سازی اعلان مرورگر انجام نشد';

  @override
  String get eventMention => 'منشن شدن';

  @override
  String get eventAssigned => 'ارجاع کار به من';

  @override
  String get eventStatusChanged => 'تغییر وضعیت کار';

  @override
  String get eventComment => 'نظر جدید';

  @override
  String get eventBugReported => 'گزارش باگ';

  @override
  String get eventHandover => 'تحویل شیفت';

  @override
  String get eventDigest => 'خلاصهٔ دوره‌ای';

  @override
  String get eventVoiceFailed => 'خطا در تبدیل صدا';

  @override
  String get eventUnknown => 'اعلان';

  @override
  String get progressDashboardTitle => 'پیشرفت';

  @override
  String get progressKpiOpenBugs => 'باگ باز';

  @override
  String get progressKpiOpenTasks => 'تسک باز';

  @override
  String get progressKpiDoneThisWeek => 'انجام‌شده این هفته';

  @override
  String get progressKpiOverdue => 'عقب‌افتاده';

  @override
  String get progressKpiUnassigned => 'بدون مسئول';

  @override
  String get progressActiveProjects => 'پروژه‌های فعال';

  @override
  String get progressNoProjects => 'هنوز پروژه‌ای در این فضا نیست';

  @override
  String get progressCycleProgress => 'پیشرفت چرخه';

  @override
  String get progressCycle => 'چرخه';

  @override
  String get progressSyncOk => 'همگام با Plane';

  @override
  String get progressSyncLagging => 'همگام‌سازی با Plane کند است';

  @override
  String get progressSyncDown => 'ارتباط با Plane قطع است';

  @override
  String get progressLastSync => 'آخرین همگام‌سازی';

  @override
  String get progressNewFeatures => 'فیچرهای تازه تکمیل‌شده';

  @override
  String get progressFixedBugs => 'باگ‌های رفع‌شده';

  @override
  String get progressReports => 'گزارشات';

  @override
  String get progressWorkItems => 'کارها';

  @override
  String get progressNoWorkItems => 'کاری با این فیلترها پیدا نشد';

  @override
  String get progressFilterAll => 'همه';

  @override
  String get progressFilterMine => 'مال من';

  @override
  String get progressFilterAnyone => 'همه اعضا';

  @override
  String get progressFilterKindTask => 'تسک';

  @override
  String get progressFilterKindBug => 'باگ';

  @override
  String get progressFilterState => 'وضعیت';

  @override
  String get progressFilterPriority => 'اولویت';

  @override
  String get progressFilterAssignee => 'مسئول';

  @override
  String get progressLoadMore => 'بارگذاری بیشتر';

  @override
  String get progressLoadMoreFailed => 'بارگذاری ادامه ناموفق بود';

  @override
  String get progressTeamPlanning => 'برنامه‌ریزی تیمی';

  @override
  String get progressTaskTitle => 'جزئیات کار';

  @override
  String get progressEdit => 'ویرایش';

  @override
  String get progressState => 'وضعیت';

  @override
  String get progressPriority => 'اولویت';

  @override
  String get progressAssignee => 'مسئول';

  @override
  String get progressUnassigned => 'بدون مسئول';

  @override
  String get progressCycleLabel => 'چرخه';

  @override
  String get progressNoCycle => 'بدون چرخه';

  @override
  String get progressDueDate => 'موعد تحویل';

  @override
  String get progressEstimate => 'تخمین';

  @override
  String get progressLabels => 'برچسب‌ها';

  @override
  String get progressCreatedBy => 'ثبت‌کننده';

  @override
  String get progressCreatedAt => 'ثبت‌شده';

  @override
  String get progressDescription => 'توضیحات';

  @override
  String get progressReproSteps => 'مراحل بازتولید';

  @override
  String get progressChecklist => 'چک‌لیست';

  @override
  String get progressAttachments => 'پیوست‌ها';

  @override
  String get progressVoice => 'یادداشت صوتی';

  @override
  String get progressRelations => 'وابستگی‌ها';

  @override
  String get progressBlockedBy => 'پیش‌نیاز (مسدودکننده)';

  @override
  String get progressBlocks => 'مسدود می‌کند';

  @override
  String get progressNoRelations => 'وابستگی ثبت نشده است';

  @override
  String get progressAddRelation => 'افزودن وابستگی';

  @override
  String get progressRemoveRelation => 'حذف وابستگی';

  @override
  String get progressRemoveRelationConfirm => 'این وابستگی حذف شود؟';

  @override
  String get progressPickWorkItem => 'انتخاب کار';

  @override
  String get progressSearchWorkItems => 'جست‌وجو در عنوان کارها';

  @override
  String get progressNoPickable => 'کار دیگری برای انتخاب نیست';

  @override
  String get progressComments => 'گفتگو';

  @override
  String get progressNoComments => 'هنوز دیدگاهی ثبت نشده است';

  @override
  String get progressCommentHint => 'دیدگاه خود را بنویسید…';

  @override
  String get progressSend => 'ارسال';

  @override
  String get progressOneVoiceOnly =>
      'در هر دیدگاه فقط یک یادداشت صوتی ممکن است';

  @override
  String get progressEdited => 'ویرایش‌شده';

  @override
  String get progressViewerReadOnly => 'نقش شما فقط‌خواندنی است';

  @override
  String get progressCancel => 'انصراف';

  @override
  String get progressConfirm => 'تأیید';

  @override
  String get progressSave => 'ذخیره';

  @override
  String get progressEditSheetTitle => 'ویرایش و واگذاری';

  @override
  String get progressHandoverTitle => 'یادداشت واگذاری (اختیاری)';

  @override
  String get progressHandoverHint => 'توضیح بدهید چه چیزی را تحویل می‌دهید…';

  @override
  String get progressSaveFailed => 'ذخیره انجام نشد؛ تغییرات برگشت داده شد';

  @override
  String get progressCommentFailed => 'ارسال دیدگاه انجام نشد';

  @override
  String get progressRelationFailed => 'تغییر وابستگی انجام نشد';

  @override
  String get progressNoChanges => 'تغییری انجام نشده است';

  @override
  String get progressUploading => 'در حال آپلود فایل…';

  @override
  String get progressTeamTitle => 'برنامه‌ریزی تیمی';

  @override
  String get progressNoTeamData => 'کاری برای نمایش نیست';

  @override
  String progressDoneOfTotal(num count, String done, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$done از $total آیتم',
    );
    return '$_temp0';
  }

  @override
  String progressPercentComplete(String percent) {
    return '$percent تکمیل';
  }

  @override
  String progressActiveCount(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n کار فعال',
    );
    return '$_temp0';
  }

  @override
  String progressWorkloadShare(String percent) {
    return 'سهم از کارهای فعال: $percent';
  }

  @override
  String progressPointsValue(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n امتیاز',
    );
    return '$_temp0';
  }

  @override
  String get progressStateBacklog => 'بک‌لاگ';

  @override
  String get progressStateUnstarted => 'شروع‌نشده';

  @override
  String get progressStateStarted => 'در حال انجام';

  @override
  String get progressStateCompleted => 'انجام‌شده';

  @override
  String get progressStateCancelled => 'لغو شده';

  @override
  String get progressPriorityUrgent => 'فوری';

  @override
  String get progressPriorityHigh => 'بالا';

  @override
  String get progressPriorityMedium => 'متوسط';

  @override
  String get progressPriorityLow => 'پایین';

  @override
  String get progressKindTask => 'تسک';

  @override
  String get progressKindBug => 'باگ';

  @override
  String get reportsTitle => 'گزارشات';

  @override
  String get reportsSubtitle =>
      'گزارش هفتگی، پیشرفت پروژه‌ها و رویدادهای همگام‌سازی';

  @override
  String reportsWeekStarting(String date) {
    return 'هفته‌ای که از $date شروع می‌شود';
  }

  @override
  String get reportsNoSpace => 'فضای کاری انتخاب نشده است.';

  @override
  String get reportsRetry => 'تلاش دوباره';

  @override
  String get reportsSyncTitle => 'وضعیت همگام‌سازی';

  @override
  String get reportsSyncOk => 'همگام';

  @override
  String get reportsSyncLagging => 'تاخیر';

  @override
  String get reportsSyncDown => 'قطع';

  @override
  String get reportsLastWebhook => 'آخرین وب‌هوک';

  @override
  String get reportsLastReconcile => 'آخرین هم‌سنجی';

  @override
  String get reportsPendingEvents => 'رویداد در انتظار';

  @override
  String get reportsNever => 'هرگز';

  @override
  String get reportsKpiTitle => 'شاخص‌ها';

  @override
  String get reportsKpiOpenBugs => 'باگ باز';

  @override
  String get reportsKpiOpenTasks => 'تسک باز';

  @override
  String get reportsKpiDoneThisWeek => 'انجام‌شده این هفته';

  @override
  String get reportsKpiOverdue => 'عقب‌افتاده';

  @override
  String get reportsKpiUnassigned => 'بدون مسئول';

  @override
  String get reportsProgressTitle => 'پیشرفت پروژه‌ها';

  @override
  String get reportsNoProjects => 'پروژه‌ای برای نمایش نیست.';

  @override
  String reportsDoneOfTotal(String done, String total) {
    return '$done از $total';
  }

  @override
  String get reportsDigestTitle => 'گزارش هفتگی پروژه‌ها';

  @override
  String get reportsCompleted => 'تکمیل‌شده';

  @override
  String get reportsOpened => 'باز شده';

  @override
  String get reportsOverdue => 'عقب‌افتاده';

  @override
  String get reportsNothing => 'موردی نیست';

  @override
  String get reportsEventsTitle => 'رویدادهای همگام‌سازی';

  @override
  String get reportsNoEvents => 'هنوز رویدادی ثبت نشده است.';

  @override
  String get reportsLoadMore => 'نمایش بیشتر';

  @override
  String get reportsLoadMoreFailed => 'بارگذاری رویدادهای بیشتر انجام نشد';

  @override
  String get reportsSourcePlaneWebhook => 'وب‌هوک Plane';

  @override
  String get reportsSourceReconcile => 'هم‌سنجی';

  @override
  String get reportsSourceMcp => 'MCP';

  @override
  String get reportsSourceSystem => 'سیستم';

  @override
  String get reportsSourceStt => 'تبدیل گفتار';

  @override
  String get reportsStateBacklog => 'فهرست انتظار';

  @override
  String get reportsStateUnstarted => 'شروع‌نشده';

  @override
  String get reportsStateStarted => 'در حال انجام';

  @override
  String get reportsStateCompleted => 'تکمیل‌شده';

  @override
  String get reportsStateCancelled => 'لغو شده';

  @override
  String get spacesNoSpaces =>
      'هنوز عضو هیچ فضایی نیستید. از مدیر بخواهید شما را دعوت کند.';

  @override
  String get spacesLogout => 'خروج از حساب';

  @override
  String get spacesRetry => 'تلاش دوباره';

  @override
  String get spacesSwitchSpace => 'تغییر فضا';

  @override
  String get spacesSpaceSheetTitle => 'فضای کاری';

  @override
  String get spacesNotFound => 'پیدا نشد یا دسترسی ندارید';

  @override
  String get spacesForbidden => 'دسترسی لازم را ندارید';

  @override
  String get spacesNetwork => 'اتصال به اینترنت برقرار نیست';

  @override
  String get spacesGeneric => 'مشکلی پیش آمد';

  @override
  String get spacesRoleAdmin => 'مدیر';

  @override
  String get spacesRoleMember => 'عضو';

  @override
  String get spacesRoleViewer => 'مشاهده‌گر';

  @override
  String get notesTitle => 'یادداشت‌ها و کارها';

  @override
  String get notesActionTooltip => 'یادداشت‌ها و کارها';

  @override
  String get notesTodosTitle => 'کارهای روزانه من';

  @override
  String get notesNotesTitle => 'دفترچه یادداشت‌ها';

  @override
  String get notesAddTodo => 'افزودن کار';

  @override
  String get notesTodoHint => 'کار جدید…';

  @override
  String get notesNoTodos => 'برای این روز کاری ثبت نشده';

  @override
  String get notesNoNotes => 'یادداشتی ندارید';

  @override
  String get notesToday => 'امروز';

  @override
  String get notesPrevWeek => 'هفتهٔ قبل';

  @override
  String get notesNextWeek => 'هفتهٔ بعد';

  @override
  String get notesEdit => 'ویرایش';

  @override
  String get notesDelete => 'حذف';

  @override
  String get notesMoveDay => 'انتقال به روز دیگر';

  @override
  String get notesSave => 'ذخیره';

  @override
  String get notesCancel => 'انصراف';

  @override
  String get notesNewNote => 'یادداشت جدید';

  @override
  String get notesEditNote => 'ویرایش یادداشت';

  @override
  String get notesNoteTitleHint => 'عنوان (اختیاری)';

  @override
  String get notesNoteBodyHint => 'متن یادداشت…';

  @override
  String get notesToTask => 'تبدیل به تسک';

  @override
  String get notesChooseProject => 'پروژه';

  @override
  String get notesKind => 'نوع';

  @override
  String get notesKindTask => 'تسک';

  @override
  String get notesKindBug => 'باگ';

  @override
  String get notesCreate => 'ایجاد';

  @override
  String get notesCreated => 'ایجاد شد:';

  @override
  String get notesOpenWorkItem => 'مشاهده';

  @override
  String get notesNoProjects => 'پروژه‌ای برای انتخاب وجود ندارد';

  @override
  String get notesFailed => 'انجام نشد. دوباره تلاش کنید';

  @override
  String get notesLoadMore => 'نمایش بیشتر';

  @override
  String get notesConfirmDelete => 'حذف شود؟';

  @override
  String get missingApiUrl =>
      'نشانی سرور در این نسخه تنظیم نشده است. برنامه را دوباره با ‎--dart-define=TEAMHUB_API_URL=https://your-server بسازید';
}
