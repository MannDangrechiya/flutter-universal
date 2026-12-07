import 'dart:io';

import 'package:test/test.dart';

import 'package:flutter_universal/flutter_universal.dart';

File _tmpRegistry(String yaml) {
  final dir = Directory.systemTemp.createTempSync('fu_registry_test_');
  final f = File('${dir.path}${Platform.pathSeparator}capabilities.yaml');
  f.writeAsStringSync(yaml);
  addTearDown(() => dir.deleteSync(recursive: true));
  return f;
}

String _entry(
  String id, {
  String status = 'PLANNED',
  String dependsOn = '[]',
  bool withCriteria = true,
}) =>
    '''
  - id: $id
    name: N
    description: D
    version: 0.1.0
    category: ui
    status: $status
    criteria: ${withCriteria ? 'criteria text' : ''}
    depends_on: $dependsOn
    platforms: [n/a]
    min_tested_sdk: n/a
    install: install
    verify: verify
    evidence: evidence
    limitations: none
    related: []
''';

void main() {
  group('RegistryValidator', () {
    test('valid registry passes', () {
      final f = _tmpRegistry('''
capabilities:
${_entry('FU-UI-001')}
${_entry('FU-UI-002', dependsOn: '[FU-UI-001]')}
''');
      expect(RegistryValidator.validate(f), isEmpty);
    });

    test('bad id pattern is rejected', () {
      final f = _tmpRegistry('''
capabilities:
${_entry('UI-001')}
''');
      final issues = RegistryValidator.validate(f);
      expect(issues.map((i) => i.message), contains(contains('pattern')));
    });

    test('unknown status vocabulary is rejected', () {
      final f = _tmpRegistry('''
capabilities:
${_entry('FU-UI-003', status: 'WIP')}
''');
      final issues = RegistryValidator.validate(f);
      expect(issues.map((i) => i.message), contains(contains('status')));
    });

    test('duplicate ids rejected', () {
      final f = _tmpRegistry('''
capabilities:
${_entry('FU-UI-004')}
${_entry('FU-UI-004')}
''');
      final issues = RegistryValidator.validate(f);
      expect(issues.map((i) => i.message), contains(contains('duplicate')));
    });

    test('dependency cycles detected', () {
      final f = _tmpRegistry('''
capabilities:
${_entry('FU-UI-005', dependsOn: '[FU-UI-006]')}
${_entry('FU-UI-006', dependsOn: '[FU-UI-005]')}
''');
      final issues = RegistryValidator.validate(f);
      expect(issues.map((i) => i.message), contains(contains('cycle')));
    });

    test('dependency on an unknown id detected', () {
      final f = _tmpRegistry('''
capabilities:
${_entry('FU-UI-007', dependsOn: '[FU-UI-999]')}
''');
      final issues = RegistryValidator.validate(f);
      expect(issues.map((i) => i.message), contains(contains('unknown id')));
    });

    test('missing file produces one explicit issue', () {
      final f = File(
        '${Directory.systemTemp.path}${Platform.pathSeparator}no_such_registry.yaml',
      );
      final issues = RegistryValidator.validate(f);
      expect(issues, hasLength(1));
      expect(issues.single.message, contains('not found'));
    });
  });
}
