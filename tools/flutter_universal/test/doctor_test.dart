import 'dart:io';

import 'package:flutter_universal/flutter_universal.dart';
import 'package:flutter_universal_core/flutter_universal_core.dart';
import 'package:test/test.dart';

void main() {
  group('SourceScanner', () {
    test('stripCommentsAndStrings preserves line numbers and masks comments',
        () {
      const source = '''
// Container(width: 420)
/*
  IconButton(icon: Icon(Icons.add), onPressed: null)
*/
final label = 'Container(width: 500)';
final widget = Container(width: 350);
''';
      final stripped = SourceScanner.stripCommentsAndStrings(source);
      expect(stripped.split('\n').length, source.split('\n').length);
      expect(stripped.contains('420'), isFalse);
      expect(stripped.contains('IconButton'), isFalse);
      expect(stripped.contains('500'), isFalse);
      expect(stripped.contains('Container(width: 350)'), isTrue);
    });
  });

  group('DoctorRunner & DoctorRuleEngine', () {
    late Directory tempRoot;

    setUp(() {
      tempRoot = Directory.systemTemp.createTempSync('fu_doctor_test_');
    });

    tearDown(() {
      if (tempRoot.existsSync()) {
        tempRoot.deleteSync(recursive: true);
      }
    });

    test('reports FU-ENV-001 when pubspec.yaml is missing', () {
      final report = DoctorRunner.run(
        tempRoot,
        env: const DoctorEnvironment(skipped: true),
      );
      expect(report.schemaVersion, '1.1.0');
      expect(report.findings.any((f) => f.ruleId == 'FU-ENV-001'), isTrue);
    });

    test('detects responsive, a11y, forms, and testing findings with lines',
        () {
      _writeFixture(tempRoot, {
        'pubspec.yaml': '''
name: sample_app
environment:
  sdk: ">=3.6.0 <4.0.0"
dependencies:
  flutter:
    sdk: flutter
''',
        'analysis_options.yaml': '''
include: package:flutter_lints/flutter.yaml
''',
        'lib/home.dart': '''
import 'package:flutter/material.dart';

class HomeView extends StatelessWidget {
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(width: 420),
        Row(children: [Text('Long title')]),
        GridView.count(crossAxisCount: 3),
        IconButton(icon: Icon(Icons.settings), onPressed: () {}),
        GestureDetector(onTap: () {}, child: Text('Tap')),
        Image.asset('assets/logo.png'),
        TextFormField(),
        AlertDialog(content: Column(children: [Text('Hi')])),
      ],
    );
  }
}
''',
        'test/home_test.dart': '''
void main() {}
''',
      });

      final report = DoctorRunner.run(
        tempRoot,
        env: const DoctorEnvironment(skipped: true),
      );
      final ruleIds = report.findings.map((f) => f.ruleId).toSet();

      expect(
        ruleIds,
        containsAll([
          'FU-RESP-001',
          'FU-RESP-002',
          'FU-RESP-003',
          'FU-A11Y-001',
          'FU-A11Y-002',
          'FU-A11Y-003',
          'FU-FORM-001',
          'FU-FORM-002',
          'FU-TEST-002',
        ]),
      );

      final iconFinding =
          report.findings.firstWhere((f) => f.ruleId == 'FU-A11Y-001');
      expect(iconFinding.confidence, FindingConfidence.confirmed);
      expect(iconFinding.evidenceLocation, 'lib/home.dart:10');
      expect(iconFinding.skill, 'flutter-zero-overflow-ui');

      final respFinding =
          report.findings.firstWhere((f) => f.ruleId == 'FU-RESP-001');
      expect(respFinding.confidence, FindingConfidence.potentialRisk);
      expect(respFinding.evidenceLocation, 'lib/home.dart:7');

      final textOut = renderDoctorText(
        report,
        env: const DoctorEnvironment(skipped: true),
      );
      expect(textOut, contains('[RESPONSIVE UI]'));
      expect(textOut, contains('[ACCESSIBILITY]'));
      expect(textOut, contains('[FORMS & KEYBOARD]'));
      expect(textOut, contains('[TESTING]'));
      expect(textOut, contains('All doctor checks are strictly read-only.'));
    });

    test(
        'passes clean adaptive project without false positives and never edits',
        () {
      _writeFixture(tempRoot, {
        'pubspec.yaml': '''
name: clean_app
environment:
  sdk: ">=3.6.0 <4.0.0"
dependencies:
  flutter:
    sdk: flutter
''',
        'analysis_options.yaml': '''
include: package:flutter_lints/flutter.yaml
''',
        '.github/workflows/ci.yml': 'name: CI\n',
        'android/build.gradle': '',
        'lib/clean.dart': '''
import 'package:flutter/material.dart';

class CleanView extends StatelessWidget {
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: Column(
          children: [
            Row(children: [Expanded(child: Text('Adapts'))]),
            IconButton(
              tooltip: 'Settings',
              icon: Icon(Icons.settings),
              onPressed: () {},
            ),
            Image.asset('assets/logo.png', semanticLabel: 'App logo'),
            TextFormField(),
          ],
        ),
      ),
    );
  }
}
''',
        'test/viewport_test.dart': '''
// Covers tablet and textScaler
void main() {
  final size = physicalSize;
}
''',
        'integration_test/app_test.dart': 'void main() {}\n',
      });

      final cleanFile = File('${tempRoot.path}/lib/clean.dart');
      final beforeContent = cleanFile.readAsStringSync();

      final report = DoctorRunner.run(
        tempRoot,
        env: const DoctorEnvironment(skipped: true),
      );
      final sourceRules = report.findings
          .where((f) =>
              f.category == 'responsive' ||
              f.category == 'a11y' ||
              f.category == 'forms' ||
              f.category == 'testing')
          .toList();
      expect(sourceRules, isEmpty);
      expect(cleanFile.readAsStringSync(), beforeContent);
    });

    test('category filter isolates requested rules', () {
      _writeFixture(tempRoot, {
        'pubspec.yaml':
            'name: filter_app\nenvironment:\n  sdk: ">=3.6.0 <4.0.0"\n',
        'lib/a.dart':
            "final x = IconButton(onPressed: () {}, icon: Icon(Icons.add));\n",
      });

      final a11yOnly = DoctorRunner.run(
        tempRoot,
        category: DoctorCategory.a11y,
        env: const DoctorEnvironment(skipped: true),
      );
      expect(a11yOnly.findings.every((f) => f.category == 'a11y'), isTrue);
      expect(a11yOnly.findings.any((f) => f.ruleId == 'FU-A11Y-001'), isTrue);

      final testingOnly = DoctorRunner.run(
        tempRoot,
        category: DoctorCategory.testing,
        env: const DoctorEnvironment(skipped: true),
      );
      expect(testingOnly.findings.single.ruleId, 'FU-TEST-001');
    });

    test('detects FU-A11Y-004, FU-FORM-003, and FU-FORM-004', () {
      _writeFixture(tempRoot, {
        'pubspec.yaml': '''
name: deep_rules_app
environment:
  sdk: ">=3.6.0 <4.0.0"
dependencies:
  flutter:
    sdk: flutter
''',
        'lib/form.dart': '''
import 'package:flutter/material.dart';

class FormPage extends StatelessWidget {
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(width: 28, height: 28, child: InkWell(onTap: () {})),
            TextFormField(),
            TextFormField(),
          ],
        ),
      ),
    );
  }
}
''',
      });

      final report = DoctorRunner.run(
        tempRoot,
        env: const DoctorEnvironment(skipped: true),
      );
      final ids = report.findings.map((f) => f.ruleId).toSet();
      expect(ids, containsAll(['FU-A11Y-004', 'FU-FORM-003', 'FU-FORM-004']));
    });
  });
}

void _writeFixture(Directory root, Map<String, String> files) {
  for (final entry in files.entries) {
    final file = File('${root.path}/${entry.key}');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(entry.value);
  }
}
