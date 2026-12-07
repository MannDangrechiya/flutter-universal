import 'dart:convert';

import 'package:flutter_universal_core/flutter_universal_core.dart';
import 'package:test/test.dart';

import 'package:flutter_universal/flutter_universal.dart';

const _okFacts = ProjectFacts(
  projectName: 'demo',
  isPubspecPresent: true,
  dartConstraint: '>=3.6.0 <4.0.0',
  flutterConstraint: '>=3.27.0',
  dependencies: ['provider'],
  devDependencies: ['flutter_lints'],
  platformDirs: ['android', 'ios'],
  hasAnalysisOptions: true,
  analysisIncludesFlutterLints: true,
  testFileCount: 3,
  integrationTestFileCount: 1,
  hasGithubWorkflows: true,
);

void main() {
  group('AuditEngine', () {
    test('clean project produces no findings', () {
      final findings = AuditEngine().audit(_okFacts);
      expect(findings.where((f) => f.severity != Severity.info), isEmpty);
    });

    test('missing pubspec is a blocker that stops further guessing', () {
      final findings = AuditEngine().audit(
        const ProjectFacts(
            projectName: 'x',
            isPubspecPresent: false,
            unparsedReason: 'pubspec.yaml not found'),
      );
      expect(findings, hasLength(1));
      expect(findings.single.severity, Severity.blocker);
    });

    test('no SDK constraint is a major finding', () {
      final findings = AuditEngine().audit(_okFactsFrom(dartConstraint: null));
      expect(
        findings.any(
          (f) =>
              f.title == 'No Dart SDK constraint declared' &&
              f.severity == Severity.major,
        ),
        isTrue,
      );
    });

    test('no tests is a major finding (FU-TEST-001)', () {
      final findings = AuditEngine().audit(
        _okFactsFrom(testFileCount: 0, integrationTestFileCount: 0),
      );
      expect(findings.any((f) => f.title == 'No tests found'), isTrue);
    });

    test('mixed state-management families are detected', () {
      final findings = AuditEngine()
          .audit(_okFactsFrom(dependencies: ['provider', 'flutter_riverpod']));
      expect(
        findings.any((f) => f.title.contains('Multiple state-management')),
        isTrue,
      );
    });

    test('single state family is not flagged', () {
      final findings = AuditEngine()
          .audit(_okFactsFrom(dependencies: ['flutter_riverpod', 'riverpod']));
      expect(
        findings.any((f) => f.title.contains('Multiple state-management')),
        isFalse,
      );
    });
  });

  group('report rendering', () {
    test('text report is deterministic and four-state aware', () {
      final facts = _okFactsFrom(dartConstraint: null);
      final findings = AuditEngine().audit(facts);
      final report = buildAuditReport(
        facts: facts,
        findings: findings,
        unknowns: const [
          UnknownFact(topic: 'test results', reason: 'CLI never runs suites'),
        ],
        evidence: const [
          Evidence(
            check: 'inspectProject',
            state: VerificationState.passed,
            command: 'inspect --project demo',
          ),
          Evidence(
            check: 'flutter test',
            state: VerificationState.skipped,
            detail: 'audit command never executes suites',
          ),
        ],
      );
      final textA = renderReportText(report);
      final textB = renderReportText(report);
      expect(textA, textB); // deterministic
      expect(textA, contains('skipped'));
      expect(textA, contains('No Dart SDK constraint declared'));
      expect(textA, contains('Unknowns'));
    });

    test('JSON has the required four states and blocker exit signal', () {
      final facts = _okFactsFrom(testFileCount: 0, integrationTestFileCount: 0);
      final findings = AuditEngine().audit(facts);
      final report = buildAuditReport(
        facts: facts,
        findings: findings,
        unknowns: const [],
        evidence: const [
          Evidence(
            check: 'inspectProject',
            state: VerificationState.passed,
            command: 'inspect',
          ),
        ],
      );
      final json =
          jsonDecode(jsonEncode(report.toJson())) as Map<String, dynamic>;
      expect(
        (json['findings'] as List).any(
          (f) => f['severity'] == 'major' && f['title'] == 'No tests found',
        ),
        isTrue,
      );
      expect(
        (json['evidence'] as List).any(
          (e) => (e as Map)['state'] == 'passed',
        ),
        isTrue,
      );
      expect(
        findings.any((f) => f.severity == Severity.blocker),
        isFalse,
        reason: 'demo project has no blockers, so exit code must be 0',
      );
    });
  });
}

ProjectFacts _okFactsFrom({
  String? dartConstraint,
  List<String> dependencies = const ['provider'],
  int testFileCount = 3,
  int integrationTestFileCount = 1,
  bool hasAnalysisOptions = true,
  bool analysisIncludesFlutterLints = true,
  bool hasGithubWorkflows = true,
}) =>
    ProjectFacts(
      projectName: 'demo',
      isPubspecPresent: true,
      dartConstraint: dartConstraint,
      flutterConstraint: '>=3.27.0',
      dependencies: dependencies,
      platformDirs: const ['android'],
      hasAnalysisOptions: hasAnalysisOptions,
      analysisIncludesFlutterLints: analysisIncludesFlutterLints,
      testFileCount: testFileCount,
      integrationTestFileCount: integrationTestFileCount,
      hasGithubWorkflows: hasGithubWorkflows,
    );
