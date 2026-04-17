<#
.SYNOPSIS
    Blocks force push and other destructive git operations on protected branches.

.DESCRIPTION
    This hook prevents dangerous git commands that could cause data loss:
    - Force pushing (--force, -f) to main/master branches
    - Hard resets on main/master
    - Branch deletion of main/master

    These operations are blocked to prevent accidental repository damage.

.MATCHER
    Bash (PreToolUse)

.EXAMPLE
    # In ~/.claude/settings.json:
    {
      "hooks": {
        "PreToolUse": [{
          "matcher": "Bash",
          "hooks": [{ "type": "command", "command": "pwsh -File ~/.claude/hooks/block-force-push.ps1" }]
        }]
      }
    }
#>

$input = [Console]::In.ReadToEnd() | ConvertFrom-Json
$command = $input.tool_input.command

$protectedBranches = '(main|master)'

# Block force push to protected branches
if ($command -match 'git\s+push\s+.*(-f|--force)' -and $command -match $protectedBranches) {
    [Console]::Error.WriteLine("BLOCKED: Force push to main/master is not allowed.")
    [Console]::Error.WriteLine("This operation could cause permanent data loss.")
    exit 2
}

# Block hard reset on protected branches
if ($command -match 'git\s+reset\s+--hard' -and $command -match "origin/$protectedBranches") {
    [Console]::Error.WriteLine("BLOCKED: Hard reset to origin/main or origin/master.")
    [Console]::Error.WriteLine("This will discard all local changes. Use with caution.")
    exit 2
}

# Block deletion of protected branches
if ($command -match 'git\s+branch\s+.*-[dD]' -and $command -match $protectedBranches) {
    [Console]::Error.WriteLine("BLOCKED: Deletion of main/master branch is not allowed.")
    exit 2
}

exit 0
