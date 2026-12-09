import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/features/notes/data/week_utils.dart';
import 'package:teamhub_app/ui/format.dart';
import 'package:teamhub_app/ui/l10n.dart';

void main() {
  group('toPersianDigits', () {
    test('converts ASCII digits', () {
      expect(toPersianDigits('0123456789'), '۰۱۲۳۴۵۶۷۸۹');
    });
    test('converts Arabic-Indic digits and keeps other text', () {
      expect(toPersianDigits('٣ items, 12:30'), '۳ items, ۱۲:۳۰');
    });
    test('accepts non-strings', () {
      expect(toPersianDigits(1405), '۱۴۰۵');
    });
  });

  group('formatDate in Persian (Jalali)', () {
    test('2026-11-17 is 26 Aban 1405', () {
      expect(formatDate(DateTime(2026, 11, 17)), '۲۶ آبان ۱۴۰۵');
    });
    test('Nowruz 1405 (2026-03-21) is 1 Farvardin', () {
      expect(formatDate(DateTime(2026, 3, 21)), '۱ فروردین ۱۴۰۵');
    });
    test('last day of Esfand 1403 (2025-03-20)', () {
      expect(formatDate(DateTime(2025, 3, 20)), '۳۰ اسفند ۱۴۰۳');
    });
  });

  group('formatDateTime in Persian', () {
    test('pads minutes and uses Persian digits', () {
      expect(
        formatDateTime(DateTime(2026, 11, 17, 14, 5)),
        '۲۶ آبان ۱۴۰۵، ۱۴:۰۵',
      );
    });
    test('midnight', () {
      expect(
        formatDateTime(DateTime(2026, 11, 17, 0, 0)),
        '۲۶ آبان ۱۴۰۵، ۰۰:۰۰',
      );
    });
  });

  group('English formatting', () {
    setUp(() => useLocale(englishLocale));
    final date = DateTime(2026, 11, 17, 14, 5);

    test('Gregorian date and time with Latin digits', () {
      expect(formatDate(date), '17 Nov 2026');
      expect(formatDateTime(date), '17 Nov 2026, 14:05');
      expect(localizeDigits(1405), '1405');
      expect(formatPercent(42), '42%');
    });

    test('relative time uses singular and plural', () {
      String ago(Duration d) => formatRelativeTime(date.subtract(d), now: date);
      expect(ago(const Duration(seconds: 5)), 'Just now');
      expect(ago(const Duration(minutes: 1)), '1 minute ago');
      expect(ago(const Duration(minutes: 5)), '5 minutes ago');
      expect(ago(const Duration(hours: 2)), '2 hours ago');
      expect(ago(const Duration(days: 1)), 'Yesterday');
      expect(ago(const Duration(days: 3)), '3 days ago');
      expect(ago(const Duration(days: 30)), '18 Oct 2026');
    });

    test('file size', () {
      expect(formatFileSize(842), '842 B');
      expect(formatFileSize(1258291), '1.2 MB');
    });

    test('week planner header and day numbers are Gregorian', () {
      final start = DateTime(2026, 11, 14);
      expect(
        weekRangeLabel(start, DateTime(2026, 11, 20)),
        '14 Nov – 20 Nov 2026',
      );
      expect(dayOfMonthLabel(start), '14');
    });
  });

  group('formatRelativeTime', () {
    final now = DateTime(2026, 11, 17, 12, 0, 0);

    test('under a minute -> همین الان', () {
      expect(
        formatRelativeTime(now.subtract(const Duration(seconds: 20)), now: now),
        'همین الان',
      );
    });
    test('future -> همین الان', () {
      expect(
        formatRelativeTime(now.add(const Duration(minutes: 3)), now: now),
        'همین الان',
      );
    });
    test('minutes', () {
      expect(
        formatRelativeTime(now.subtract(const Duration(minutes: 5)), now: now),
        '۵ دقیقه پیش',
      );
    });
    test('hours', () {
      expect(
        formatRelativeTime(now.subtract(const Duration(hours: 3)), now: now),
        '۳ ساعت پیش',
      );
    });
    test('yesterday', () {
      expect(
        formatRelativeTime(DateTime(2026, 11, 16, 8, 0), now: now),
        'دیروز',
      );
    });
    test('days', () {
      expect(
        formatRelativeTime(DateTime(2026, 11, 14, 8, 0), now: now),
        '۳ روز پیش',
      );
    });
    test('older than a week -> Jalali date', () {
      expect(
        formatRelativeTime(DateTime(2026, 11, 1, 8, 0), now: now),
        '۱۰ آبان ۱۴۰۵',
      );
    });
  });

  group('formatFileSize', () {
    test('bytes', () => expect(formatFileSize(842), '۸۴۲ بایت'));
    test('zero', () => expect(formatFileSize(0), '۰ بایت'));
    test('kilobytes', () => expect(formatFileSize(340 * 1024), '۳۴۰ کیلوبایت'));
    test('megabytes with decimal', () {
      expect(formatFileSize((1.2 * 1024 * 1024).round()), '۱٫۲ مگابایت');
    });
    test(
      'whole megabytes',
      () => expect(formatFileSize(2 * 1024 * 1024), '۲ مگابایت'),
    );
    test('gigabytes', () {
      expect(formatFileSize(3 * 1024 * 1024 * 1024), '۳ گیگابایت');
    });
    test('negative clamps to zero', () => expect(formatFileSize(-5), '۰ بایت'));
  });
}
