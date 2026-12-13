/// Audit-report models shared by skills and the `flutter-universal` CLI.
///
/// The model enforces FU-CORE-001's rules structurally:
/// every [Finding] must carry evidence, unknowns are first-class, and a
/// report explicitly records the checks that produced its facts.
library;

import 'evidence.dart';

/// Severity ladder for audit findings.
enum Severity { blocker, major, minor, info }

/// Confidence classification for static audit findings.
///
/// Static inspection cannot prove every runtime UI issue; this enum
/// distinguishes deterministic findings from heuristic risks.
enum FindingConfidence {
  /// Deterministically established from configuration or AST structure.
  confirmed,

  /// Heuristic risk that depends on runtime constraints or data length.
  potentialRisk;

  /// Stable wire-format identifier used in JSON reports.
  String get wireName =>
      this == FindingConfidence.confirmed ? 'confirmed' : 'potential_risk';
}

/// Capability status vocabulary (mirrors registry/capabilities.yaml).
enum CapabilityStatus { planned, experimental, beta, stable, deprecated }

/// A single audit finding with traceable evidence.
class Finding {
  /// Creates a finding.
  const Finding({
    required this.title,
    required this.severity,
    required this.evidenceLocation,
    required this.impact,
    this.recommendation,
    this.ruleId,
    this.category,
    this.confidence = FindingConfidence.confirmed,
    this.skill,
    this.evidenceSnippet,
  });

  /// One-line title, stable enough to cite.
  final String title;

  /// Severity relative to the audited project, not to the auditor's taste.
  final Severity severity;

  /// File path with optional line, e.g. `lib/main.dart:42`. Every finding
  /// must point at real evidence — this field is mandatory by design.
  final String evidenceLocation;

  /// Why this matters for THIS project.
  final String impact;

  /// Suggested fix, phrased as a recommendation. The CLI never applies it.
  final String? recommendation;

  /// Optional stable rule identifier (e.g. `FU-RESP-001`).
  final String? ruleId;

  /// Optional finding category (e.g. `responsive`, `a11y`, `forms`, `testing`).
  final String? category;

  /// Whether this finding is deterministically confirmed or a potential risk.
  final FindingConfidence confidence;

  /// Optional canonical skill name for remediation guidance.
  final String? skill;

  /// Optional short single-line code or config excerpt.
  final String? evidenceSnippet;

  @override
  String toString() => '[$severity] $title ($evidenceLocation): $impact';
}

/// A fact about the host project that could not be established. Unknowns are
/// mandatory members of every report (FU-CORE-001.2).
class UnknownFact {
  /// Creates an unknown-fact record.
  const UnknownFact({required this.topic, required this.reason});

  /// What is unknown, e.g. `iOS build support`.
  final String topic;

  /// Why it could not be established, e.g. `no ios/ directory`.
  final String reason;
}

/// A completed audit report.
class AuditReport {
  /// Creates a report. [facts], [unknowns], [findings], and [evidence] may
  /// be empty but never null; an empty facts list is itself a finding the
  /// report consumer should treat with suspicion.
  const AuditReport({
    required this.projectName,
    required this.facts,
    required this.unknowns,
    required this.findings,
    required this.evidence,
    this.generatedAtEpochMs,
    this.schemaVersion,
  });

  /// Name as observed from pubspec (or the directory when unparseable).
  final String projectName;

  /// Observed project facts (key → value). Values are strings; the CLI is
  /// the one that formats them.
  final Map<String, String> facts;

  /// Facts that could not be established.
  final List<UnknownFact> unknowns;

  /// Findings, in no particular order (consumers sort by severity).
  final List<Finding> findings;

  /// Verification records backing this report.
  final List<Evidence> evidence;

  /// Wall-clock generation time in epoch milliseconds, when the generator
  /// chooses to include it (tests may omit it for determinism).
  final int? generatedAtEpochMs;

  /// Optional schema version tag (e.g. `1.1.0` for doctor reports).
  final String? schemaVersion;

  /// Findings sorted blocker-first.
  List<Finding> findingsBySeverity() => [...findings]..sort(
      (a, b) => a.severity.index.compareTo(b.severity.index),
    );

  /// JSON representation for the CLI's `--format json` output.
  Map<String, Object?> toJson() => {
        if (schemaVersion != null) 'schemaVersion': schemaVersion,
        'projectName': projectName,
        'facts': facts,
        'generatedAtEpochMs': generatedAtEpochMs,
        'unknowns': [
          for (final u in unknowns) {'topic': u.topic, 'reason': u.reason},
        ],
        'findings': [for (final f in findings) f.toJson()],
        'evidence': [for (final e in evidence) e.toJson()],
      };
}

/// JSON encoding for [Finding].
extension FindingJson on Finding {
  /// JSON representation.
  Map<String, Object?> toJson() => {
        'title': title,
        'severity': severity.name,
        'confidence': confidence.wireName,
        'evidenceLocation': evidenceLocation,
        'impact': impact,
        if (recommendation != null) 'recommendation': recommendation,
        if (ruleId != null) 'ruleId': ruleId,
        if (category != null) 'category': category,
        if (skill != null) 'skill': skill,
        if (evidenceSnippet != null) 'evidenceSnippet': evidenceSnippet,
      };
}

/// JSON encoding for [Evidence].
extension EvidenceJson on Evidence {
  /// JSON representation.
  Map<String, Object?> toJson() => {
        'check': check,
        'state': state.name,
        'command': command,
        'detail': detail,
        'outputExcerpt': outputExcerpt,
      };
}
