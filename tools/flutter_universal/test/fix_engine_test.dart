import 'dart:io';

import 'package:flutter_universal/flutter_universal.dart';
import 'package:test/test.dart';

void main() {
  group('FixEngine', () {
    late Directory tempRoot;

    setUp(() {
      tempRoot = Directory.systemTemp.createTempSync('fu_fix_test_');
    });

    tearDown(() {
      if (tempRoot.existsSync()) {
        tempRoot.deleteSync(recursive: true);
      }
    });

    test(
        'plans diffs without modifying files, applies with backup, and reverts',
        () {
      _writeFixture(tempRoot, {
        'pubspec.yaml': '''
name: fix_demo
environment:
  sdk: ">=3.6.0 <4.0.0"
dependencies:
  flutter:
    sdk: flutter
''',
        'analysis_options.yaml':
            'include: package:flutter_lints/flutter.yaml\n',
        'lib/page.dart': '''
import 'package:flutter/material.dart';

class DemoPage extends StatelessWidget {
  Widget build(BuildContext context) {
    return Column(
      children: [
        IconButton(icon: Icon(Icons.add), onPressed: () {}),
        AlertDialog(content: Column(children: [Text('Hello')])),
      ],
    );
  }
}
''',
      });

      final pageFile = File('${tempRoot.path}/lib/page.dart');
      final originalPage = pageFile.readAsStringSync();

      // 1. Plan (dry-run) must not touch files
      final patches = FixEngine.plan(tempRoot);
      expect(
        patches.map((p) => p.relativePath),
        containsAll([
          'lib/page.dart',
          'test/flutter_universal_viewport_test.dart',
          '.github/workflows/flutter_universal_ci.yml',
        ]),
      );
      expect(pageFile.readAsStringSync(), originalPage);
      expect(
        File('${tempRoot.path}/test/flutter_universal_viewport_test.dart')
            .existsSync(),
        isFalse,
      );

      final diffText = patches.first.renderDiff();
      expect(diffText, contains('--- a/lib/page.dart'));
      expect(diffText, contains('+++ b/lib/page.dart'));

      // 2. Apply with backup
      final applied = FixEngine.applyPatches(tempRoot, patches);
      expect(applied.appliedPaths.length, 3);
      expect(applied.backupDir, isNotNull);

      final updatedPage = pageFile.readAsStringSync();
      expect(updatedPage, contains("IconButton(tooltip: 'Action', "));
      expect(updatedPage, contains('AlertDialog(scrollable: true, '));
      expect(
        File('${tempRoot.path}/test/flutter_universal_viewport_test.dart')
            .existsSync(),
        isTrue,
      );
      expect(
        File('${tempRoot.path}/.github/workflows/flutter_universal_ci.yml')
            .existsSync(),
        isTrue,
      );

      // Re-running doctor confirms fixed rules are resolved
      final afterReport = DoctorRunner.run(
        tempRoot,
        env: const DoctorEnvironment(skipped: true),
      );
      final remainingIds = afterReport.findings.map((f) => f.ruleId).toSet();
      expect(remainingIds.contains('FU-A11Y-001'), isFalse);
      expect(remainingIds.contains('FU-FORM-002'), isFalse);
      expect(remainingIds.contains('FU-TEST-002'), isFalse);

      // 3. Revert restores original state and removes scaffolded files
      final reverted = FixEngine.revert(tempRoot);
      expect(reverted, isNotEmpty);
      expect(pageFile.readAsStringSync(), originalPage);
      expect(
        File('${tempRoot.path}/test/flutter_universal_viewport_test.dart')
            .existsSync(),
        isFalse,
      );
      expect(
        Directory('${tempRoot.path}/${FixEngine.backupFolderName}')
            .existsSync(),
        isFalse,
      );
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
