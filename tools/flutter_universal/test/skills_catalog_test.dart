import 'dart:io';

import 'package:test/test.dart';

import 'package:flutter_universal/flutter_universal.dart';

Directory _tmpSkills(Map<String, String> files) {
  final dir = Directory.systemTemp.createTempSync('fu_skills_test_');
  files.forEach((path, content) {
    final f = File('${dir.path}${Platform.pathSeparator}$path');
    f.parent.createSync(recursive: true);
    f.writeAsStringSync(content);
  });
  addTearDown(() => dir.deleteSync(recursive: true));
  return dir;
}

String _validSkill(String name, {String description = 'A test skill.'}) => '''
---
name: $name
description: $description
---

# $name

## Mission
Do the thing.

## Triggers
- when asked

## Workflow
1. step one

## Approval gates
- gate

## Deliverable
report

## Known limitations
- none proven
''';

void main() {
  group('SkillsCatalog', () {
    test('lists skills sorted with frontmatter parsed', () {
      final root = _tmpSkills({
        'zeta/SKILL.md': _validSkill('zeta-skill'),
        'alpha/SKILL.md': _validSkill('alpha-skill'),
        'not-a-skill/README.md': 'irrelevant',
      });
      final entries = SkillsCatalog.list(root);
      expect(entries.map((e) => e.name), ['alpha-skill', 'zeta-skill']);
      expect(entries.first.description, 'A test skill.');
    });

    test('unknown skills root produces a clear error', () {
      final missing = Directory(
        '${Directory.systemTemp.path}${Platform.pathSeparator}fu_missing_skills_xyz',
      );
      expect(
        () => SkillsCatalog.list(missing),
        throwsA(isA<FormatException>()),
      );
    });

    test('unterminated frontmatter is an explicit error, not silence', () {
      final root = _tmpSkills({
        'broken/SKILL.md': '---\nname: x\nno terminator',
      });
      expect(
        () => SkillsCatalog.list(root),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('LayoutPaths', () {
    test('derives package and repo roots from a script path', () {
      const script = '/repo/tools/flutter_universal/bin/main.dart';
      expect(
        LayoutPaths.packageRootOf(script).path.replaceAll('\\', '/'),
        '/repo/tools/flutter_universal',
      );
      expect(
        LayoutPaths.repoRootOf(script).path.replaceAll('\\', '/'),
        '/repo',
      );
    });
  });
}
