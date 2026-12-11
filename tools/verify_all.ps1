# Local PowerShell equivalent of .github/workflows/ci.yml and tools/verify_all.sh.
# Runs all quality gates with exact commands and prints a pass/fail summary.
# Usage: pwsh -File tools/verify_all.ps1   (or powershell -ExecutionPolicy Bypass -File tools/verify_all.ps1)

$ErrorActionPreference = 'Continue'

$script:PassCount = 0
$script:FailCount = 0
$script:FailedGates = @()

function Invoke-Gate {
  param(
    [string]$Name,
    [string]$WorkingDir,
    [scriptblock]$Command
  )

  Write-Host "== $Name  (in $WorkingDir)"
  Push-Location $WorkingDir
  try {
    $output = & $Command 2>&1
    $exitCode = $LASTEXITCODE
  } finally {
    Pop-Location
  }

  if ($exitCode -eq 0) {
    Write-Host "   PASSED"
    $script:PassCount++
  } else {
    Write-Host "   FAILED (last output:)"
    $output | Select-Object -Last 15 | ForEach-Object { Write-Host "   $_" }
    $script:FailCount++
    $script:FailedGates += $Name
  }
}

$repoRoot = Split-Path -Parent $PSScriptRoot

Push-Location $repoRoot
try {
  Push-Location "packages/flutter_universal_core"; dart pub get | Out-Null; Pop-Location
  Push-Location "tools/flutter_universal"; dart pub get | Out-Null; Pop-Location
  Push-Location "packages/flutter_universal_testing"; flutter pub get | Out-Null; Pop-Location
  Push-Location "examples/adaptive_form"; flutter pub get | Out-Null; Pop-Location

  Invoke-Gate "core format"     "packages/flutter_universal_core"    { dart format --set-exit-if-changed --output=none . }
  Invoke-Gate "core analyze"    "packages/flutter_universal_core"    { dart analyze }
  Invoke-Gate "core test"       "packages/flutter_universal_core"    { dart test }
  Invoke-Gate "cli format"      "tools/flutter_universal"            { dart format --set-exit-if-changed --output=none . }
  Invoke-Gate "cli analyze"     "tools/flutter_universal"            { dart analyze }
  Invoke-Gate "cli test"        "tools/flutter_universal"            { dart test }
  Invoke-Gate "registry validate" "."                                { dart run tools/flutter_universal/bin/main.dart validate --skills-root skills }
  Invoke-Gate "testing format"  "packages/flutter_universal_testing" { dart format --set-exit-if-changed --output=none . }
  Invoke-Gate "testing analyze" "packages/flutter_universal_testing" { flutter analyze }
  Invoke-Gate "testing test"    "packages/flutter_universal_testing" { flutter test }
  Invoke-Gate "example format"  "examples/adaptive_form"             { dart format --set-exit-if-changed --output=none . }
  Invoke-Gate "example analyze" "examples/adaptive_form"             { flutter analyze }
  Invoke-Gate "example test"    "examples/adaptive_form"             { flutter test }
} finally {
  Pop-Location
}

Write-Host ""
Write-Host "SUMMARY: $script:PassCount passed, $script:FailCount failed"
if ($script:FailCount -gt 0) {
  Write-Host ("Failed gates: " + ($script:FailedGates -join ", "))
  exit 1
}
