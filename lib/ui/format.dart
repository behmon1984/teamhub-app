import 'package:intl/intl.dart';
import 'package:shamsi_date/shamsi_date.dart';

import 'l10n.dart';

/// Formatting helpers. They follow the selected language: Persian digits and
/// Jalali dates in Persian, Latin digits and Gregorian dates in English.

const _persianDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];

/// Replaces ASCII digits (and Arabic-Indic digits) in [input] with Persian
/// digits. Other characters are left untouched.
String toPersianDigits(Object input) {
  final buffer = StringBuffer();
  for (final unit in input.toString().runes) {
    if (unit >= 0x30 && unit <= 0x39) {
      buffer.write(_persianDigits[unit - 0x30]);
    } else if (unit >= 0x0660 && unit <= 0x0669) {
      buffer.write(_persianDigits[unit - 0x0660]);
    } else {
      buffer.writeCharCode(unit);
    }
  }
  return buffer.toString();
}

/// [input] with the digits of the selected language.
String localizeDigits(Object input) =>
    isPersian ? toPersianDigits(input) : input.toString();

/// A percentage with the digits and sign of the selected language.
String formatPercent(num value) => l10n.percentValue(localizeDigits(value));

/// Name of Jalali month [month] (1..12).
String jalaliMonthLabel(int month) => l10n.jalaliMonth('m$month');

/// Date: Jalali in Persian, else e.g. "17 Nov 2026". [date] is converted to
/// the device's local time first.
String formatDate(DateTime date) {
  final local = date.toLocal();
  if (!isPersian) return DateFormat('d MMM y', 'en_US').format(local);
  final j = Jalali.fromDateTime(local);
  return toPersianDigits('${j.day} ${jalaliMonthLabel(j.month)} ${j.year}');
}

/// Date and 24-hour time, e.g. "17 Nov 2026, 14:05".
String formatDateTime(DateTime date) {
  final local = date.toLocal();
  final hh = local.hour.toString().padLeft(2, '0');
  final mm = local.minute.toString().padLeft(2, '0');
  return l10n.dateTimeJoined(formatDate(local), localizeDigits('$hh:$mm'));
}

/// Relative time: just now, minutes, hours, yesterday, days. Older than a week
/// falls back to the date. Times in the future are treated as just now.
String formatRelativeTime(DateTime date, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final diff = reference.difference(date);
  if (diff.inSeconds < 60) return l10n.timeJustNow;
  if (diff.inMinutes < 60) {
    return l10n.timeMinutesAgo(diff.inMinutes, localizeDigits(diff.inMinutes));
  }
  if (diff.inHours < 24) {
    return l10n.timeHoursAgo(diff.inHours, localizeDigits(diff.inHours));
  }
  final today = DateTime(reference.year, reference.month, reference.day);
  final that = date.toLocal();
  final thatDay = DateTime(that.year, that.month, that.day);
  final days = today.difference(thatDay).inDays;
  if (days <= 1) return l10n.timeYesterday;
  if (days < 7) return l10n.timeDaysAgo(days, localizeDigits(days));
  return formatDate(date);
}

/// File size, 1024-based, e.g. "340 KB". One decimal place is kept only when
/// the value is below 10 and not whole.
String formatFileSize(int bytes) {
  if (bytes < 0) bytes = 0;
  final units = [
    l10n.sizeBytes,
    l10n.sizeKilobytes,
    l10n.sizeMegabytes,
    l10n.sizeGigabytes,
  ];
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  String number;
  if (unit == 0 || value >= 10) {
    number = localizeDigits(value.round());
  } else {
    final rounded = (value * 10).round() / 10;
    number = rounded == rounded.roundToDouble()
        ? localizeDigits(rounded.round())
        : localizeDigits(
            rounded.toStringAsFixed(1),
          ).replaceAll('.', l10n.decimalSeparator);
  }
  return units[unit](number);
}
