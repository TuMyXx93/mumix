# Pre-push hook for Numix (Windows PowerShell 5.1 & PowerShell 7+)
# Location: .githooks/pre-push.ps1

$ErrorActionPreference = "Stop"

Write-Host "Running pre-push checks for Numix..."

# Block direct pushes to main
$branch = (& git rev-parse --abbrev-ref HEAD 2>$null)
if ($LASTEXITCODE -eq 0 -and $null -ne $branch) {
    $branch = $branch.Trim()
    if ($branch -eq "main") {
        Write-Host "ERROR: Direct pushes to 'main' are blocked. Open a Pull Request from 'dev'."
        exit 1
    }
}

# Run Flutter analyze
Write-Host "Running Flutter static analysis..."
flutter analyze --no-pub --fatal-infos --fatal-warnings
if ($LASTEXITCODE -ne 0) {
    Write-Host "Flutter analyze failed. Fix errors/warnings/infos before pushing."
    exit 1
}

# Run Flutter tests
Write-Host "Running Flutter tests..."
flutter test --no-pub
if ($LASTEXITCODE -ne 0) {
    Write-Host "Flutter tests failed. Fix tests before pushing."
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

Write-Host "Pre-push checks passed."
exit 0
