import 'package:dart_core_toolkit/dart_core_toolkit.dart';

void main() {
  final isValid = PhoneValidator.isValid('+14155552671');
  final price = Money(cents: 1999, currency: 'USD');

  AppLogger.info('Valid: $isValid, Price: ${price.formatted}');
}
