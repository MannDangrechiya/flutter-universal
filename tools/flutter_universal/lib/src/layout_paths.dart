import 'dart:io';

/// Resolves repository-relative locations without depending on the current
/// directory.
///
/// Layout convention of this repository:
///
/// ```
/// <repoRoot>/tools/<package>/bin/main.dart    (scriptPath)
/// ```
///
/// Counting from the file's directory (`bin/`), upward:
/// `bin` → package → `tools` → repo root.
class LayoutPaths {
  /// Package root: the directory that owns `bin/`.
  static Directory packageRootOf(String scriptPath) =>
      File(scriptPath).parent.parent;

  /// Repository root: the parent of the `tools` directory.
  static Directory repoRootOf(String scriptPath) =>
      File(scriptPath).parent.parent.parent.parent;
}
