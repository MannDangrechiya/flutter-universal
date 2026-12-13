#!/usr/bin/env bash
# Local equivalent of .github/workflows/ci.yml.
# Runs ALL quality gates with exact commands; prints a pass/fail summary.
# Usage: bash tools/verify_all.sh   (from the repository root)
set -u

pass=0; fail=0
FAILS=""

run_dir() { # name dir command...
  local name="$1"; local dir="$2"; shift 2
  echo "== $name  (in $dir)"
  echo "   cmd: $*"
  if (cd "$dir" && "$@") > /tmp/fu_gate_out.txt 2>&1; then
    echo "   PASSED"
    pass=$((pass+1))
  else
    echo "   FAILED (last output:)"
    tail -15 /tmp/fu_gate_out.txt
    fail=$((fail+1)); FAILS="$FAILS $name"
  fi
}

run_root() { # name command...  (run from repo root)
  local name="$1"; shift
  echo "== $name  (repo root)"
  echo "   cmd: $*"
  if "$@" > /tmp/fu_gate_out.txt 2>&1; then
    echo "   PASSED"
    pass=$((pass+1))
  else
    echo "   FAILED (last output:)"
    tail -15 /tmp/fu_gate_out.txt
    fail=$((fail+1)); FAILS="$FAILS $name"
  fi
}

(cd packages/flutter_universal_core && dart pub get >/dev/null 2>&1)
(cd tools/flutter_universal && dart pub get >/dev/null 2>&1)
(cd packages/flutter_universal_testing && flutter pub get >/dev/null 2>&1)
(cd packages/dart_core_toolkit && dart pub get >/dev/null 2>&1)
(cd packages/dart_api_response_kit && dart pub get >/dev/null 2>&1)
(cd packages/flutter_glass_ui && flutter pub get >/dev/null 2>&1)
(cd packages/flutter_book_viewer && flutter pub get >/dev/null 2>&1)

run_dir "core format" packages/flutter_universal_core dart format --set-exit-if-changed --output=none .
run_dir "core analyze" packages/flutter_universal_core dart analyze
run_dir "core test" packages/flutter_universal_core dart test
run_dir "cli format" tools/flutter_universal dart format --set-exit-if-changed --output=none .
run_dir "cli analyze" tools/flutter_universal dart analyze
run_dir "cli test" tools/flutter_universal dart test
run_root "registry validate" dart run tools/flutter_universal/bin/main.dart validate
run_dir "testing analyze" packages/flutter_universal_testing flutter analyze
run_dir "testing test" packages/flutter_universal_testing flutter test

# Ecosystem packages (Phase 22 consolidation)
run_dir "core-toolkit analyze" packages/dart_core_toolkit dart analyze
run_dir "core-toolkit test" packages/dart_core_toolkit dart test
run_dir "api-kit analyze" packages/dart_api_response_kit dart analyze
run_dir "api-kit test" packages/dart_api_response_kit dart test
run_dir "glass-ui analyze" packages/flutter_glass_ui flutter analyze
run_dir "glass-ui test" packages/flutter_glass_ui flutter test
run_dir "book-viewer analyze" packages/flutter_book_viewer flutter analyze
run_dir "book-viewer test" packages/flutter_book_viewer flutter test

echo
echo "SUMMARY: $pass passed, $fail failed"
if [ "$fail" -gt 0 ]; then
  echo "Failed gates:$FAILS"
  exit 1
fi
