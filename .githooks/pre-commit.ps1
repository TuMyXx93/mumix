# Pre-commit hook for Numix (Windows PowerShell 5.1 & PowerShell 7+)
# Location: .githooks/pre-commit.ps1

$ErrorActionPreference = "Stop"

Write-Host "Running pre-commit checks for Numix..."

# Block direct commits to main
$branch = (& git rev-parse --abbrev-ref HEAD 2>$null)
if ($LASTEXITCODE -eq 0 -and $null -ne $branch) {
    $branch = $branch.Trim()
    if ($branch -eq "main") {
        Write-Host "ERROR: Direct commits to 'main' are blocked. Use a feature/fix/chore branch or 'dev'."
        exit 1
    }
}

# Check Dart formatting
Write-Host "Checking Dart formatting..."
dart format --output=none --set-exit-if-changed lib test integration_test
if ($LASTEXITCODE -ne 0) {
    Write-Host "Formatting check failed. Run 'dart format lib test integration_test' before committing."
    exit 1
}

# Run Flutter analyze
Write-Host "Running Flutter static analysis..."
flutter analyze --no-pub --fatal-infos --fatal-warnings
if ($LASTEXITCODE -ne 0) {
    Write-Host "Flutter analyze failed. Fix errors/warnings/infos before committing."
    exit 1
}

# Check Engram memory health if available (non-blocking)
if (Get-Command engram -ErrorAction SilentlyContinue) {
    Write-Host "Checking Engram memory health..."
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    engram doctor --project numix
    $engramExit = $LASTEXITCODE
    $ErrorActionPreference = $prevEap
    if ($engramExit -ne 0) {
        Write-Host "Warning: Engram doctor returned non-zero ($engramExit)."
    }
}

Write-Host "Pre-commit checks passed."
exit 0
