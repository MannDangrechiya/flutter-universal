import 'dart:io';

import 'package:test/test.dart';

import 'package:flutter_universal/flutter_universal.dart';

Directory _tmpProject(Map<String, String> files) {
  final dir = Directory.systemTemp.createTempSync('fu_cli_test_');
  files.forEach((path, content) {
    final f = File('${dir.path}${Platform.pathSeparator}$path');
    f.parent.createSync(recursive: true);
    f.writeAsStringSync(content);
  });
  addTearDown(() => dir.deleteSync(recursive: true));
  return dir;
}

const _minimalPubspec = '''
name: demo_app
environment:
  sdk: ">=3.6.0 <4.0.0"
  flutter: ">=3.27.0"
dependencies:
  provider: ^6.1.0
dev_dependencies:
  flutter_lints: ^6.0.0
''';

void main() {
  group('inspectProject', () {
    test('reads a minimal Flutter project correctly', () {
      final dir = _tmpProject({
        'pubspec.yaml': _minimalPubspec,
        'analysis_options.yaml':
            'include: package:flutter_lints/flutter.yaml\n',
        'lib/main.dart': 'void main() {}\n',
        'test/widget_test.dart': 'void main() {}\n',
        'android/gradle.properties': '',
        'ios/Runner.xcodeproj/project.pbxproj': '',
      });
      final facts = inspectProject(dir);
      expect(facts.isPubspecPresent, isTrue);
      expect(facts.projectName, 'demo_app');
      expect(facts.dartConstraint, '>=3.6.0 <4.0.0');
      expect(facts.flutterConstraint, '>=3.27.0');
      expect(facts.dependencies, ['provider']);
      expect(facts.platformDirs, containsAll(['android', 'ios']));
      expect(facts.platformDirs, isNot(contains('linux')));
      expect(facts.hasAnalysisOptions, isTrue);
      expect(facts.analysisIncludesFlutterLints, isTrue);
      expect(facts.testFileCount, 1);
    });

    test('missing pubspec reports unknown, never a guess', () {
      final dir = Directory.systemTemp.createTempSync('fu_cli_empty_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final facts = inspectProject(dir);
      expect(facts.isPubspecPresent, isFalse);
      expect(facts.unparsedReason, isNotNull);
      expect(facts.dartConstraint, isNull);
      expect(facts.projectName, isNotEmpty); // directory name, labeled as such
    });

    test('invalid YAML pubspec yields an explicit reason', () {
      final dir = _tmpProject({
        'pubspec.yaml': 'name: [unbalanced\n  bad: {{{',
      });
      final facts = inspectProject(dir);
      expect(facts.unparsedReason, contains('not valid YAML'));
    });
  });
}
