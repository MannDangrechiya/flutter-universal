import 'package:dart_core_toolkit/dart_core_toolkit.dart';

void main() {
  final isValid = PhoneValidator.isValid('+14155552671');
  final normalized = PhoneValidator.normalize('+1 (415) 555-2671');
  final price = Money.parse('USD 19.99');
  final total = price + const Money(cents: 200, currency: 'USD');

  final parsedPort = Result.guard<int, FormatException>(
    () => int.parse('8080'),
    toError: (e) => e as FormatException,
  );

  AppLogger.info(
    'Valid: $isValid ($normalized), Total: ${total.formatted}, Port: ${parsedPort.unwrapOr(80)}',
  );
}
