import 'dart:io';

import 'doctor.dart';
import 'project_facts.dart';
import 'rules/widget_call_matcher.dart';
import 'source_scanner.dart';

/// A single reviewable file modification or creation produced by [FixEngine].
class PlannedPatch {
  /// Creates a planned patch.
  const PlannedPatch({
    required this.ruleId,
    required this.relativePath,
    required this.description,
    required this.beforeContent,
    required this.afterContent,
    this.isNewFile = false,
  });

  /// Rule that motivated this patch (e.g. `FU-FORM-002`).
  final String ruleId;

  /// POSIX-style path relative to the target project root.
  final String relativePath;

  /// Human-readable summary of the change.
  final String description;

  /// Original file content (`''` when [isNewFile] is true).
  final String beforeContent;

  /// Proposed file content.
  final String afterContent;

  /// Whether this patch creates a brand-new file.
  final bool isNewFile;

  /// Renders a compact unified-style diff for review before applying.
  String renderDiff() {
    final buf = StringBuffer()
      ..writeln('--- ${isNewFile ? '/dev/null' : 'a/$relativePath'}')
      ..writeln('+++ b/$relativePath')
      ..writeln('@@ [$ruleId] $description @@');

    final oldLines =
        beforeContent.isEmpty ? const <String>[] : beforeContent.split('\n');
    final newLines = afterContent.split('\n');

    final maxLines =
        oldLines.length > newLines.length ? oldLines.length : newLines.length;
    for (var i = 0; i < maxLines; i++) {
      final oldLine = i < oldLines.length ? oldLines[i] : null;
      final newLine = i < newLines.length ? newLines[i] : null;
      if (oldLine == newLine) {
        continue;
      }
      if (oldLine != null) buf.writeln('- $oldLine');
      if (newLine != null) buf.writeln('+ $newLine');
    }
    return buf.toString();
  }
}

/// Result of running [FixEngine.applyPatches].
class FixApplyResult {
  /// Creates an apply result.
  const FixApplyResult({
    required this.appliedPaths,
    required this.backupDir,
  });

  /// Relative paths of files written.
  final List<String> appliedPaths;

  /// Path to `.flutter_universal_backup`, or null when backup was disabled.
  final String? backupDir;
}

/// Guided migration & safe patch engine.
///
/// Generates reviewable [PlannedPatch]es without modifying files unless
/// [applyPatches] is explicitly called.
class FixEngine {
  static const String backupFolderName = '.flutter_universal_backup';

  /// Plans deterministic patches for [projectDir], optionally filtered to
  /// [ruleIds].
  static List<PlannedPatch> plan(
    Directory projectDir, {
    Set<String>? ruleIds,
  }) {
    final report = DoctorRunner.run(
      projectDir,
      env: const DoctorEnvironment(skipped: true),
    );
    final facts = inspectProject(projectDir);
    if (!facts.isPubspecPresent || facts.unparsedReason != null) {
      return const [];
    }

    final scan = SourceScanner.scan(projectDir);
    final patches = <PlannedPatch>[];
    final activeRules = ruleIds ?? const <String>{};
    bool allows(String id) => activeRules.isEmpty || activeRules.contains(id);

    // Source-level safe patches
    for (final file in scan.libFiles) {
      var updated = file.content;
      final appliedRules = <String>[];

      if (allows('FU-FORM-002')) {
        final next = _patchAlertDialogScrollable(updated);
        if (next != updated) {
          updated = next;
          appliedRules.add('FU-FORM-002');
        }
      }

      if (allows('FU-A11Y-001')) {
        final next = _patchIconButtonTooltip(updated);
        if (next != updated) {
          updated = next;
          appliedRules.add('FU-A11Y-001');
        }
      }

      if (updated != file.content) {
        patches.add(PlannedPatch(
          ruleId: appliedRules.join(','),
          relativePath: file.relativePath,
          description: 'Apply safe static fixes (${appliedRules.join(', ')})',
          beforeContent: file.content,
          afterContent: updated,
        ));
      }
    }

    // Scaffold multi-viewport test when FU-TEST-001 or FU-TEST-002 is present
    final needsViewportTest = report.findings.any(
      (f) => f.ruleId == 'FU-TEST-001' || f.ruleId == 'FU-TEST-002',
    );
    if (needsViewportTest && (allows('FU-TEST-002') || allows('FU-TEST-001'))) {
      const relPath = 'test/flutter_universal_viewport_test.dart';
      final target =
          File('${projectDir.path}${Platform.pathSeparator}$relPath');
      if (!target.existsSync()) {
        patches.add(PlannedPatch(
          ruleId: 'FU-TEST-002',
          relativePath: relPath,
          description:
              'Scaffold multi-viewport & text-scale widget test template',
          beforeContent: '',
          afterContent: _viewportTestTemplate(facts.projectName),
          isNewFile: true,
        ));
      }
    }

    // Scaffold CI workflow when missing
    final needsCi = report.findings.any(
      (f) => f.evidenceLocation == 'facts.ci',
    );
    if (needsCi && allows('FU-ENV-003')) {
      const relPath = '.github/workflows/flutter_universal_ci.yml';
      final target =
          File('${projectDir.path}${Platform.pathSeparator}$relPath');
      if (!target.existsSync()) {
        patches.add(const PlannedPatch(
          ruleId: 'FU-ENV-003',
          relativePath: relPath,
          description: 'Scaffold read-only analyze & test GitHub Actions CI',
          beforeContent: '',
          afterContent: _ciWorkflowTemplate,
          isNewFile: true,
        ));
      }
    }

    return patches;
  }

  /// Applies [patches] to [projectDir], saving backups unless [backup] is false.
  static FixApplyResult applyPatches(
    Directory projectDir,
    List<PlannedPatch> patches, {
    bool backup = true,
  }) {
    final sep = Platform.pathSeparator;
    final backupRoot = Directory('${projectDir.path}$sep$backupFolderName');
    final createdFiles = <String>[];
    final applied = <String>[];

    if (backup && patches.isNotEmpty) {
      backupRoot.createSync(recursive: true);
    }

    for (final patch in patches) {
      final target = File('${projectDir.path}$sep${patch.relativePath}');
      if (backup) {
        if (patch.isNewFile) {
          createdFiles.add(patch.relativePath);
        } else if (target.existsSync()) {
          final backupFile =
              File('${backupRoot.path}$sep${patch.relativePath}');
          backupFile.parent.createSync(recursive: true);
          backupFile.writeAsStringSync(patch.beforeContent);
        }
      }
      target.parent.createSync(recursive: true);
      target.writeAsStringSync(patch.afterContent);
      applied.add(patch.relativePath);
    }

    if (backup && createdFiles.isNotEmpty) {
      File('${backupRoot.path}${sep}created_files.txt')
          .writeAsStringSync('${createdFiles.join('\n')}\n');
    }

    return FixApplyResult(
      appliedPaths: applied,
      backupDir: backup && patches.isNotEmpty ? backupRoot.path : null,
    );
  }

  /// Reverts the most recent backed-up [applyPatches] run in [projectDir].
  static List<String> revert(Directory projectDir) {
    final sep = Platform.pathSeparator;
    final backupRoot = Directory('${projectDir.path}$sep$backupFolderName');
    if (!backupRoot.existsSync()) return const [];

    final reverted = <String>[];
    final createdMarker = File('${backupRoot.path}${sep}created_files.txt');
    if (createdMarker.existsSync()) {
      for (final line in createdMarker.readAsLinesSync()) {
        final rel = line.trim();
        if (rel.isEmpty) continue;
        final created = File('${projectDir.path}$sep$rel');
        if (created.existsSync()) {
          created.deleteSync();
          reverted.add(rel);
        }
      }
      createdMarker.deleteSync();
    }

    for (final entity in backupRoot.listSync(recursive: true)) {
      if (entity is! File) continue;
      final normBackup = backupRoot.path.replaceAll('\\', '/');
      final normFile = entity.path.replaceAll('\\', '/');
      if (!normFile.startsWith('$normBackup/')) continue;
      final rel = normFile.substring(normBackup.length + 1);
      final target = File('${projectDir.path}$sep$rel');
      target.parent.createSync(recursive: true);
      target.writeAsStringSync(entity.readAsStringSync());
      reverted.add(rel);
    }

    backupRoot.deleteSync(recursive: true);
    return reverted;
  }

  static String _patchAlertDialogScrollable(String source) {
    final sanitized = SourceScanner.stripCommentsAndStrings(source);
    final calls = findWidgetCalls(sanitized, const {'AlertDialog'});
    final scrollablePattern = RegExp(r'\bscrollable\s*:');
    final insertions = <int>[];

    for (final call in calls) {
      if (call.argsText.contains('Column(') &&
          !call.argsText.contains('SingleChildScrollView') &&
          !call.argsText.contains('ListView') &&
          !scrollablePattern.hasMatch(call.argsText)) {
        final openParen = source.indexOf('(', call.startOffset);
        if (openParen != -1) insertions.add(openParen + 1);
      }
    }

    return _insertAtOffsets(source, insertions, 'scrollable: true, ');
  }

  static String _patchIconButtonTooltip(String source) {
    final sanitized = SourceScanner.stripCommentsAndStrings(source);
    final calls = findWidgetCalls(sanitized, const {'IconButton'});
    final tooltipPattern = RegExp(r'\btooltip\s*:');
    final insertions = <int>[];

    for (final call in calls) {
      if (!tooltipPattern.hasMatch(call.argsText)) {
        final openParen = source.indexOf('(', call.startOffset);
        if (openParen != -1) insertions.add(openParen + 1);
      }
    }

    return _insertAtOffsets(source, insertions, "tooltip: 'Action', ");
  }

  static String _insertAtOffsets(
    String source,
    List<int> offsets,
    String insertion,
  ) {
    if (offsets.isEmpty) return source;
    final sorted = [...offsets]..sort((a, b) => b.compareTo(a));
    var out = source;
    for (final offset in sorted) {
      out = out.substring(0, offset) + insertion + out.substring(offset);
    }
    return out;
  }

  static String _viewportTestTemplate(String projectName) => '''
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Generated by `flutter_universal fix` (FU-TEST-002).
/// Customize [buildSubject] to mount your app or screen under test.
void main() {
  const viewports = <String, Size>{
    'compact_phone': Size(320, 568),
    'standard_phone': Size(390, 844),
    'tablet_portrait': Size(768, 1024),
    'phone_landscape': Size(844, 390),
  };

  for (final entry in viewports.entries) {
    testWidgets('$projectName renders without overflow on \${entry.key}',
        (tester) async {
      tester.view.physicalSize = entry.value;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(child: Text('Replace with target widget')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('$projectName handles large text scaling (1.6x)',
      (tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(1.6)),
        child: MaterialApp(
          home: Scaffold(
            body: Center(child: Text('Replace with target widget')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
''';

  static const String _ciWorkflowTemplate = '''
name: Flutter Universal CI

on:
  push:
    branches: [main]
  pull_request:

jobs:
  verify:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          channel: stable
      - run: flutter pub get
      - run: flutter analyze
      - run: flutter test
''';
}
