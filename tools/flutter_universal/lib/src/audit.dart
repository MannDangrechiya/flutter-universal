import 'package:flutter_universal_core/flutter_universal_core.dart';

import 'project_facts.dart';

/// Turns [ProjectFacts] into prioritized, evidence-labeled findings.
///
/// Every rule states its evidence as a fact path (e.g. "facts.analysis"),
/// because the CLI itself never opens source files for heuristic guesses —
/// it reports what the configuration demonstrably lacks and marks what it
/// cannot see as unknown.
class AuditEngine {
  /// Produces findings for the given facts.
  List<Finding> audit(ProjectFacts facts) {
    final findings = <Finding>[];

    if (facts.unparsedReason != null || !facts.isPubspecPresent) {
      findings.add(const Finding(
        title: 'No parseable pubspec.yaml',
        severity: Severity.blocker,
        evidenceLocation: 'pubspec.yaml',
        impact: 'SDK constraints and dependencies cannot be established; every '
            'other check is unreliable for this directory.',
        recommendation:
            'Run this tool in a directory containing a Flutter/Dart package '
            '(or point --project at one).',
      ));
      return findings;
    }

    if (facts.dartConstraint == null) {
      findings.add(const Finding(
        title: 'No Dart SDK constraint declared',
        severity: Severity.major,
        evidenceLocation: 'facts.environment',
        impact: 'Dependency solving can drift across Dart versions; consumers '
            'cannot verify compatibility.',
        recommendation:
            'Declare environment.sdk (and flutter, for Flutter projects) in '
            'pubspec.yaml.',
      ));
    }

    if (!facts.hasAnalysisOptions) {
      findings.add(const Finding(
        title: 'No analysis_options.yaml',
        severity: Severity.major,
        evidenceLocation: 'facts.analysis',
        impact: 'No static-analysis gate; style and correctness lints are '
            'unconfigured.',
        recommendation: 'Add analysis_options.yaml including flutter_lints '
            'or another documented lint set.',
      ));
    } else if (!facts.analysisIncludesFlutterLints) {
      findings.add(const Finding(
        title: 'Analysis options do not include a known lint set',
        severity: Severity.minor,
        evidenceLocation: 'facts.analysis',
        impact: 'Lint coverage is hand-rolled; known weak spots may be '
            'un-enforced.',
        recommendation: 'Include flutter_lints (or document the chosen set '
            'and why).',
      ));
    }

    if (facts.testFileCount == 0 && facts.integrationTestFileCount == 0) {
      findings.add(const Finding(
        title: 'No tests found',
        severity: Severity.major,
        evidenceLocation: 'facts.tests',
        impact: 'No executable verification evidence exists (FU-TEST-001).',
        recommendation:
            'Add at least one unit/widget test; see flutter-testing-strategy '
            'skill.',
      ));
    }

    if (facts.testFileCount > 0 && facts.integrationTestFileCount == 0) {
      findings.add(const Finding(
        title: 'No integration tests',
        severity: Severity.info,
        evidenceLocation: 'facts.tests',
        impact: 'Critical user journeys are not exercised end-to-end.',
        recommendation: 'Consider integration_test for top journeys when the '
            'product demands it.',
      ));
    }

    if (!facts.hasGithubWorkflows) {
      findings.add(const Finding(
        title: 'No CI workflows found',
        severity: Severity.minor,
        evidenceLocation: 'facts.ci',
        impact: 'Verification does not run automatically on changes.',
        recommendation: 'Add the Flutter Universal CI workflow template or '
            'document the existing pipeline location.',
      ));
    }

    final stateFamilies =
        facts.dependencies.map(_stateFamily).whereType<String>().toSet();
    if (stateFamilies.length > 1) {
      findings.add(const Finding(
        title: 'Multiple state-management libraries declared',
        severity: Severity.major,
        evidenceLocation: 'facts.dependencies',
        impact: 'Mixed idioms raise review cost and state-ownership ambiguity '
            '(FU-STATE-001.1).',
        recommendation: 'Document which library is canonical or consolidate.',
      ));
    }

    if (facts.platformDirs.isEmpty) {
      findings.add(const Finding(
        title: 'No platform folders present',
        severity: Severity.info,
        evidenceLocation: 'facts.platforms',
        impact: 'The set of tested platform targets cannot be established.',
        recommendation: 'Run `flutter create .` for the intended targets or '
            'point the audit at a full project checkout.',
      ));
    }

    return findings;
  }

  /// Maps a dependency name to its state-management family, or null when
  /// the dependency is not a state-management library.
  String? _stateFamily(String dep) {
    if (const ['provider'].contains(dep)) return 'provider';
    if (dep.contains('riverpod')) return 'riverpod';
    if (const ['bloc', 'flutter_bloc'].contains(dep)) return 'bloc';
    if (const ['get', 'getx'].contains(dep)) return 'get';
    return null;
  }
}

/// Renders an [AuditReport] as deterministic text (no wall-clock differences
/// between runs unless `generatedAtEpochMs` is set).
String renderReportText(AuditReport report) {
  final buf = StringBuffer()
    ..writeln('Flutter Universal audit — ${report.projectName}')
    ..writeln()
    ..writeln('## Project facts (observed)');
  final facts = report.facts;
  for (final key in facts.keys.toList()..sort()) {
    buf.writeln('$key: ${facts[key]}');
  }
  buf.writeln();
  buf.writeln('## Unknowns');
  if (report.unknowns.isEmpty) {
    buf.writeln('(none)');
  } else {
    for (final u in report.unknowns) {
      buf.writeln('- ${u.topic}: ${u.reason}');
    }
  }
  buf.writeln();
  buf.writeln('## Findings');
  if (report.findings.isEmpty) {
    buf.writeln('(no findings)');
  } else {
    for (final f in report.findingsBySeverity()) {
      buf.writeln('- [${f.severity.name}] ${f.title} (${f.evidenceLocation})');
    }
  }
  buf.writeln();
  buf.writeln('## Checks');
  for (final e in report.evidence) {
    buf.writeln('- ${e.toString()}');
  }
  return buf.toString();
}

/// Builds an [AuditReport] from facts, findings and a self-check list.
AuditReport buildAuditReport({
  required ProjectFacts facts,
  required List<Finding> findings,
  required List<UnknownFact> unknowns,
  required List<Evidence> evidence,
}) {
  final factStrings = <String, String>{};
  facts.toJson().forEach((k, v) => factStrings[k] = v.toString());
  return AuditReport(
    projectName: facts.projectName,
    facts: factStrings,
    unknowns: unknowns,
    findings: findings,
    evidence: evidence,
  );
}
