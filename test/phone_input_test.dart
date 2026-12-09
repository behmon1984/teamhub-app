import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/features/auth/data/phone_input.dart';

void main() {
  group('normalizePhone', () {
    test('accepts the common forms', () {
      for (final input in [
        '09121234567',
        '9121234567',
        '+989121234567',
        '989121234567',
        '00989121234567',
        '0912 123 4567',
        '0912-123-4567',
        '۰۹۱۲۱۲۳۴۵۶۷',
        '٠٩١٢١٢٣٤٥٦٧',
        '+۹۸۹۱۲۱۲۳۴۵۶۷',
      ]) {
        expect(normalizePhone(input), '09121234567', reason: input);
      }
    });

    test('rejects invalid numbers', () {
      for (final input in [
        '',
        '0912123456',
        '091212345678',
        '08121234567',
        '+449121234567',
        'abc',
      ]) {
        expect(normalizePhone(input), isNull, reason: input);
      }
    });
  });

  group('normalizeCode', () {
    test('4-8 digits, Persian digits accepted', () {
      expect(normalizeCode('1234'), '1234');
      expect(normalizeCode('۱۲۳۴۵۶'), '123456');
      expect(normalizeCode('12345678'), '12345678');
    });

    test('rejects out-of-range or non-digits', () {
      expect(normalizeCode('123'), isNull);
      expect(normalizeCode('123456789'), isNull);
      expect(normalizeCode('12a456'), isNull);
    });
  });
}
