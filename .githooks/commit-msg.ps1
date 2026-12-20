# Commit-msg hook for Numix (Windows PowerShell 5.1 & PowerShell 7+)
# Validates Conventional Commits format.
# Location: .githooks/commit-msg.ps1

param(
    [Parameter(Mandatory = $true)]
    [string]$CommitMsgFile
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $CommitMsgFile)) {
    Write-Host "ERROR: Commit message file not found: $CommitMsgFile"
    exit 1
}

$lines = Get-Content -LiteralPath $CommitMsgFile -Encoding UTF8
$header = $null
foreach ($line in $lines) {
    $trimmed = $line.Trim()
    if ($trimmed.Length -eq 0 -or $trimmed.StartsWith("#")) {
        continue
    }
    $header = $trimmed
    break
}

if ([string]::IsNullOrEmpty($header)) {
    Write-Host "ERROR: Commit message header cannot be empty."
    exit 1
}

if ($header -match "^Merge\b" -or $header -match "^Revert\b") {
    exit 0
}

$pattern = "^(feat|fix|chore|docs|refactor|test|ci|build|perf|style|revert)(\([a-z0-9][a-z0-9._/-]*\))?!?: .+"
if ($header -notmatch $pattern) {
    Write-Host "ERROR: Commit message does not follow Conventional Commits."
    Write-Host "Received: $header"
    Write-Host "Expected: <type>(optional-scope): <description>"
    Write-Host "Allowed types: feat, fix, chore, docs, refactor, test, ci, build, perf, style, revert"
    exit 1
}

exit 0
