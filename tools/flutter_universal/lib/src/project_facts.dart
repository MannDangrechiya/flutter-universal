import 'dart:io';

import 'package:yaml/yaml.dart';

/// Observed facts about a Flutter/Dart project directory.
///
/// Every field is either observed or stated as explicitly unknown — the
/// model cannot express a guessed value (FU-CORE-001.2).
class ProjectFacts {
  const ProjectFacts({
    required this.projectName,
    this.flutterConstraint,
    this.dartConstraint,
    this.dependencies = const [],
    this.devDependencies = const [],
    this.platformDirs = const [],
    this.hasAnalysisOptions = false,
    this.analysisIncludesFlutterLints = false,
    this.testFileCount = 0,
    this.integrationTestFileCount = 0,
    this.hasGithubWorkflows = false,
    this.hasL10nConfig = false,
    this.isPubspecPresent = false,
    this.unparsedReason,
  });

  /// True when a parseable `pubspec.yaml` exists.
  final bool isPubspecPresent;

  /// Project name from pubspec, or the directory name when pubspec is absent.
  final String projectName;

  /// `environment.flutter` constraint as raw string, else null (unknown).
  final String? flutterConstraint;

  /// `environment.sdk` constraint as raw string, else null (unknown).
  final String? dartConstraint;

  /// Runtime dependency names, unversioned.
  final List<String> dependencies;

  /// Dev dependency names, unversioned.
  final List<String> devDependencies;

  /// Which of android/ios/web/windows/macos/linux folders exist.
  final List<String> platformDirs;

  /// `analysis_options.yaml` presence.
  final bool hasAnalysisOptions;

  /// True when analysis options include one of the known Flutter lint sets.
  final bool analysisIncludesFlutterLints;

  /// Number of `*_test.dart` files under `test/` (recursive).
  final int testFileCount;

  /// Number of `*_test.dart` files under `integration_test/`.
  final int integrationTestFileCount;

  /// `.github/workflows` exists with at least one yaml file.
  final bool hasGithubWorkflows;

  /// `l10n.yaml` present.
  final bool hasL10nConfig;

  /// When the project could not be parsed, why (else null).
  final String? unparsedReason;

  /// Serializes facts deterministically (sorted keys and lists).
  Map<String, Object?> toJson() => {
        'projectName': projectName,
        'pubspecPresent': isPubspecPresent,
        'flutterConstraint': flutterConstraint,
        'dartConstraint': dartConstraint,
        'dependencies': [...dependencies]..sort(),
        'devDependencies': [...devDependencies]..sort(),
        'platformDirs': [...platformDirs]..sort(),
        'hasAnalysisOptions': hasAnalysisOptions,
        'analysisIncludesFlutterLints': analysisIncludesFlutterLints,
        'testFileCount': testFileCount,
        'integrationTestFileCount': integrationTestFileCount,
        'hasGithubWorkflows': hasGithubWorkflows,
        'hasL10nConfig': hasL10nConfig,
        'unparsedReason': unparsedReason,
      };
}

const _knownPlatformDirs = [
  'android',
  'ios',
  'web',
  'windows',
  'macos',
  'linux',
];

const _flutterLintSets = [
  'flutter_lints',
  'package:flutter_lints/flutter.yaml',
  'package:lints/recommended.yaml',
  'package:lint/strict.yaml',
  'package:very_good_analysis/analysis_options.yaml',
];

/// Reads [root] and produces [ProjectFacts]. Read-only: opens files but
/// never writes anything.
ProjectFacts inspectProject(Directory root) {
  final pubspecFile = File(_join(root, 'pubspec.yaml'));
  var name = root.path.split(Platform.pathSeparator).last;
  if (name.isEmpty) name = root.path;

  if (!pubspecFile.existsSync()) {
    return ProjectFacts(
      projectName: name,
      isPubspecPresent: false,
      unparsedReason: 'pubspec.yaml not found in ${root.path}',
    );
  }

  YamlMap pubspec;
  try {
    pubspec =
        (loadYaml(pubspecFile.readAsStringSync()) as YamlMap?) ?? YamlMap();
  } on YamlException catch (e) {
    return ProjectFacts(
      projectName: name,
      isPubspecPresent: false,
      unparsedReason: 'pubspec.yaml is not valid YAML: ${e.message}',
    );
  }

  String asString(Object? v) => v?.toString() ?? '';

  final environment = pubspec['environment'];
  final flutterConstraint =
      environment is Map ? asString(environment['flutter']) : '';
  final dartConstraint = environment is Map ? asString(environment['sdk']) : '';

  List<String> namesOf(Object? section) {
    if (section is! Map) return const [];
    return section.keys.map(asString).where((s) => s.isNotEmpty).toList();
  }

  final platformDirs = _knownPlatformDirs
      .where((d) => Directory(_join(root, d)).existsSync())
      .toList();

  var hasLints = false;
  final analysisFile = File(_join(root, 'analysis_options.yaml'));
  if (analysisFile.existsSync()) {
    try {
      final analysis = loadYaml(analysisFile.readAsStringSync()) as YamlMap?;
      final include = asString(analysis?['include']);
      hasLints = _flutterLintSets.any(
        (marker) => include.contains(marker.split('/').last),
      );
    } on YamlException {
      hasLints = false;
    }
  }

  int countTests(Directory dir) {
    if (!dir.existsSync()) return 0;
    return dir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('_test.dart'))
        .length;
  }

  final workflows = Directory(_join(root, '.github', 'workflows'));
  final hasWorkflows = workflows.existsSync() &&
      workflows.listSync().whereType<File>().any(
            (f) => f.path.endsWith('.yml') || f.path.endsWith('.yaml'),
          );

  return ProjectFacts(
    isPubspecPresent: true,
    projectName:
        asString(pubspec['name']).isNotEmpty ? asString(pubspec['name']) : name,
    flutterConstraint: flutterConstraint.isEmpty ? null : flutterConstraint,
    dartConstraint: dartConstraint.isEmpty ? null : dartConstraint,
    dependencies: namesOf(pubspec['dependencies']),
    devDependencies: namesOf(pubspec['dev_dependencies']),
    platformDirs: platformDirs,
    hasAnalysisOptions: analysisFile.existsSync(),
    analysisIncludesFlutterLints: hasLints,
    testFileCount: countTests(Directory(_join(root, 'test'))),
    integrationTestFileCount:
        countTests(Directory(_join(root, 'integration_test'))),
    hasGithubWorkflows: hasWorkflows,
    hasL10nConfig: File(_join(root, 'l10n.yaml')).existsSync(),
  );
}

String _join(Directory root, String a, [String? b, String? c]) {
  var p = '${root.path}${Platform.pathSeparator}$a';
  if (b != null) p = '$p${Platform.pathSeparator}$b';
  if (c != null) p = '$p${Platform.pathSeparator}$c';
  return p;
}
