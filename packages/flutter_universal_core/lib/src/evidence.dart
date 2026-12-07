/// Verification evidence semantics used across Flutter Universal.
///
/// Per FU-TEST-001 and docs/REGISTRY.md, every verification result is exactly
/// one of four states, and a state may only be reported with the command that
/// produced it (or an explicit reason for skip/non-applicability).
library;

/// The four verification states. A fifth state ("passed without running")
/// must never exist.
enum VerificationState {
  /// The command was executed in this environment and succeeded.
  passed,

  /// The command was executed and failed.
  failed,

  /// The command was deliberately not run; [Evidence.detail] says why.
  skipped,

  /// The check does not apply to the artifact; [Evidence.detail] says why.
  notApplicable,
}

/// One recorded verification outcome.
class Evidence {
  /// Creates an evidence record.
  const Evidence({
    required this.check,
    required this.state,
    this.command,
    this.detail,
    this.outputExcerpt,
  }) : assert(
          state == VerificationState.passed ||
              state == VerificationState.failed ||
              (state == VerificationState.skipped && detail != null) ||
              (state == VerificationState.notApplicable && detail != null),
          'skipped/notApplicable require an explanatory detail',
        );

  /// Which of the four verification states this record represents.
  final VerificationState state;

  /// Human-meaningful name of the check, e.g. `dart analyze`.
  final String check;

  /// Exact command executed, when the check ran. Null only when the check
  /// was skipped or not applicable.
  final String? command;

  /// Why the check was skipped, or why it does not apply. Required for those
  /// two states.
  final String? detail;

  /// Abbreviated runner output, e.g. `12 passing, 0 failing, 3 skipped`.
  /// Never include secrets or personal data.
  final String? outputExcerpt;

  /// Creates a [VerificationState.passed] record for an executed command.
  factory Evidence.passed({
    required String check,
    required String command,
    String? outputExcerpt,
  }) =>
      Evidence(
        check: check,
        state: VerificationState.passed,
        command: command,
        outputExcerpt: outputExcerpt,
      );

  /// Creates a [VerificationState.skipped] record with a required reason.
  factory Evidence.skipped({required String check, required String detail}) =>
      Evidence(check: check, state: VerificationState.skipped, detail: detail);

  /// Creates a [VerificationState.notApplicable] record with a required
  /// reason.
  factory Evidence.notApplicable({
    required String check,
    required String detail,
  }) =>
      Evidence(
        check: check,
        state: VerificationState.notApplicable,
        detail: detail,
      );

  @override
  String toString() {
    final buf = StringBuffer('$check: ${state.name}');
    if (command != null) buf.write(' [`$command`]');
    if (outputExcerpt != null) buf.write(' ($outputExcerpt)');
    if (state == VerificationState.skipped ||
        state == VerificationState.notApplicable) {
      buf.write(' — ${detail ?? ''}');
    }
    return buf.toString();
  }
}
