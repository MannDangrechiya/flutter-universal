import 'dart:io';

import 'package:flutter_universal_core/flutter_universal_core.dart';

/// A single read-only Dart source file loaded by [SourceScanner].
class ScannedDartFile {
  /// Creates a scanned Dart file record.
  ScannedDartFile({
    required this.relativePath,
    required this.content,
    required this.sanitizedContent,
    required this.isTest,
  }) : _lineStarts = _computeLineStarts(content);

  /// POSIX-style path relative to the audited project root (e.g. `lib/main.dart`).
  final String relativePath;

  /// Raw UTF-8 file content.
  final String content;

  /// Content with Dart comments and string literal bodies replaced by spaces
  /// (preserving newlines), so line numbers match [content] 1:1 without
  /// triggering false positives inside comments or strings.
  final String sanitizedContent;

  /// Whether this file lives under `test/` or `integration_test/`.
  final bool isTest;

  final List<int> _lineStarts;

  /// 1-based line number for a character [offset] in [content].
  int lineAtOffset(int offset) {
    var low = 0;
    var high = _lineStarts.length - 1;
    while (low <= high) {
      final mid = (low + high) >> 1;
      if (_lineStarts[mid] <= offset) {
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }
    return high + 1;
  }

  /// Trimmed single-line excerpt at the 1-based [lineNumber].
  String lineSnippet(int lineNumber, {int maxLength = 100}) {
    if (lineNumber < 1 || lineNumber > _lineStarts.length) return '';
    final start = _lineStarts[lineNumber - 1];
    final end = lineNumber < _lineStarts.length
        ? _lineStarts[lineNumber] - 1
        : content.length;
    var line = content.substring(start, end).trim();
    if (line.length > maxLength) {
      line = '${line.substring(0, maxLength - 3)}...';
    }
    return line;
  }

  static List<int> _computeLineStarts(String text) {
    final starts = <int>[0];
    for (var i = 0; i < text.length; i++) {
      if (text.codeUnitAt(i) == 10 /* \n */) {
        starts.add(i + 1);
      }
    }
    return starts;
  }
}

/// Result of a bounded, read-only source scan.
class SourceScanResult {
  /// Creates a scan result.
  const SourceScanResult({
    required this.libFiles,
    required this.testFiles,
    required this.unknowns,
  });

  /// Dart files under `lib/`.
  final List<ScannedDartFile> libFiles;

  /// Dart files under `test/` and `integration_test/`.
  final List<ScannedDartFile> testFiles;

  /// Files skipped due to size limits, encoding errors, or symlinks.
  final List<UnknownFact> unknowns;
}

/// Read-only, bounded walker for Dart source files in `lib/`, `test/`, and
/// `integration_test/`.
class SourceScanner {
  /// Default per-file byte limit (1 MiB) to avoid stalling on generated files.
  static const int defaultMaxFileBytes = 1024 * 1024;

  static const Set<String> _ignoredDirs = {
    '.dart_tool',
    '.git',
    'build',
    'Pods',
    '.gradle',
    'node_modules',
  };

  /// Scans [projectDir] without following symlinks or reading secret files.
  static SourceScanResult scan(
    Directory projectDir, {
    int maxFileBytes = defaultMaxFileBytes,
  }) {
    final libFiles = <ScannedDartFile>[];
    final testFiles = <ScannedDartFile>[];
    final unknowns = <UnknownFact>[];

    _scanBucket(
      projectDir: projectDir,
      bucketName: 'lib',
      isTest: false,
      maxFileBytes: maxFileBytes,
      outFiles: libFiles,
      outUnknowns: unknowns,
    );
    _scanBucket(
      projectDir: projectDir,
      bucketName: 'test',
      isTest: true,
      maxFileBytes: maxFileBytes,
      outFiles: testFiles,
      outUnknowns: unknowns,
    );
    _scanBucket(
      projectDir: projectDir,
      bucketName: 'integration_test',
      isTest: true,
      maxFileBytes: maxFileBytes,
      outFiles: testFiles,
      outUnknowns: unknowns,
    );

    libFiles.sort((a, b) => a.relativePath.compareTo(b.relativePath));
    testFiles.sort((a, b) => a.relativePath.compareTo(b.relativePath));

    return SourceScanResult(
      libFiles: libFiles,
      testFiles: testFiles,
      unknowns: unknowns,
    );
  }

  static void _scanBucket({
    required Directory projectDir,
    required String bucketName,
    required bool isTest,
    required int maxFileBytes,
    required List<ScannedDartFile> outFiles,
    required List<UnknownFact> outUnknowns,
  }) {
    final sep = Platform.pathSeparator;
    final bucketDir = Directory('${projectDir.path}$sep$bucketName');
    if (!bucketDir.existsSync()) return;
    if (FileSystemEntity.isLinkSync(bucketDir.path)) {
      outUnknowns.add(UnknownFact(
        topic: 'source:$bucketName',
        reason: 'Directory is a symlink and was skipped for safety.',
      ));
      return;
    }

    final basePath = projectDir.path;
    final stack = <Directory>[bucketDir];
    while (stack.isNotEmpty) {
      final current = stack.removeLast();
      List<FileSystemEntity> entries;
      try {
        entries = current.listSync(followLinks: false);
      } on FileSystemException catch (e) {
        outUnknowns.add(UnknownFact(
          topic: 'source:${_relPath(basePath, current.path)}',
          reason: 'Unreadable directory (${e.message}).',
        ));
        continue;
      }

      for (final entity in entries) {
        if (entity is Link) continue;
        final name = _basename(entity.path);
        if (entity is Directory) {
          if (_ignoredDirs.contains(name) || name.startsWith('.')) continue;
          stack.add(entity);
        } else if (entity is File && name.endsWith('.dart')) {
          final rel = _relPath(basePath, entity.path);
          try {
            final len = entity.lengthSync();
            if (len > maxFileBytes) {
              outUnknowns.add(UnknownFact(
                topic: 'source:$rel',
                reason: 'Skipped file exceeding $maxFileBytes bytes ($len B).',
              ));
              continue;
            }
            final content = entity.readAsStringSync();
            outFiles.add(ScannedDartFile(
              relativePath: rel,
              content: content,
              sanitizedContent: stripCommentsAndStrings(content),
              isTest: isTest,
            ));
          } on FileSystemException catch (e) {
            outUnknowns.add(UnknownFact(
              topic: 'source:$rel',
              reason: 'Unreadable file (${e.message}).',
            ));
          } on FormatException {
            outUnknowns.add(UnknownFact(
              topic: 'source:$rel',
              reason: 'Non-UTF-8 Dart file skipped.',
            ));
          }
        }
      }
    }
  }

  static String _basename(String path) {
    final normalized = path.replaceAll('\\', '/');
    final idx = normalized.lastIndexOf('/');
    return idx == -1 ? normalized : normalized.substring(idx + 1);
  }

  static String _relPath(String root, String full) {
    final normRoot =
        root.replaceAll('\\', '/').replaceFirst(RegExp(r'/+$'), '');
    final normFull = full.replaceAll('\\', '/');
    if (normFull.startsWith('$normRoot/')) {
      return normFull.substring(normRoot.length + 1);
    }
    return normFull;
  }

  /// Replaces Dart comments (`//`, `/* */` including nested) and string literal
  /// contents with spaces while preserving `\n` so character offsets and line
  /// numbers remain identical to [source].
  static String stripCommentsAndStrings(String source) {
    final out = StringBuffer();
    final n = source.length;
    var i = 0;

    while (i < n) {
      final c = source.codeUnitAt(i);

      // Line comment //
      if (c == 47 /* / */ && i + 1 < n && source.codeUnitAt(i + 1) == 47) {
        out.write('  ');
        i += 2;
        while (i < n && source.codeUnitAt(i) != 10) {
          out.write(' ');
          i++;
        }
        continue;
      }

      // Block comment /* ... */ (Dart supports nesting)
      if (c == 47 /* / */ && i + 1 < n && source.codeUnitAt(i + 1) == 42) {
        out.write('  ');
        i += 2;
        var depth = 1;
        while (i < n && depth > 0) {
          final ch = source.codeUnitAt(i);
          if (ch == 47 && i + 1 < n && source.codeUnitAt(i + 1) == 42) {
            out.write('  ');
            i += 2;
            depth++;
          } else if (ch == 42 && i + 1 < n && source.codeUnitAt(i + 1) == 47) {
            out.write('  ');
            i += 2;
            depth--;
          } else {
            out.write(ch == 10 ? '\n' : ' ');
            i++;
          }
        }
        continue;
      }

      // Raw strings r'...' or r"..." or triple-quoted
      if (c == 114 /* r */ &&
          i + 1 < n &&
          (source.codeUnitAt(i + 1) == 39 || source.codeUnitAt(i + 1) == 34)) {
        final q = source.codeUnitAt(i + 1);
        final triple = i + 3 < n &&
            source.codeUnitAt(i + 2) == q &&
            source.codeUnitAt(i + 3) == q;
        out.write(triple ? '    ' : '  ');
        i += triple ? 4 : 2;
        i = _consumeStringBody(source, i, q,
            triple: triple, raw: true, out: out);
        continue;
      }

      // Normal strings '...' or "..." or triple-quoted
      if (c == 39 /* ' */ || c == 34 /* " */) {
        final triple = i + 2 < n &&
            source.codeUnitAt(i + 1) == c &&
            source.codeUnitAt(i + 2) == c;
        out.write(triple ? '   ' : ' ');
        i += triple ? 3 : 1;
        i = _consumeStringBody(source, i, c,
            triple: triple, raw: false, out: out);
        continue;
      }

      out.writeCharCode(c);
      i++;
    }

    return out.toString();
  }

  static int _consumeStringBody(
    String source,
    int start,
    int quote, {
    required bool triple,
    required bool raw,
    required StringBuffer out,
  }) {
    final n = source.length;
    var i = start;
    while (i < n) {
      final ch = source.codeUnitAt(i);
      if (!raw && ch == 92 /* \ */ && i + 1 < n) {
        out.write(' ');
        out.write(source.codeUnitAt(i + 1) == 10 ? '\n' : ' ');
        i += 2;
        continue;
      }
      if (ch == quote) {
        if (!triple) {
          out.write(' ');
          return i + 1;
        }
        if (i + 2 < n &&
            source.codeUnitAt(i + 1) == quote &&
            source.codeUnitAt(i + 2) == quote) {
          out.write('   ');
          return i + 3;
        }
      }
      out.write(ch == 10 ? '\n' : ' ');
      i++;
    }
    return i;
  }
}
