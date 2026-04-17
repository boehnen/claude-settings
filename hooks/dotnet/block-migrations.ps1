<#
.SYNOPSIS
    Blocks hand-writing EF Core migration files.

.DESCRIPTION
    This hook prevents Claude from directly writing or editing EF Core migration files.
    Migrations should be generated using the EF CLI (`dotnet ef migrations add`)
    to ensure the model snapshot stays in sync and migrations are valid.

.MATCHER
    Write|Edit (PreToolUse)

.EXAMPLE
    # In ~/.claude/settings.json:
    {
      "hooks": {
        "PreToolUse": [{
          "matcher": "Write|Edit",
          "hooks": [{ "type": "command", "command": "pwsh -File ~/.claude/hooks/block-migrations.ps1" }]
        }]
      }
    }
#>

$inputJson = ""
while ($line = [Console]::In.ReadLine()) {
    $inputJson += $line
}

try {
    $data = $inputJson | ConvertFrom-Json
    $path = $data.tool_input.file_path

    if ($path -match '[\\/]Migrations[\\/]\d+.*\.cs$') {
        [Console]::Error.WriteLine("BLOCKED: Do not hand-write EF Core migrations.")
        [Console]::Error.WriteLine("Use: dotnet ef migrations add <Name> --project <path>")
        exit 2
    }
} catch {
    # If JSON parsing fails, allow the operation
}

exit 0
