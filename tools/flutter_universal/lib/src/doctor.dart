import 'dart:io';

import 'package:flutter_universal_core/flutter_universal_core.dart';

import 'project_facts.dart';
import 'rules/doctor_rules.dart';
import 'source_scanner.dart';

/// Read-only SDK probe summary for `flutter_universal doctor`.
class DoctorEnvironment {
  /// Creates an environment summary.
  const DoctorEnvironment({
    this.flutterSummary,
    this.dartSummary,
    this.skipped = false,
  });

  /// Formatted Flutter SDK line, or null if not found/unavailable.
  final String? flutterSummary;

  /// Formatted Dart SDK line, or null if not found/unavailable.
  final String? dartSummary;

  /// True when `--no-env` was passed.
  final bool skipped;
}

/// Orchestrates the read-only `flutter_universal doctor` project audit.
class DoctorRunner {
  /// Runs project discovery, bounded Dart source scanning, and rule evaluation.
  static AuditReport run(
    Directory projectDir, {
    DoctorCategory category = DoctorCategory.all,
    DoctorEnvironment? env,
  }) {
    final facts = inspectProject(projectDir);
    final scan = facts.isPubspecPresent && facts.unparsedReason == null
        ? SourceScanner.scan(projectDir)
        : const SourceScanResult(libFiles: [], testFiles: [], unknowns: []);

    final unknowns = <UnknownFact>[
      if (facts.unparsedReason != null)
        UnknownFact(topic: 'pubspec', reason: facts.unparsedReason!),
      if (facts.dartConstraint == null)
        const UnknownFact(
          topic: 'Dart SDK constraint',
          reason: 'not declared in pubspec',
        ),
      const UnknownFact(
        topic: 'runtime layout & test pass/fail',
        reason: 'doctor is strictly read-only and never executes project code',
      ),
      ...scan.unknowns,
    ];

    final findings = DoctorRuleEngine().evaluate(
      facts: facts,
      scan: scan,
      category: category,
    );

    final factStrings = <String, String>{};
    facts.toJson().forEach((k, v) => factStrings[k] = v.toString());
    factStrings['scannedLibFiles'] = scan.libFiles.length.toString();
    factStrings['scannedTestFiles'] = scan.testFiles.length.toString();
    if (env != null && !env.skipped) {
      if (env.flutterSummary != null) {
        factStrings['flutterEnvironment'] = env.flutterSummary!;
      }
      if (env.dartSummary != null) {
        factStrings['dartEnvironment'] = env.dartSummary!;
      }
    }

    return AuditReport(
      schemaVersion: '1.1.0',
      projectName: facts.projectName,
      facts: factStrings,
      unknowns: unknowns,
      findings: findings,
      evidence: [
        Evidence.passed(
          check: 'inspectProject',
          command: 'flutter-universal doctor --project ${projectDir.path}',
          outputExcerpt:
              '${facts.dependencies.length} dependencies, ${scan.libFiles.length} lib files, ${scan.testFiles.length} test files scanned',
        ),
      ],
    );
  }
}

/// Renders a doctor [AuditReport] as deterministic, human-readable text.
String renderDoctorText(AuditReport report, {DoctorEnvironment? env}) {
  final buf = StringBuffer()
    ..writeln('Flutter Universal doctor — ${report.projectName}')
    ..writeln('=========================================');

  if (env != null) {
    if (env.skipped) {
      buf.writeln('Environment: skipped (--no-env)');
    } else {
      buf
        ..writeln(
          'Flutter:     ${env.flutterSummary ?? 'not found (or --version failed)'}',
        )
        ..writeln('Dart:        ${env.dartSummary ?? 'not found'}');
    }
  }

  final dartSdk = report.facts['dartConstraint'] ?? 'unknown';
  final platforms = report.facts['platformDirs'] ?? '[]';
  final libCount = report.facts['scannedLibFiles'] ?? '0';
  final testCount = report.facts['scannedTestFiles'] ?? '0';
  buf
    ..writeln(
      'Project:     ${report.projectName} (dart: $dartSdk, platforms: $platforms, lib: $libCount, tests: $testCount)',
    )
    ..writeln();

  const categoryOrder = [
    ('env', 'ENVIRONMENT'),
    ('responsive', 'RESPONSIVE UI'),
    ('a11y', 'ACCESSIBILITY'),
    ('forms', 'FORMS & KEYBOARD'),
    ('testing', 'TESTING'),
  ];

  final sorted = report.findingsBySeverity();
  for (final (catKey, catLabel) in categoryOrder) {
    final items = sorted.where((f) => (f.category ?? 'env') == catKey).toList();
    if (items.isEmpty) continue;
    final confirmedCount =
        items.where((f) => f.confidence == FindingConfidence.confirmed).length;
    final riskCount = items.length - confirmedCount;
    buf.writeln(
      '[$catLabel] ($confirmedCount confirmed, $riskCount potential risk${riskCount == 1 ? '' : 's'})',
    );
    for (final f in items) {
      final icon = f.confidence == FindingConfidence.confirmed ? 'x' : '!';
      final ruleTag = f.ruleId == null ? '' : '${f.ruleId} ';
      buf
        ..writeln(
          '  $icon [${f.severity.name}][${f.confidence.wireName}] $ruleTag${f.title}',
        )
        ..writeln('    Location: ${f.evidenceLocation}');
      if (f.evidenceSnippet != null && f.evidenceSnippet!.isNotEmpty) {
        buf.writeln('    Evidence: ${f.evidenceSnippet}');
      }
      if (f.recommendation != null) {
        buf.writeln('    Fix:      ${f.recommendation}');
      }
      if (f.skill != null) {
        buf.writeln('    Skill:    ${f.skill}');
      }
    }
    buf.writeln();
  }

  if (sorted.isEmpty) {
    buf
      ..writeln('No issues found by static doctor rules.')
      ..writeln();
  }

  final totalConfirmed =
      sorted.where((f) => f.confidence == FindingConfidence.confirmed).length;
  final totalRisks = sorted.length - totalConfirmed;
  buf
    ..writeln(
      'Summary: $totalConfirmed confirmed, $totalRisks potential risk${totalRisks == 1 ? '' : 's'}, ${report.unknowns.length} unknown${report.unknowns.length == 1 ? '' : 's'}',
    )
    ..writeln('All doctor checks are strictly read-only.');

  return buf.toString();
}
