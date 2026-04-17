<#
.SYNOPSIS
    Blocks committing .env files and other sensitive config files.

.DESCRIPTION
    This hook prevents accidentally committing files that commonly contain
    secrets and should never be in version control:
    - .env, .env.local, .env.production
    - credentials.json, secrets.json
    - *.pem, *.key files

    These files should be in .gitignore, but this hook catches mistakes.

.MATCHER
    Bash (PreToolUse)

.EXAMPLE
    # In ~/.claude/settings.json:
    {
      "hooks": {
        "PreToolUse": [{
          "matcher": "Bash",
          "hooks": [{ "type": "command", "command": "pwsh -File ~/.claude/hooks/block-env-commit.ps1" }]
        }]
      }
    }
#>

$input = [Console]::In.ReadToEnd() | ConvertFrom-Json
$command = $input.tool_input.command

# Only check git add and git commit commands
if ($command -notmatch 'git\s+(add|commit)') {
    exit 0
}

$sensitivePatterns = @(
    '\.env(\.[a-z]+)?$'
    'credentials\.json$'
    'secrets\.json$'
    '\.pem$'
    '\.key$'
    'service[_-]?account.*\.json$'
)

foreach ($pattern in $sensitivePatterns) {
    if ($command -match $pattern) {
        [Console]::Error.WriteLine("BLOCKED: Attempting to commit sensitive file matching pattern: $pattern")
        [Console]::Error.WriteLine("Add this file to .gitignore instead.")
        exit 2
    }
}

exit 0
