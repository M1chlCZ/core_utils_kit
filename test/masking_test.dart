import 'package:core_utils_kit/core_utils_kit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatIban', () {
    test('groups a Czech IBAN by four', () {
      expect(
        formatIban('CZ6508000000192000145399'),
        'CZ65 0800 0000 1920 0014 5399',
      );
    });

    test('keeps an already grouped IBAN unchanged', () {
      expect(
        formatIban('CZ65 0800 0000 1920 0014 5399'),
        'CZ65 0800 0000 1920 0014 5399',
      );
    });

    test('uppercases and removes every kind of whitespace', () {
      expect(
        formatIban('cz65\t0800\n0000 1920\u00A00014 5399'),
        'CZ65 0800 0000 1920 0014 5399',
      );
    });

    test('leaves a shorter last group', () {
      expect(
        formatIban('FR7630001007941234567890185'),
        'FR76 3000 1007 9412 3456 7890 185',
      );
    });

    test('returns an empty string for empty text', () {
      expect(formatIban(''), '');
      expect(formatIban('   '), '');
    });

    test('groups whole characters', () {
      expect(
        formatIban('😀Z6508000000192000145399'),
        '😀Z65 0800 0000 1920 0014 5399',
      );
    });
  });

  group('maskEmail', () {
    test('keeps the first character and the domain', () {
      expect(maskEmail('ada@example.com'), 'a***@example.com');
      expect(maskEmail('  ada@example.com  '), 'a***@example.com');
    });

    test('masks a short local part completely', () {
      expect(maskEmail('a@example.com'), '***@example.com');
      expect(maskEmail('ab@example.com'), 'a***@example.com');
    });

    test('keeps a whole first character', () {
      expect(maskEmail('žluťoučký@example.cz'), 'ž***@example.cz');
      expect(maskEmail('e\u0301mil@example.com'), 'e\u0301***@example.com');
      expect(maskEmail('𠮷田@example.com'), '𠮷***@example.com');
    });

    test('masks text that is not an address', () {
      expect(maskEmail(''), '');
      expect(maskEmail('   '), '');
      expect(maskEmail('ada'), '***');
      expect(maskEmail('ada@'), '***');
      expect(maskEmail('@example.com'), '***');
    });

    test('reveals nothing but the domain', () {
      final String masked = maskEmail('ada.lovelace@example.com');
      expect(masked, 'a***@example.com');
      expect(masked, isNot(contains('da')));
      expect(masked, isNot(contains('lovelace')));
    });
  });

  group('maskPhone', () {
    test('keeps the last four digits of an international number', () {
      expect(maskPhone('+420601123456'), '*********3456');
    });

    test('masks separators as well', () {
      expect(maskPhone('+1 (234) 567-8901'), '*************8901');
      expect(maskPhone('+420 601 123 456'), '***********3*456');
    });

    test('masks a number with four or fewer digits', () {
      expect(maskPhone('1234'), '****');
      expect(maskPhone('123'), '***');
      expect(maskPhone(''), '');
    });

    test('masks text without digits', () {
      expect(maskPhone('abc'), '***');
      expect(maskPhone('+'), '*');
    });

    test('masks non-ASCII digits and whole characters', () {
      expect(maskPhone('٣٤٥٦'), '****');
      expect(maskPhone('𠮷601123456'), '******3456');
    });

    test('reveals nothing but the last four digits', () {
      final String masked = maskPhone('+420601123456');
      expect(masked, isNot(contains('420')));
      expect(masked, isNot(contains('601')));
      expect(masked, endsWith('3456'));
    });
  });
}
