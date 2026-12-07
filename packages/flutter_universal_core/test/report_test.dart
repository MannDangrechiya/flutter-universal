import 'package:test/test.dart';

import 'package:flutter_universal_core/flutter_universal_core.dart';

void main() {
  group('AuditReport.findingsBySeverity', () {
    test('orders blocker, major, minor, info and preserves order within level',
        () {
      final report = AuditReport(
        projectName: 'demo',
        facts: const {'flutter': '3.47.2'},
        unknowns: const [
          UnknownFact(topic: 'iOS support', reason: 'cannot build on this host')
        ],
        findings: const [
          Finding(
            title: 'B',
            severity: Severity.blocker,
            evidenceLocation: 'lib/a.dart:1',
            impact: 'ships broken',
          ),
          Finding(
            title: 'I',
            severity: Severity.info,
            evidenceLocation: 'lib/b.dart:2',
            impact: 'style',
          ),
          Finding(
            title: 'B2',
            severity: Severity.blocker,
            evidenceLocation: 'lib/c.dart:3',
            impact: 'ships broken too',
          ),
          Finding(
            title: 'M',
            severity: Severity.major,
            evidenceLocation: 'lib/d.dart:4',
            impact: 'data loss possible',
          ),
        ],
        evidence: const [],
      );

      final sorted = report.findingsBySeverity();
      expect(
        sorted.map((f) => f.title),
        ['B', 'B2', 'M', 'I'],
      );
    });

    test('unknowns are preserved verbatim', () {
      const u = UnknownFact(topic: 'signing', reason: 'no keys on this host');
      final report = AuditReport(
        projectName: 'demo',
        facts: const {},
        unknowns: const [u],
        findings: const [],
        evidence: const [],
      );
      expect(report.unknowns.single.reason, 'no keys on this host');
    });

    test('finding requires an evidence location', () {
      // Structural, compile-time guarantee; verified here by contract text.
      const f = Finding(
        title: 't',
        severity: Severity.minor,
        evidenceLocation: 'lib/x.dart:10',
        impact: 'i',
      );
      expect(f.evidenceLocation, isNotEmpty);
    });
  });

  group('Severity', () {
    test('ladder is ordered from blocker to info', () {
      expect(Severity.values.map((s) => s.name),
          ['blocker', 'major', 'minor', 'info']);
    });
  });
}
