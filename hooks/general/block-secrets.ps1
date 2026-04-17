<#
.SYNOPSIS
    Blocks writing files containing hardcoded secrets or credentials.

.DESCRIPTION
    This hook scans file content for common secret patterns like API keys,
    connection strings, passwords, and tokens. If detected, the write is
    blocked with guidance to use environment variables or secret management.

.MATCHER
    Write|Edit (PreToolUse)

.EXAMPLE
    # In ~/.claude/settings.json:
    {
      "hooks": {
        "PreToolUse": [{
          "matcher": "Write|Edit",
          "hooks": [{ "type": "command", "command": "pwsh -File ~/.claude/hooks/block-secrets.ps1" }]
        }]
      }
    }
#>

$input = [Console]::In.ReadToEnd() | ConvertFrom-Json
$content = $input.tool_input.content
$path = $input.tool_input.file_path

# Skip config templates and example files
if ($path -match '\.(example|template|sample)(\.|$)' -or $path -match 'appsettings\.Development\.json$') {
    exit 0
}

# Patterns that indicate hardcoded secrets
$secretPatterns = @(
    # Connection strings with passwords
    @{ Pattern = '(?i)(password|pwd)\s*=\s*[^;]{8,}'; Name = 'password in connection string' }

    # API keys (common formats)
    @{ Pattern = '(?i)(api[_-]?key|apikey)\s*[=:]\s*["\u0027]?[a-z0-9]{20,}'; Name = 'API key' }

    # AWS keys
    @{ Pattern = '(?i)AKIA[0-9A-Z]{16}'; Name = 'AWS Access Key' }

    # Private keys
    @{ Pattern = '-----BEGIN (RSA |EC |DSA |OPENSSH )?PRIVATE KEY-----'; Name = 'private key' }

    # JWT secrets
    @{ Pattern = '(?i)(jwt[_-]?secret|secret[_-]?key)\s*[=:]\s*["\u0027][^"\u0027]{16,}'; Name = 'JWT secret' }

    # Bearer tokens
    @{ Pattern = '(?i)bearer\s+[a-z0-9_\-\.]{20,}'; Name = 'bearer token' }

    # Generic secrets (high confidence patterns only)
    @{ Pattern = '(?i)"(password|secret|token|credential)"\s*:\s*"[^"]{8,}"'; Name = 'hardcoded credential in JSON' }
)

foreach ($check in $secretPatterns) {
    if ($content -match $check.Pattern) {
        [Console]::Error.WriteLine("BLOCKED: Detected potential $($check.Name) in file content.")
        [Console]::Error.WriteLine("Use environment variables, user secrets, or a secret manager instead.")
        [Console]::Error.WriteLine("See: https://learn.microsoft.com/en-us/aspnet/core/security/app-secrets")
        exit 2
    }
}

exit 0
