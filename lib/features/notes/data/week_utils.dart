import 'package:intl/intl.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../../../ui/format.dart';
import '../../../ui/l10n.dart';

/// Gregorian `yyyy-MM-dd` (the API's date format) of [d].
String apiDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// Parses `yyyy-MM-dd` as a local calendar day (no time zone shifts).
DateTime parseApiDate(String s) {
  final p = s.split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

/// Local calendar day of [d] (time stripped).
DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// Saturday of the week containing [d] (weeks run Saturday–Friday).
DateTime weekStart(DateTime d) {
  final day = dayOf(d);
  return DateTime(day.year, day.month, day.day - weekdayIndex(day));
}

/// The 7 days of the week starting at [start] (a Saturday).
List<DateTime> weekDays(DateTime start) => [
  for (var i = 0; i < 7; i++) DateTime(start.year, start.month, start.day + i),
];

/// Index 0..6 of [d] in a Saturday-first week (Dart: Mon=1 … Sat=6, Sun=7).
int weekdayIndex(DateTime d) => (d.weekday - DateTime.saturday) % 7;

/// Short weekday names of the selected language, Saturday first.
List<String> get weekdayLetters => [
  for (var i = 0; i < 7; i++) l10n.weekdayLetter('d$i'),
];

/// Weekday names of the selected language, Saturday first.
List<String> get weekdayNames => [
  for (var i = 0; i < 7; i++) l10n.weekdayName('d$i'),
];

/// Jalali month name of [d].
String jalaliMonthName(DateTime d) =>
    jalaliMonthLabel(Jalali.fromDateTime(d).month);

/// Jalali year of [d].
int jalaliYear(DateTime d) => Jalali.fromDateTime(d).year;

/// Jalali day of month of [d].
int jalaliDay(DateTime d) => Jalali.fromDateTime(d).day;

/// Day of month of [d] as shown: Jalali in Persian, Gregorian otherwise.
String dayOfMonthLabel(DateTime d) =>
    localizeDigits(isPersian ? jalaliDay(d) : d.day);

/// Header of the week from [start] to [end].
String weekRangeLabel(DateTime start, DateTime end) {
  if (!isPersian) {
    return '${DateFormat('d MMM', 'en_US').format(start)} – '
        '${formatDate(end)}';
  }
  return toPersianDigits(
    '${jalaliDay(start)} ${jalaliMonthName(start)} – '
    '${jalaliDay(end)} ${jalaliMonthName(end)} ${jalaliYear(end)}',
  );
}
