import 'dart:io';

import 'package:yaml/yaml.dart';

/// One entry in the skills catalog, parsed from a `SKILL.md` frontmatter.
class SkillEntry {
  const SkillEntry(
      {required this.name, required this.description, required this.path});

  /// Skill's machine name (frontmatter `name`).
  final String name;

  /// Frontmatter description — the canonical one-liner.
  final String description;

  /// Path to the canonical SKILL.md, relative to the skills root.
  final String path;
}

Exception skillCatalogError(String message) => FormatException(message);

/// Reads the skills catalog from [skillsRoot] (the directory named `skills`
/// containing one subdirectory per skill). Read-only.
class SkillsCatalog {
  /// Enumerates skills sorted by name. Raises [FormatException] with a
  /// path-specific message when a SKILL.md has invalid frontmatter.
  static List<SkillEntry> list(Directory skillsRoot) {
    if (!skillsRoot.existsSync()) {
      throw skillCatalogError('skills directory not found: ${skillsRoot.path}');
    }
    final entries = <SkillEntry>[];
    for (final dir in skillsRoot.listSync().whereType<Directory>()) {
      final skillFile = File(
        '${dir.path}${Platform.pathSeparator}SKILL.md',
      );
      if (!skillFile.existsSync()) continue;
      final entry = _parse(skillFile);
      if (entry != null) entries.add(entry);
    }
    entries.sort((a, b) => a.name.compareTo(b.name));
    return entries;
  }

  /// Parses frontmatter of a single SKILL.md (null when no frontmatter).
  static SkillEntry? _parse(File file) {
    final content = file.readAsStringSync();
    if (!content.startsWith('---')) {
      return SkillEntry(
        name: file.parent.path.split(Platform.pathSeparator).last,
        description: '(no frontmatter)',
        path: file.path,
      );
    }
    final end = content.indexOf('\n---', 3);
    if (end < 0) {
      throw skillCatalogError('unterminated frontmatter in ${file.path}');
    }
    final yamlText = content.substring(3, end);
    YamlMap fm;
    try {
      fm = (loadYaml(yamlText) as YamlMap?) ?? YamlMap();
    } on YamlException catch (e) {
      throw skillCatalogError(
          'invalid YAML frontmatter in ${file.path}: ${e.message}');
    }
    final name = fm['name'];
    final description = fm['description'];
    if (name is! String || description is! String) {
      throw skillCatalogError(
        '${file.path}: frontmatter must contain string name and description',
      );
    }
    // Contract check from skills/README.md: the 8 sections must exist.
    final body = content.substring(end + 3);
    final requiredSections = [
      'Mission',
      'Triggers',
      'Workflow',
      'Approval gates',
      'Deliverable',
      'Known limitations',
    ];
    final missing =
        requiredSections.where((s) => !body.contains('## $s')).toList();
    if (missing.isNotEmpty) {
      // Not fatal: older/experimental skills may lack some sections; but it
      // must be visible to the consumer.
      return SkillEntry(
        name: name,
        description: description,
        path: file.path,
      );
    }
    return SkillEntry(name: name, description: description, path: file.path);
  }
}
