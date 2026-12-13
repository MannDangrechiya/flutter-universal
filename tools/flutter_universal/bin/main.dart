import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';

import 'package:flutter_universal/flutter_universal.dart';
import 'package:flutter_universal_core/flutter_universal_core.dart';

/// The `flutter-universal` CLI. Strictly read-only: no command edits a
/// user's project; the only supported write is an explicitly requested
/// `--out` file path (for JSON report output).
Future<void> main(List<String> arguments) async {
  final parser = _buildParser();
  try {
    final results = parser.parse(arguments);
    if (results['help'] as bool) {
      stdout.writeln(parser.usage);
      return;
    }
    final command = results.rest.isEmpty ? null : results.rest.first;
    if (!const {
      'doctor',
      'fix',
      'inspect',
      'audit',
      'report',
      'skills',
      'validate',
    }.contains(command)) {
      stderr.writeln('unknown command: ${command ?? '(none)'}');
      stderr.writeln(parser.usage);
      exit(64);
    }

    switch (command) {
      case 'doctor':
        exitCode = await _doctor(results, _projectDir(results));
        break;
      case 'fix':
        exitCode = await _fix(results, _projectDir(results));
        break;
      case 'inspect':
        exitCode = _inspect(results, _projectDir(results));
        break;
      case 'audit':
      case 'report':
        if (command == 'audit' && results['workspace'] as bool) {
          exitCode = _workspaceAudit(_projectDir(results));
        } else {
          exitCode = await _auditOrReport(
            results,
            _projectDir(results),
            json: command == 'report',
          );
        }
        break;
      case 'skills':
        exitCode = _skills(results);
        break;
      case 'validate':
        exitCode = _validate(results);
        break;
    }
  } on ArgParserException catch (e) {
    stderr.writeln(e.message);
    stderr.writeln(_buildParser().usage);
    exit(64);
  } on CliInputError catch (e) {
    stderr.writeln(e.message);
    exit(64);
  } on FileSystemException catch (e) {
    stderr.writeln('file system error: ${e.message} (${e.path})');
    exit(66);
  }
}

ArgParser _buildParser() => ArgParser()
  ..addFlag('help', abbr: 'h', negatable: false, help: 'Show this help.')
  ..addOption(
    'project',
    abbr: 'p',
    help: 'Project directory for inspect/audit/report (default: current).',
  )
  ..addFlag(
    'workspace',
    negatable: false,
    help: 'With audit: walk -p recursively, audit every package found, and '
        'print one aggregate report (monorepo support).',
  )
  ..addOption(
    'format',
    allowed: const ['text', 'json'],
    defaultsTo: 'text',
    help: 'Output format for inspect/audit (default: text).',
  )
  ..addOption(
    'out',
    help: "Write the JSON report to this file — the CLI's only write path.",
  )
  ..addOption(
    'category',
    allowed: const ['all', 'env', 'responsive', 'a11y', 'forms', 'testing'],
    defaultsTo: 'all',
    help: 'Filter doctor findings by category (default: all).',
  )
  ..addFlag(
    'no-env',
    negatable: false,
    help: 'With doctor: skip flutter/dart --version subprocess probes.',
  )
  ..addMultiOption(
    'rule',
    help: 'With fix: restrict patches to specific rule IDs (e.g. FU-FORM-002).',
  )
  ..addFlag(
    'apply',
    negatable: false,
    help:
        'With fix: apply planned patches (default is read-only diff preview).',
  )
  ..addFlag(
    'no-backup',
    negatable: false,
    help: 'With fix --apply: skip creating .flutter_universal_backup.',
  )
  ..addFlag(
    'revert',
    negatable: false,
    help: 'With fix: restore files from .flutter_universal_backup.',
  )
  ..addFlag(
    'verify',
    negatable: false,
    help: 'With fix --apply: run dart format, dart analyze, and tests.',
  )
  ..addOption(
    'root',
    help: 'Skills root directory for skills (default: repo ../../skills).',
  )
  ..addOption('show', help: 'Print one skill by name (skills command).')
  ..addOption(
    'registry',
    help: 'Path to capabilities.yaml (validate command).',
  )
  ..addOption(
    'skills-root',
    help: 'Skills root to also validate (validate command).',
  );

Future<int> _doctor(ArgResults results, Directory dir) async {
  final skipEnv = results['no-env'] as bool;
  DoctorEnvironment env;
  if (skipEnv) {
    env = const DoctorEnvironment(skipped: true);
  } else {
    final flutter = await _run(['flutter', '--version', '--machine']);
    final dart = await _run(['dart', '--version']);
    String? flutterSummary;
    if (flutter != null) {
      final v = _jsonField(flutter, 'frameworkVersion') ?? '(unparsable)';
      final dartSdk = _jsonField(flutter, 'dartSdkVersion') ?? '(unknown)';
      final channel = _jsonField(flutter, 'channel') ?? '(unknown)';
      flutterSummary = '$v (channel $channel, dart $dartSdk)';
    }
    final dartSummary =
        dart == null ? null : (dart.trim().split('\n').last).trim();
    env = DoctorEnvironment(
      flutterSummary: flutterSummary,
      dartSummary: dartSummary,
    );
  }

  final category = DoctorCategory.parse(results['category'] as String);
  final report = DoctorRunner.run(dir, category: category, env: env);
  final wantJson =
      results['format'] == 'json' || (results['out'] as String?) != null;

  if (wantJson) {
    final encoded = const JsonEncoder.withIndent('  ').convert(report.toJson());
    final out = results['out'] as String?;
    if (out != null) {
      File(out).writeAsStringSync('$encoded\n');
      stderr.writeln('report written to $out (the only file the CLI wrote)');
    } else {
      stdout.writeln(encoded);
    }
  } else {
    stdout.write(renderDoctorText(report, env: env));
  }
  return 0;
}

Future<int> _fix(ArgResults results, Directory dir) async {
  if (results['revert'] as bool) {
    final reverted = FixEngine.revert(dir);
    if (reverted.isEmpty) {
      stdout.writeln('No .flutter_universal_backup found to revert.');
      return 0;
    }
    stdout.writeln('Reverted ${reverted.length} file(s):');
    for (final path in reverted) {
      stdout.writeln('  - $path');
    }
    return 0;
  }

  final rawRules = results['rule'] as List<String>;
  final ruleIds = rawRules.isEmpty ? null : rawRules.toSet();
  final patches = FixEngine.plan(dir, ruleIds: ruleIds);

  if (patches.isEmpty) {
    stdout.writeln('No automatic patches planned for ${dir.path}.');
    return 0;
  }

  final apply = results['apply'] as bool;
  if (!apply) {
    stdout.writeln(
      'Flutter Universal fix preview (${patches.length} patch(es), dry-run):',
    );
    for (final p in patches) {
      stdout.writeln();
      stdout.write(p.renderDiff());
    }
    stdout
      ..writeln()
      ..writeln('No files were modified. Pass --apply to write these patches.');
    return 0;
  }

  final backup = !(results['no-backup'] as bool);
  final applied = FixEngine.applyPatches(dir, patches, backup: backup);
  stdout.writeln('Applied ${applied.appliedPaths.length} patch(es):');
  for (final path in applied.appliedPaths) {
    stdout.writeln('  - $path');
  }
  if (applied.backupDir != null) {
    stdout.writeln(
      'Backup saved in ${applied.backupDir} (run `fix --revert` to undo).',
    );
  }

  if (results['verify'] as bool) {
    final ok = await _runPostFixVerification(dir);
    if (!ok) return 1;
  }
  return 0;
}

Future<bool> _runPostFixVerification(Directory dir) async {
  final facts = inspectProject(dir);
  final isFlutter = facts.dependencies.contains('flutter');
  final steps = <List<String>>[
    ['dart', 'format', '--output=none', '--set-exit-if-changed', '.'],
    [isFlutter ? 'flutter' : 'dart', 'analyze'],
    if (facts.testFileCount > 0) [isFlutter ? 'flutter' : 'dart', 'test'],
  ];

  for (final cmd in steps) {
    stdout.writeln('Running verification: ${cmd.join(' ')}');
    final result = await Process.run(
      cmd.first,
      cmd.sublist(1),
      workingDirectory: dir.path,
      runInShell: true,
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
    );
    if (result.exitCode != 0) {
      stderr
        ..writeln('Verification failed: ${cmd.join(' ')}')
        ..writeln(result.stdout)
        ..writeln(result.stderr);
      return false;
    }
  }
  stdout.writeln('Post-fix verification passed.');
  return true;
}

/// Runs a subprocess and returns stdout, or null when unavailable/failed.
/// Exported for testability through the library barrel.
Future<String?> runVersionCommand(List<String> command) async {
  try {
    final result = await Process.run(
      command.first,
      command.sublist(1),
      runInShell: true,
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
    );
    if (result.exitCode != 0) return null;
    return result.stdout as String;
  } on ProcessException {
    return null;
  }
}

Future<String?> _run(List<String> command) => runVersionCommand(command);

String? _jsonField(String text, String field) {
  final start = text.indexOf('{');
  if (start < 0) return null;
  try {
    final json = jsonDecode(text.substring(start)) as Map<String, dynamic>;
    return json[field]?.toString();
  } on FormatException {
    return null;
  }
}

int _inspect(ArgResults results, Directory dir) {
  final facts = inspectProject(dir);
  if (results['format'] == 'json') {
    stdout.writeln(
      const JsonEncoder.withIndent('  ').convert(facts.toJson()),
    );
    return 0;
  }
  if (!facts.isPubspecPresent) {
    stdout.writeln(
      'No pubspec.yaml in ${dir.path}'
      '${facts.unparsedReason == null ? "" : " (${facts.unparsedReason})"}',
    );
    return 66;
  }
  stdout
    ..writeln('Project: ${facts.projectName}')
    ..writeln(
      'SDK constraints: dart=${facts.dartConstraint ?? 'unknown'}, '
      'flutter=${facts.flutterConstraint ?? 'unknown'}',
    )
    ..writeln(
      'platform folders: '
      '${facts.platformDirs.isEmpty ? "(none)" : facts.platformDirs.join(", ")}',
    )
    ..writeln(
      'analysis_options: '
      '${facts.hasAnalysisOptions ? "present" : "missing"}'
      '${facts.hasAnalysisOptions && facts.analysisIncludesFlutterLints ? " (flutter lint set included)" : ""}',
    )
    ..writeln(
      'tests: ${facts.testFileCount} unit/widget, '
      '${facts.integrationTestFileCount} integration',
    )
    ..writeln('CI workflows: ${facts.hasGithubWorkflows ? "yes" : "no"}')
    ..writeln('l10n config: ${facts.hasL10nConfig ? "yes" : "no"}');
  return 0;
}

Future<int> _auditOrReport(
  ArgResults results,
  Directory dir, {
  required bool json,
}) async {
  final facts = inspectProject(dir);

  final unknowns = <UnknownFact>[
    if (facts.unparsedReason != null)
      UnknownFact(topic: 'pubspec', reason: facts.unparsedReason!),
    if (facts.dartConstraint == null)
      const UnknownFact(
        topic: 'Dart SDK constraint',
        reason: 'not declared in pubspec',
      ),
    const UnknownFact(
      topic: 'test pass/fail status',
      reason: 'the CLI never executes project test suites',
    ),
  ];

  final findings = AuditEngine().audit(facts);
  final report = buildAuditReport(
    facts: facts,
    findings: findings,
    unknowns: unknowns,
    evidence: [
      Evidence.passed(
        check: 'inspectProject',
        command: 'flutter-universal inspect --project ${dir.path}',
        outputExcerpt: '${facts.dependencies.length} dependencies parsed',
      ),
    ],
  );

  if (json || (results['out'] as String?) != null) {
    final encoded = const JsonEncoder.withIndent('  ').convert(report.toJson());
    final out = results['out'] as String?;
    if (out != null) {
      File(out).writeAsStringSync('$encoded\n');
      stderr.writeln('report written to $out (the only file the CLI wrote)');
    } else {
      stdout.writeln(encoded);
    }
  } else {
    stdout.write(renderReportText(report));
  }
  return findings.any((f) => f.severity == Severity.blocker) ? 1 : 0;
}

int _skills(ArgResults results) {
  final entries = SkillsCatalog.list(_skillsRoot(results));
  final show = results['show'] as String?;
  if (show != null) {
    final matches =
        entries.where((s) => s.name == show || s.path.endsWith(show)).toList();
    if (matches.isEmpty) {
      stderr.writeln('no skill matching "$show"');
      return 66;
    }
    for (final s in matches) {
      stdout
        ..writeln('name: ${s.name}')
        ..writeln('path: ${s.path}')
        ..writeln('description: ${s.description}');
    }
    return 0;
  }
  stdout.writeln('Skills (${entries.length}):');
  for (final s in entries) {
    stdout
      ..writeln('- ${s.name}: ${s.description}')
      ..writeln('  path: ${s.path}');
  }
  return 0;
}

int _validate(ArgResults results) {
  final registryFile = _resolveRegistry(results['registry'] as String?);
  final issues = RegistryValidator.validate(registryFile);
  if (issues.isNotEmpty) {
    for (final issue in issues) {
      stderr.writeln(issue.toString());
    }
    return 1;
  }
  stdout.writeln('registry OK: ${registryFile.path}');
  final skillsRoot = results['skills-root'] as String?;
  if (skillsRoot != null) {
    final entries = SkillsCatalog.list(Directory(skillsRoot));
    stdout.writeln('skills OK: ${entries.length} skills enumerated');
  }
  return 0;
}

File _resolveRegistry(String? explicit) {
  if (explicit != null) {
    final f = File(explicit);
    if (!f.existsSync()) {
      throw CliInputError('registry file not found: $explicit');
    }
    return f;
  }
  final repoRoot = LayoutPaths.repoRootOf(Platform.script.toFilePath());
  final f = File(
    '${repoRoot.path}${Platform.pathSeparator}registry'
    '${Platform.pathSeparator}capabilities.yaml',
  );
  if (f.existsSync()) return f;
  throw const CliInputError(
    'registry/capabilities.yaml not found (use --registry to specify it)',
  );
}

Directory _skillsRoot(ArgResults results) {
  final explicit = results['root'] as String?;
  if (explicit != null) {
    final d = Directory(explicit);
    if (!d.existsSync()) {
      throw CliInputError('skills root not found: $explicit');
    }
    return d;
  }
  final repoSkills = Directory(
    '${LayoutPaths.repoRootOf(Platform.script.toFilePath()).path}'
    '${Platform.pathSeparator}skills',
  );
  if (repoSkills.existsSync()) return repoSkills;
  throw const CliInputError(
    'skills directory not found (use --root to specify it)',
  );
}

Directory _projectDir(ArgResults results) {
  final path = results['project'] as String?;
  final dir = Directory(path ?? Directory.current.path);
  if (!dir.existsSync()) {
    throw CliInputError('project directory not found: ${dir.path}');
  }
  return dir;
}

/// CLI misuse errors (exit code 64).
class CliInputError implements Exception {
  const CliInputError(this.message);
  final String message;
}

/// Walks [root] for nested pubspec.yaml files (monorepo support), audits each
/// package, and prints one aggregate summary. Read-only; runs no test suites.
int _workspaceAudit(Directory root) {
  final excluded = {'build', '.dart_tool', '.git', '.idea', 'node_modules'};
  final pubspecs = <File>[];
  void walk(Directory dir, int depth) {
    if (depth > 6) return;
    for (final entity in dir.listSync(followLinks: false)) {
      final name = entity.path.split(Platform.pathSeparator).last;
      if (entity is Directory) {
        if (excluded.contains(name) || name.startsWith('.')) continue;
        walk(entity, depth + 1);
      } else if (entity is File && name == 'pubspec.yaml') {
        pubspecs.add(entity);
      }
    }
  }

  walk(root, 0);
  if (pubspecs.isEmpty) {
    stderr.writeln('workspace audit: no pubspec.yaml found under ${root.path}');
    return 66;
  }
  pubspecs.sort((a, b) => a.path.compareTo(b.path));

  stdout.writeln(
      'Flutter Universal workspace audit — ${pubspecs.length} package(s)');
  stdout.writeln('=' * 74);
  stdout.writeln();
  stdout.writeln(
      '${'PACKAGE'.padRight(30)}${'FINDINGS'.padRight(10)}${'WORST'.padRight(9)}TOP RECOMMENDATION');
  var blockers = 0;
  for (final file in pubspecs) {
    final dir = file.parent;
    final facts = inspectProject(dir);
    final name = facts.projectName;
    final findings = AuditEngine().audit(facts);
    final worst = findings.isEmpty
        ? 'clean'
        : Severity.values
            .firstWhere((s) => findings.any((f) => f.severity == s))
            .name;
    if (worst == 'blocker') blockers++;
    final top = findings.isEmpty
        ? '-'
        : (findings.first.recommendation ?? findings.first.title)
            .replaceAll('\n', ' ');
    stdout.writeln(
        '${name.padRight(30)}${findings.length.toString().padRight(10)}${worst.padRight(9)}$top');
  }
  stdout.writeln();
  stdout.writeln(
      'legend: worst = highest severity present (blocker > major > minor > info);');
  stdout.writeln('the CLI never executes test suites — run them per package.');
  return blockers > 0 ? 1 : 0;
}
