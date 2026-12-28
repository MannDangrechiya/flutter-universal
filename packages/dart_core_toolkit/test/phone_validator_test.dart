import 'package:test/test.dart';

import 'package:dart_core_toolkit/dart_core_toolkit.dart';

void main() {
  group('PhoneValidator.isValid (existing behavior)', () {
    test('accepts plain valid numbers', () {
      expect(PhoneValidator.isValid('14155552671'), isTrue);
      expect(PhoneValidator.isValid('1234567'), isTrue);
    });

    test('accepts leading + and formatting characters', () {
      expect(PhoneValidator.isValid('+1 415 555 2671'), isTrue);
      expect(PhoneValidator.isValid('+1 (415) 555-2671'), isTrue);
    });

    test('rejects letters and symbols', () {
      expect(PhoneValidator.isValid('abc1234567'), isFalse);
      expect(PhoneValidator.isValid('+1-415-555-2671#9'), isFalse);
    });

    test('rejects too-short or too-long numbers', () {
      expect(PhoneValidator.isValid('123456'), isFalse);
      expect(PhoneValidator.isValid('+1 1234567890123456'), isFalse);
    });

    test('rejects empty string', () {
      expect(PhoneValidator.isValid(''), isFalse);
    });
  });

  group('PhoneValidator.normalize', () {
    test('strips spaces, dashes and parentheses', () {
      expect(PhoneValidator.normalize('+1 (415) 555-2671'), '+14155552671');
      expect(PhoneValidator.normalize('0415 555 267'), '0415555267');
    });

    test('keeps leading + but not embedded +', () {
      expect(PhoneValidator.normalize('+1-2-3'), '+123');
      expect(PhoneValidator.normalize('1+2+3'), '123');
    });

    test('removes non-digit characters', () {
      expect(PhoneValidator.normalize('abc123-456x789'), '123456789');
    });

    test('handles empty input', () {
      expect(PhoneValidator.normalize(''), '');
      expect(PhoneValidator.normalize('   '), '');
    });
  });

  group('PhoneValidator.isPossible', () {
    test('accepts 7 to 15 digits', () {
      expect(PhoneValidator.isPossible('1234567'), isTrue);
      expect(PhoneValidator.isPossible('123456789012345'), isTrue);
    });

    test('rejects fewer than 7 digits', () {
      expect(PhoneValidator.isPossible('123456'), isFalse);
    });

    test('rejects more than 15 digits', () {
      expect(PhoneValidator.isPossible('1234567890123456'), isFalse);
    });

    test('counts digits excluding leading + after normalization', () {
      expect(PhoneValidator.isPossible('+1 (415) 555-2671'), isTrue);
      expect(PhoneValidator.isPossible('+123456789012345'), isTrue);
      expect(PhoneValidator.isPossible('+123456'), isFalse);
      expect(PhoneValidator.isPossible('++1234567'), isTrue);
      expect(PhoneValidator.isPossible('   +1   '), isFalse);
      expect(PhoneValidator.isPossible('abc-123'), isFalse);
      expect(PhoneValidator.isPossible('12 34'), isFalse);
      expect(PhoneValidator.isPossible(''), isFalse);
    });
  });
}
