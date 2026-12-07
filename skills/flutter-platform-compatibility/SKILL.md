---
name: flutter-platform-compatibility
description: Verify which Flutter platforms a project's dependencies and native configuration actually support — Android, iOS, web, Windows, macOS, Linux — by checking plugin platform declarations, native configs, and build results. Use before publishing, porting to a new platform, or when a plugin "doesn't work" on one platform.
---

# Flutter Platform Compatibility

## Mission

Replace "should work everywhere" with an evidence table: per platform — declared, configured, built, tested. A shared Dart API is not platform behavior; every claim traces to a plugin declaration or an executed build/test.

## Before editing

Collect the dependency list with versions. Inspect pubspec platform declarations for each relevant plugin (their `pluginClass`/`default_package` platforms). Check each platform folder's native configuration (manifests, entitlements, Xcode settings, desktop runners). No edits in the audit stage.

## Triggers

- Adding/removing a plugin; planning a new-platform port; release compatibility review; "works on Android, crashes on iOS" reports.

## Workflow

1. For each dependency, read its published platform support (pub.dev metadata or package source): note any platform where its API is a stub/unsupported.
2. For each target platform folder, verify presence and minimal native config; report *missing* folders as unknowns (never as "unsupported by app choice").
3. Execute builds where the host allows (Windows host: windows, android, web builds are feasible; ios/macos builds are not — record that fact).
4. For each plugin, name platform-specific behaviors (permissions, background rules) that affect the app and mark which need on-device verification.
5. Produce the compatibility matrix: platform × (builds? passes analysis? plugin support? untested aspects) with four-state results.

## Approval gates

Builds run without approval (read-only side effects only). Do not request approval to *fix* findings here; route fixes to the appropriate skills. Never claim an unrun build "likely passes".

## Deliverable

Dependency-by-platform support table (with versions and evidence source); native-config findings; executed build results with exact commands; on-device verification checklist for what this host cannot prove; explicit unknowns.

## Verification and acceptance criteria

- Every row of the platform matrix is backed by either an executed command or an explicit not-verifiable-here label.
- Plugin platform support claims cite current package metadata, not memory.
- No capability marked "STABLE" in docs contradicts this matrix.

## Known limitations

- Web plugins can be declared-supported yet architecturally incomplete (e.g., no file-system access); citations must include the plugin's own caveat texts.
- Deprecated platform runners may pass local builds and still fail store pipelines; store-readiness checks are separate.
