import 'package:test/test.dart';

import 'package:dart_core_toolkit/dart_core_toolkit.dart';

void main() {
  group('Money basics', () {
    test('formatted keeps existing output', () {
      expect(const Money(cents: 1999).formatted, 'USD 19.99');
      expect(const Money(cents: 0).formatted, 'USD 0.00');
    });

    test('formatted handles negative values', () {
      expect(const Money(cents: -250).formatted, 'USD -2.50');
    });

    test('majorUnits converts minor to major', () {
      expect(const Money(cents: 1234).majorUnits, 12.34);
      expect(const Money(cents: -5).majorUnits, -0.05);
      expect(const Money(cents: 0).majorUnits, 0.0);
    });

    test('zero constructor produces 0 cents', () {
      expect(const Money.zero(), const Money(cents: 0, currency: 'USD'));
      expect(const Money.zero(currency: 'EUR'),
          const Money(cents: 0, currency: 'EUR'));
    });

    test('fromMajor truncates beyond two decimals', () {
      expect(Money.fromMajor(12.34), const Money(cents: 1234));
      expect(Money.fromMajor(19.99), const Money(cents: 1999));
      expect(Money.fromMajor(1.13), const Money(cents: 113));
      expect(Money.fromMajor(1.999), const Money(cents: 199));
      expect(Money.fromMajor(0.05, currency: 'GBP'),
          const Money(cents: 5, currency: 'GBP'));
    });

    test('fromMajor handles negatives, zero, and boundary fractions', () {
      expect(Money.fromMajor(-3.2), const Money(cents: -320));
      expect(Money.fromMajor(-19.99), const Money(cents: -1999));
      expect(Money.fromMajor(-1.999), const Money(cents: -199));
      expect(Money.fromMajor(0), const Money(cents: 0));
      expect(Money.fromMajor(0.001), const Money(cents: 0));
      expect(Money.fromMajor(0.009), const Money(cents: 0));
      expect(Money.fromMajor(999999.99), const Money(cents: 99999999));
    });

    test('parse handles decimal strings, currency prefixes, and errors', () {
      expect(Money.parse('19.99'), const Money(cents: 1999));
      expect(Money.parse('-4.50'), const Money(cents: -450));
      expect(Money.parse('EUR 1,234.56'),
          const Money(cents: 123456, currency: 'EUR'));
      expect(Money.parse('42'), const Money(cents: 4200));
      expect(Money.parse('1.999'), const Money(cents: 199));
      expect(() => Money.parse(''), throwsFormatException);
      expect(() => Money.parse('abc'), throwsFormatException);
      expect(() => Money.parse('12.34.56'), throwsFormatException);
    });
  });

  group('Money arithmetic', () {
    test('operator + adds cents within same currency', () {
      final sum = const Money(cents: 100) + const Money(cents: 250);
      expect(sum, const Money(cents: 350));
      expect(sum.currency, 'USD');
    });

    test('operator - subtracts cents within same currency', () {
      final diff = const Money(cents: 100) - const Money(cents: 400);
      expect(diff, const Money(cents: -300));
    });

    test('unary - negates the amount', () {
      expect(-const Money(cents: 500), const Money(cents: -500));
      expect(-const Money(cents: -5), const Money(cents: 5));
      expect((-const Money(cents: 1)).currency, 'USD');
    });

    test('operator * scales by an integer factor', () {
      expect(const Money(cents: 333) * 3, const Money(cents: 999));
      expect(const Money(cents: 100) * 0, const Money(cents: 0));
      expect(const Money(cents: 100) * -2, const Money(cents: -200));
    });

    test('cross-currency addition throws ArgumentError', () {
      expect(
        () => const Money(cents: 1) + const Money(cents: 1, currency: 'EUR'),
        throwsArgumentError,
      );
    });

    test('cross-currency subtraction throws ArgumentError', () {
      expect(
        () => const Money(cents: 1) - const Money(cents: 1, currency: 'EUR'),
        throwsArgumentError,
      );
    });
  });

  group('Money comparison and equality', () {
    test('compareTo orders within same currency', () {
      final a = const Money(cents: 100);
      final b = const Money(cents: 200);
      expect(a.compareTo(b), isNegative);
      expect(b.compareTo(a), isPositive);
      expect(a.compareTo(const Money(cents: 100)), 0);
    });

    test('compareTo throws on currency mismatch', () {
      expect(
        () => const Money(cents: 1)
            .compareTo(const Money(cents: 1, currency: 'JPY')),
        throwsArgumentError,
      );
    });

    test('== and hashCode consider cents and currency', () {
      expect(const Money(cents: 100), const Money(cents: 100));
      expect(const Money(cents: 100),
          isNot(const Money(cents: 100, currency: 'EUR')));
      expect(
          const Money(cents: 100).hashCode, const Money(cents: 100).hashCode);
      expect(const Money(cents: 100), isNot('USD 1.00'));
      expect(const Money(cents: 100), isNot(const Money(cents: 101)));
    });

    test('isSameCurrencyAs reports currency match', () {
      expect(
        const Money(cents: 1).isSameCurrencyAs(const Money(cents: 2)),
        isTrue,
      );
      expect(
        const Money(cents: 1)
            .isSameCurrencyAs(const Money(cents: 2, currency: 'EUR')),
        isFalse,
      );
    });

    test('toString equals formatted', () {
      expect(const Money(cents: 1999).toString(), 'USD 19.99');
    });
  });
}
