/// Basic international phone number validation and normalization.
abstract final class PhoneValidator {
  static final _phoneRegex = RegExp(r'^\+?[1-9]\d{6,14}$');
  static final _stripRegex = RegExp(r'[\s\-\(\)]');
  static final _plusRegex = RegExp(r'^\+');

  /// Normalizes [input] by removing spaces, dashes, and parentheses while
  /// preserving an optional leading `+`. Letters and other non-digit
  /// characters (other than the leading `+`) are removed as well.
  ///
  /// ```dart
  /// PhoneValidator.normalize('+1 (415) 555-2671'); // '+14155552671'
  /// PhoneValidator.normalize('0415 555 267'); // '0415555267'
  /// ```
  static String normalize(String input) {
    final hadPlus = _plusRegex.hasMatch(input);
    final digits = input.replaceAll(RegExp(r'\D'), '');
    return hadPlus ? '+$digits' : digits;
  }

  /// Returns `true` if the normalized [input] contains a plausible number of
  /// digits: between 7 and 15 inclusive (E.164 allows up to 15).
  static bool isPossible(String input) {
    final normalized = normalize(input);
    final digitCount =
        normalized.startsWith('+') ? normalized.length - 1 : normalized.length;
    return digitCount >= 7 && digitCount <= 15;
  }

  /// Returns `true` if [input] is a valid phone number.
  static bool isValid(String input) {
    final normalized = input.replaceAll(_stripRegex, '');
    return _phoneRegex.hasMatch(normalized);
  }
}
