<#
.SYNOPSIS
    Runs .NET tests before allowing git push.

.DESCRIPTION
    This hook intercepts git push commands and runs `dotnet test` first.
    If any tests fail, the push is blocked and test failures are displayed.
    Ensures all tests pass before code reaches the remote repository.

    Note: This is more comprehensive than pre-push-build.ps1 as it also runs tests.
    Use one or the other, not both.

.MATCHER
    Bash (PreToolUse)

.EXAMPLE
    # In ~/.claude/settings.json:
    {
      "hooks": {
        "PreToolUse": [{
          "matcher": "Bash",
          "hooks": [{ "type": "command", "command": "pwsh -File ~/.claude/hooks/require-tests-before-push.ps1" }]
        }]
      }
    }
#>

$input = [Console]::In.ReadToEnd() | ConvertFrom-Json
if ($input.tool_input.command -match 'git\s+push') {
    Write-Host "Running tests before push..." -ForegroundColor Cyan

    $testOutput = dotnet test --nologo -v q 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Error "BLOCKED: Tests failed. Fix failing tests before pushing."
        $testOutput | ForEach-Object { Write-Error $_ }
        exit 2
    }

    Write-Host "All tests passed." -ForegroundColor Green
}
