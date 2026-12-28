/// An immutable monetary value stored in minor units (cents).
///
/// Arithmetic operations enforce currency consistency: combining two [Money]
/// values with different currencies throws [ArgumentError].
///
/// ```dart
/// final price = Money(cents: 1999);
/// final total = price + price;
/// print(total.formatted); // USD 39.98
/// ```
class Money implements Comparable<Money> {
  /// Creates a [Money] instance.
  const Money({required this.cents, this.currency = 'USD'});

  /// Returns a zero-valued [Money] in [currency].
  const Money.zero({this.currency = 'USD'}) : cents = 0;

  /// Creates a [Money] value from a major-unit amount such as `12.34`.
  ///
  /// Policy: fractional values beyond two decimal places are **truncated**
  /// toward zero (not rounded), so `Money.fromMajor(1.999)` stores `199`
  /// cents and `Money.fromMajor(-1.999)` stores `-199` cents. A tiny
  /// `1e-9` compensation is applied before truncation to prevent IEEE-754
  /// binary float drift (e.g. `19.99 * 100 = 1998.9999999999998`).
  factory Money.fromMajor(num major, {String currency = 'USD'}) {
    final scaled = major * 100;
    final adjusted = scaled >= 0 ? scaled + 1e-9 : scaled - 1e-9;
    return Money(cents: adjusted.truncate(), currency: currency);
  }

  /// Amount in minor units (e.g., cents). May be negative.
  final int cents;

  /// ISO 4217 currency code.
  final String currency;

  /// Returns the amount formatted as a decimal string with currency.
  String get formatted {
    final major = (cents / 100).toStringAsFixed(2);
    return '$currency $major';
  }

  /// The amount in major units (e.g., dollars) as a [double].
  double get majorUnits => cents / 100;

  /// Returns `true` if [other] uses the same [currency].
  bool isSameCurrencyAs(Money other) => currency == other.currency;

  void _assertSameCurrency(Money other) {
    if (!isSameCurrencyAs(other)) {
      throw ArgumentError(
        'Currency mismatch: $currency vs ${other.currency}',
        'other',
      );
    }
  }

  /// Adds [other]. Both operands must share the same currency.
  Money operator +(Money other) {
    _assertSameCurrency(other);
    return Money(cents: cents + other.cents, currency: currency);
  }

  /// Subtracts [other]. Both operands must share the same currency.
  Money operator -(Money other) {
    _assertSameCurrency(other);
    return Money(cents: cents - other.cents, currency: currency);
  }

  /// Negates this amount, keeping the currency.
  Money operator -() => Money(cents: -cents, currency: currency);

  /// Multiplies the amount by an integer [factor].
  Money operator *(int factor) =>
      Money(cents: cents * factor, currency: currency);

  @override
  int compareTo(Money other) {
    _assertSameCurrency(other);
    return cents.compareTo(other.cents);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Money && other.cents == cents && other.currency == currency;

  @override
  int get hashCode => Object.hash(cents, currency);

  @override
  String toString() => formatted;
}
