<#
.SYNOPSIS
    Blocks git push if the .NET build fails.

.DESCRIPTION
    This hook intercepts git push commands and runs `dotnet build` first.
    If the build fails, the push is blocked and build errors are displayed.
    Prevents pushing broken code to the remote repository.

.MATCHER
    Bash (PreToolUse)

.EXAMPLE
    # In ~/.claude/settings.json:
    {
      "hooks": {
        "PreToolUse": [{
          "matcher": "Bash",
          "hooks": [{ "type": "command", "command": "pwsh -File ~/.claude/hooks/pre-push-build.ps1" }]
        }]
      }
    }
#>

$input = [Console]::In.ReadToEnd() | ConvertFrom-Json
if ($input.tool_input.command -match 'git\s+push') {
    $buildOutput = dotnet build --nologo -v q 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Error "BLOCKED: Build failed. Fix build errors before pushing."
        $buildOutput | ForEach-Object { Write-Error $_ }
        exit 2
    }
}
