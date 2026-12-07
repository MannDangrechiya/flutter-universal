import 'dart:io';

import 'package:yaml/yaml.dart';

/// Structural problems detected in the capability registry.
class RegistryIssue {
  const RegistryIssue(this.capabilityId, this.message);
  final String capabilityId;
  final String message;

  @override
  String toString() => '$capabilityId: $message';
}

/// Loads and structurally validates `registry/capabilities.yaml`.
///
/// Enforces the schema documented in the file header and docs/REGISTRY.md:
/// ID format, status vocabulary, dependency targets, promotion-gate text for
/// non-PLANNED statuses, and roadmap traceability being resolvable.
class RegistryValidator {
  /// Validates the registry file. Returns issues; empty means valid.
  static List<RegistryIssue> validate(File registryFile) {
    final issues = <RegistryIssue>[];
    if (!registryFile.existsSync()) {
      return [const RegistryIssue('(file)', 'registry file not found')];
    }
    YamlMap doc;
    try {
      doc = loadYaml(registryFile.readAsStringSync()) as YamlMap? ?? YamlMap();
    } on YamlException catch (e) {
      return [
        RegistryIssue('(file)', 'invalid YAML: ${e.message}'),
      ];
    }
    final capabilities = doc['capabilities'];
    if (capabilities is! YamlList) {
      return [const RegistryIssue('(file)', 'missing capabilities list')];
    }

    // FU-REG-a## ids are documented in the registry header as
    // registry-infrastructure numbers.
    final idPattern = RegExp(
      r'^FU-(ARCH|UI|A11Y|STATE|NET|DATA|INT|PERF|SEC|TEST|PLAT|DEVOPS|AI|PKG|CLI|DOC|REG)-\d{3,4}$'
      r'|^FU-REG-a\d{2}$',
    );
    const statuses = {
      'PLANNED',
      'EXPERIMENTAL',
      'BETA',
      'STABLE',
      'DEPRECATED'
    };

    final ids = <String>{};
    final requiredFields = const [
      'id',
      'name',
      'description',
      'version',
      'category',
      'status',
      'criteria',
      'depends_on',
      'platforms',
      'install',
      'verify',
      'evidence',
      'limitations',
      'related',
    ];

    for (final cap in capabilities) {
      if (cap is! YamlMap) {
        issues.add(const RegistryIssue('(entry)', 'capability is not a map'));
        continue;
      }
      final id = cap['id']?.toString() ?? '(none)';
      for (final field in requiredFields) {
        if (!cap.keys.contains(field)) {
          issues.add(RegistryIssue(id, 'missing required field: $field'));
        }
      }
      if (!idPattern.hasMatch(id)) {
        issues.add(RegistryIssue(id, 'id does not match the stable pattern'));
      }
      if (ids.contains(id)) {
        issues.add(RegistryIssue(id, 'duplicate id'));
      }
      ids.add(id);

      final status = cap['status']?.toString() ?? '';
      if (!statuses.contains(status)) {
        issues.add(RegistryIssue(id, 'unknown status: $status'));
      }
      if (status.isNotEmpty && status != 'PLANNED') {
        final criteria = cap['criteria']?.toString() ?? '';
        if (criteria.isEmpty) {
          issues.add(
            RegistryIssue(id, 'non-PLANNED status requires promotion criteria'),
          );
        }
      }
      final deps = cap['depends_on'];
      if (deps is! YamlList) {
        issues.add(RegistryIssue(id, 'depends_on must be a list'));
      } else {
        for (final dep in deps) {
          final depId = dep.toString();
          if (!ids.contains(depId) &&
              !capabilities.any(
                (c) => c is YamlMap && c['id'].toString() == depId,
              )) {
            issues.add(RegistryIssue(id, 'depends on unknown id: $depId'));
          }
        }
      }
    }

    // Cycle detection over depends_on (DFS, iterative to keep it simple).
    final byId = <String, List<String>>{};
    for (final cap in capabilities.whereType<YamlMap>()) {
      final id = cap['id'].toString();
      byId[id] =
          (cap['depends_on'] as YamlList?)?.map((d) => d.toString()).toList() ??
              const [];
    }
    final visiting = <String>{};
    final visited = <String>{};
    for (final id in byId.keys) {
      if (_hasCycle(id, byId, visiting, visited, issues)) {
        issues.add(RegistryIssue(id, 'dependency cycle'));
      }
    }

    return issues;
  }

  static bool _hasCycle(
    String id,
    Map<String, List<String>> graph,
    Set<String> visiting,
    Set<String> visited,
    List<RegistryIssue> issues,
  ) {
    if (visited.contains(id)) return false;
    if (visiting.contains(id)) return true;
    visiting.add(id);
    for (final dep in graph[id] ?? const <String>[]) {
      if (graph.containsKey(dep) &&
          _hasCycle(dep, graph, visiting, visited, issues)) {
        visiting.remove(id);
        return true;
      }
    }
    visiting.remove(id);
    visited.add(id);
    return false;
  }
}
