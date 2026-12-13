import 'package:flutter_universal_core/flutter_universal_core.dart';

import '../audit.dart';
import '../project_facts.dart';
import '../source_scanner.dart';
import 'widget_call_matcher.dart';

/// Supported `flutter_universal doctor --category` filters.
enum DoctorCategory {
  all,
  env,
  responsive,
  a11y,
  forms,
  testing;

  /// Parses a CLI category string, or throws [ArgumentError] if unknown.
  static DoctorCategory parse(String raw) {
    for (final value in DoctorCategory.values) {
      if (value.name == raw) return value;
    }
    throw ArgumentError.value(raw, 'category', 'Unknown doctor category');
  }
}

/// Runs v1.1.0 read-only static rules across project config and Dart sources.
class DoctorRuleEngine {
  static final RegExp _largeFixedDim = RegExp(
    r'\b(?:width|height)\s*:\s*([3-9]\d{2,}|\d{4,})(?:\.\d+)?\b',
  );
  static final RegExp _numericCrossAxis =
      RegExp(r'\bcrossAxisCount\s*:\s*\d+\b');
  static final RegExp _tooltipArg = RegExp(r'\btooltip\s*:');
  static final RegExp _semanticLabelArg =
      RegExp(r'\b(?:semanticLabel|excludeFromSemantics)\s*:');
  static final RegExp _viewportTestSignals = RegExp(
    r'\b(?:flutter_universal_testing|physicalSize|textScaler|textScaleFactor|viewInsets|tablet|landscape)\b',
  );
  static final RegExp _smallTouchTargetDim = RegExp(
    r'\b(?:width|height)\s*:\s*(?:[1-3]?\d|4[0-7])(?:\.\d+)?\b',
  );
  static final RegExp _resizeFalseArg =
      RegExp(r'\bresizeToAvoidBottomInset\s*:\s*false\b');
  static final RegExp _scrollableTrueArg = RegExp(r'\bscrollable\s*:\s*true\b');

  /// Produces prioritized, evidence-backed findings for [facts] and [scan].
  List<Finding> evaluate({
    required ProjectFacts facts,
    required SourceScanResult scan,
    DoctorCategory category = DoctorCategory.all,
  }) {
    final findings = <Finding>[];

    if (_wants(category, DoctorCategory.env)) {
      findings.addAll(_envFindings(facts));
    }

    if (!facts.isPubspecPresent || facts.unparsedReason != null) {
      return findings;
    }

    for (final file in scan.libFiles) {
      if (_wants(category, DoctorCategory.responsive)) {
        findings.addAll(_responsiveFindings(file));
      }
      if (_wants(category, DoctorCategory.a11y)) {
        findings.addAll(_a11yFindings(file));
      }
      if (_wants(category, DoctorCategory.forms)) {
        findings.addAll(_formsFindings(file));
      }
    }

    if (_wants(category, DoctorCategory.testing)) {
      findings.addAll(
        _testingFindings(
          facts,
          scan,
          includeMissingTests: category == DoctorCategory.testing,
        ),
      );
    }

    return findings;
  }

  bool _wants(DoctorCategory active, DoctorCategory target) =>
      active == DoctorCategory.all || active == target;

  List<Finding> _envFindings(ProjectFacts facts) {
    final base = AuditEngine().audit(facts);
    return [
      for (final f in base)
        Finding(
          title: f.title,
          severity: f.severity,
          evidenceLocation: f.evidenceLocation,
          impact: f.impact,
          recommendation: f.recommendation,
          ruleId: _envRuleId(f.title),
          category: f.evidenceLocation == 'facts.tests' ? 'testing' : 'env',
          confidence: FindingConfidence.confirmed,
          skill: f.evidenceLocation == 'facts.tests'
              ? 'flutter-testing-strategy'
              : 'flutter-discovery-audit',
        ),
    ];
  }

  String _envRuleId(String title) {
    if (title.contains('pubspec')) return 'FU-ENV-001';
    if (title.contains('SDK')) return 'FU-ENV-001';
    if (title.contains('analysis_options') || title.contains('lint')) {
      return 'FU-ENV-002';
    }
    if (title.contains('tests')) return 'FU-TEST-001';
    return 'FU-ENV-003';
  }

  List<Finding> _responsiveFindings(ScannedDartFile file) {
    final out = <Finding>[];
    final s = file.sanitizedContent;
    final hasAdaptive = s.contains('LayoutBuilder') ||
        s.contains('ConstrainedBox') ||
        s.contains('MediaQuery');

    // FU-RESP-001: Large fixed width/height on Container/SizedBox
    for (final call in findWidgetCalls(s, const {'Container', 'SizedBox'})) {
      final dimMatch = _largeFixedDim.firstMatch(call.argsText);
      if (dimMatch != null && !hasAdaptive) {
        final line = file.lineAtOffset(call.startOffset);
        out.add(Finding(
          title: 'Fixed large dimension on ${call.name} may overflow',
          severity: Severity.minor,
          evidenceLocation: '${file.relativePath}:$line',
          impact:
              'Hardcoded ${dimMatch.group(0)} can overflow on compact phones or split-screen viewports.',
          recommendation:
              'Replace fixed dimensions with ConstrainedBox, LayoutBuilder, or Flexible/Expanded.',
          ruleId: 'FU-RESP-001',
          category: 'responsive',
          confidence: FindingConfidence.potentialRisk,
          skill: 'flutter-zero-overflow-ui',
          evidenceSnippet: file.lineSnippet(line),
        ));
      }
    }

    // FU-RESP-002: Row with Text children without Expanded/Flexible
    for (final call in findWidgetCalls(s, const {'Row'})) {
      final args = call.argsText;
      if (args.contains('Text(') &&
          !args.contains('Expanded(') &&
          !args.contains('Flexible(')) {
        final line = file.lineAtOffset(call.startOffset);
        out.add(Finding(
          title: 'Row with Text lacks Expanded or Flexible',
          severity: Severity.minor,
          evidenceLocation: '${file.relativePath}:$line',
          impact:
              'Long or scaled text inside an unconstrained Row can cause RenderFlex overflow.',
          recommendation:
              'Wrap Text children in Flexible/Expanded or use Wrap for multi-line flow.',
          ruleId: 'FU-RESP-002',
          category: 'responsive',
          confidence: FindingConfidence.potentialRisk,
          skill: 'flutter-zero-overflow-ui',
          evidenceSnippet: file.lineSnippet(line),
        ));
      }
    }

    // FU-RESP-003: GridView.count with fixed crossAxisCount
    for (final call in findWidgetCalls(s, const {'GridView.count'})) {
      if (_numericCrossAxis.hasMatch(call.argsText) && !hasAdaptive) {
        final line = file.lineAtOffset(call.startOffset);
        out.add(Finding(
          title: 'GridView.count uses fixed crossAxisCount',
          severity: Severity.minor,
          evidenceLocation: '${file.relativePath}:$line',
          impact:
              'Fixed column counts do not adapt between compact phones, tablets, and landscape.',
          recommendation:
              'Use SliverGridDelegateWithMaxCrossAxisExtent or compute crossAxisCount via LayoutBuilder.',
          ruleId: 'FU-RESP-003',
          category: 'responsive',
          confidence: FindingConfidence.potentialRisk,
          skill: 'flutter-zero-overflow-ui',
          evidenceSnippet: file.lineSnippet(line),
        ));
      }
    }

    return out;
  }

  List<Finding> _a11yFindings(ScannedDartFile file) {
    final out = <Finding>[];
    final s = file.sanitizedContent;

    // FU-A11Y-001: IconButton missing tooltip
    for (final call in findWidgetCalls(s, const {'IconButton'})) {
      if (!_tooltipArg.hasMatch(call.argsText) &&
          !_hasNearbySemantics(s, call.startOffset)) {
        final line = file.lineAtOffset(call.startOffset);
        out.add(Finding(
          title: 'IconButton missing tooltip or semantic label',
          severity: Severity.major,
          evidenceLocation: '${file.relativePath}:$line',
          impact:
              'Screen readers cannot announce the action of an unlabeled IconButton.',
          recommendation:
              "Add `tooltip: '...'` (or wrap in a labeled Semantics widget).",
          ruleId: 'FU-A11Y-001',
          category: 'a11y',
          confidence: FindingConfidence.confirmed,
          skill: 'flutter-zero-overflow-ui',
          evidenceSnippet: file.lineSnippet(line),
        ));
      }
    }

    // FU-A11Y-002: GestureDetector / InkWell without Semantics
    for (final call
        in findWidgetCalls(s, const {'GestureDetector', 'InkWell'})) {
      if (!_hasNearbySemantics(s, call.startOffset) &&
          !call.argsText.contains('excludeFromSemantics')) {
        final line = file.lineAtOffset(call.startOffset);
        out.add(Finding(
          title: '${call.name} may lack explicit Semantics',
          severity: Severity.minor,
          evidenceLocation: '${file.relativePath}:$line',
          impact:
              'Custom tap targets without Semantics(button: true, label: ...) may be unclear to assistive tech.',
          recommendation:
              'Wrap in Semantics(button: true, label: ...) or prefer standard Material/Cupertino buttons.',
          ruleId: 'FU-A11Y-002',
          category: 'a11y',
          confidence: FindingConfidence.potentialRisk,
          skill: 'flutter-zero-overflow-ui',
          evidenceSnippet: file.lineSnippet(line),
        ));
      }
    }

    // FU-A11Y-003: Image without semanticLabel or excludeFromSemantics
    for (final call in findWidgetCalls(
      s,
      const {'Image', 'Image.asset', 'Image.network'},
    )) {
      if (!_semanticLabelArg.hasMatch(call.argsText) &&
          !_hasNearbySemantics(s, call.startOffset)) {
        final line = file.lineAtOffset(call.startOffset);
        out.add(Finding(
          title: '${call.name} missing semanticLabel',
          severity: Severity.minor,
          evidenceLocation: '${file.relativePath}:$line',
          impact:
              'Informative images without semanticLabel are skipped or announced as unlabeled.',
          recommendation:
              'Provide `semanticLabel` for informative images or `excludeFromSemantics: true` for decorative ones.',
          ruleId: 'FU-A11Y-003',
          category: 'a11y',
          confidence: FindingConfidence.potentialRisk,
          skill: 'flutter-zero-overflow-ui',
          evidenceSnippet: file.lineSnippet(line),
        ));
      }
    }

    // FU-A11Y-004: Small (< 48dp) container/box wrapping interactive widget
    for (final call in findWidgetCalls(s, const {'Container', 'SizedBox'})) {
      final hasInteractiveChild = call.argsText.contains('GestureDetector(') ||
          call.argsText.contains('InkWell(') ||
          call.argsText.contains('IconButton(');
      if (hasInteractiveChild && _smallTouchTargetDim.hasMatch(call.argsText)) {
        final line = file.lineAtOffset(call.startOffset);
        out.add(Finding(
          title: 'Interactive target may be smaller than 48x48dp',
          severity: Severity.minor,
          evidenceLocation: '${file.relativePath}:$line',
          impact:
              'Touch targets under 48x48dp are harder to tap and fail mobile accessibility guidelines.',
          recommendation:
              'Ensure interactive hit areas are at least 48x48dp (e.g. ConstrainedBox(minWidth: 48, minHeight: 48)).',
          ruleId: 'FU-A11Y-004',
          category: 'a11y',
          confidence: FindingConfidence.potentialRisk,
          skill: 'flutter-zero-overflow-ui',
          evidenceSnippet: file.lineSnippet(line),
        ));
      }
    }

    return out;
  }

  List<Finding> _formsFindings(ScannedDartFile file) {
    final out = <Finding>[];
    final s = file.sanitizedContent;
    final hasScrollWrapper = s.contains('SingleChildScrollView') ||
        s.contains('ListView') ||
        s.contains('CustomScrollView');

    // FU-FORM-001: TextField/TextFormField in Column without scroll ancestor
    if (!hasScrollWrapper) {
      for (final call in findWidgetCalls(s, const {'Column'})) {
        if (call.argsText.contains('TextField(') ||
            call.argsText.contains('TextFormField(')) {
          final line = file.lineAtOffset(call.startOffset);
          out.add(Finding(
            title: 'Form input inside non-scrollable Column',
            severity: Severity.minor,
            evidenceLocation: '${file.relativePath}:$line',
            impact:
                'On-screen keyboard insets can cause bottom overflow or clip submit buttons.',
            recommendation:
                'Wrap form content in SingleChildScrollView or ListView with keyboardDismissBehavior.',
            ruleId: 'FU-FORM-001',
            category: 'forms',
            confidence: FindingConfidence.potentialRisk,
            skill: 'flutter-zero-overflow-ui',
            evidenceSnippet: file.lineSnippet(line),
          ));
        }
      }
    }

    // FU-FORM-002: AlertDialog/Dialog with Column and no SingleChildScrollView
    for (final call in findWidgetCalls(s, const {'AlertDialog', 'Dialog'})) {
      final args = call.argsText;
      final isScrollableAlert =
          call.name == 'AlertDialog' && _scrollableTrueArg.hasMatch(args);
      if (!isScrollableAlert &&
          args.contains('Column(') &&
          !args.contains('SingleChildScrollView') &&
          !args.contains('ListView')) {
        final line = file.lineAtOffset(call.startOffset);
        out.add(Finding(
          title: '${call.name} uses Column without SingleChildScrollView',
          severity: Severity.minor,
          evidenceLocation: '${file.relativePath}:$line',
          impact:
              'Dialogs with large text scaling or keyboard open can overflow vertically.',
          recommendation:
              'Set `scrollable: true` on AlertDialog or wrap content in SingleChildScrollView.',
          ruleId: 'FU-FORM-002',
          category: 'forms',
          confidence: FindingConfidence.potentialRisk,
          skill: 'flutter-zero-overflow-ui',
          evidenceSnippet: file.lineSnippet(line),
        ));
      }
    }

    // FU-FORM-003: Scaffold resizeToAvoidBottomInset: false with text inputs
    if (s.contains('TextField(') || s.contains('TextFormField(')) {
      for (final call in findWidgetCalls(s, const {'Scaffold'})) {
        if (_resizeFalseArg.hasMatch(call.argsText)) {
          final line = file.lineAtOffset(call.startOffset);
          out.add(Finding(
            title: 'Scaffold disables resizeToAvoidBottomInset with inputs',
            severity: Severity.major,
            evidenceLocation: '${file.relativePath}:$line',
            impact:
                'On-screen keyboard can overlap TextField/TextFormField widgets when resizeToAvoidBottomInset is false.',
            recommendation:
                'Remove `resizeToAvoidBottomInset: false` or manually pad for `MediaQuery.viewInsetsOf(context).bottom`.',
            ruleId: 'FU-FORM-003',
            category: 'forms',
            confidence: FindingConfidence.potentialRisk,
            skill: 'flutter-zero-overflow-ui',
            evidenceSnippet: file.lineSnippet(line),
          ));
        }
      }
    }

    // FU-FORM-004: Multiple text inputs without textInputAction
    final textInputs = findWidgetCalls(s, const {'TextField', 'TextFormField'});
    if (textInputs.length > 1 && !s.contains('textInputAction:')) {
      final first = textInputs.first;
      final line = file.lineAtOffset(first.startOffset);
      out.add(Finding(
        title: 'Multi-field form lacks textInputAction',
        severity: Severity.info,
        evidenceLocation: '${file.relativePath}:$line',
        impact:
            'Users cannot step smoothly between fields with keyboard Next/Done actions.',
        recommendation:
            'Set `textInputAction: TextInputAction.next` (and `.done` on the final field).',
        ruleId: 'FU-FORM-004',
        category: 'forms',
        confidence: FindingConfidence.potentialRisk,
        skill: 'flutter-zero-overflow-ui',
        evidenceSnippet: file.lineSnippet(line),
      ));
    }

    return out;
  }

  List<Finding> _testingFindings(
    ProjectFacts facts,
    SourceScanResult scan, {
    required bool includeMissingTests,
  }) {
    if (facts.testFileCount == 0 && facts.integrationTestFileCount == 0) {
      if (!includeMissingTests) return const [];
      return const [
        Finding(
          title: 'No tests found',
          severity: Severity.major,
          evidenceLocation: 'facts.tests',
          impact: 'No executable verification evidence exists (FU-TEST-001).',
          recommendation:
              'Add at least one unit/widget test; see flutter-testing-strategy skill.',
          ruleId: 'FU-TEST-001',
          category: 'testing',
          confidence: FindingConfidence.confirmed,
          skill: 'flutter-testing-strategy',
        ),
      ];
    }

    final hasViewportCoverage = scan.testFiles.any(
      (f) => _viewportTestSignals.hasMatch(f.content),
    );
    if (!hasViewportCoverage) {
      return const [
        Finding(
          title: 'No multi-viewport or text-scale widget tests detected',
          severity: Severity.major,
          evidenceLocation: 'test/',
          impact:
              'Existing tests do not verify phone/tablet viewports, keyboard insets, or large text scaling.',
          recommendation:
              'Add viewport matrix tests using flutter_universal_testing or MediaQuery/physicalSize overrides.',
          ruleId: 'FU-TEST-002',
          category: 'testing',
          confidence: FindingConfidence.confirmed,
          skill: 'flutter-testing-strategy',
        ),
      ];
    }

    return const [];
  }

  bool _hasNearbySemantics(String sanitized, int offset) {
    final start = offset - 160 < 0 ? 0 : offset - 160;
    final prefix = sanitized.substring(start, offset);
    return prefix.contains('Semantics(') || prefix.contains('MergeSemantics(');
  }
}
