# Claude Code Settings & Hooks

A collection of reusable Claude Code hooks and settings for .NET and other languages/frameworks. Designed to be modular and easy to integrate into your workflow.

## What Are Claude Hooks?

Claude Code hooks are scripts that run before or after tool executions, allowing you to enforce rules, add safeguards, or customize Claude's behavior. Hooks can:

- **Block operations** (exit code 2) - Prevent Claude from performing an action
- **Provide feedback** - Show warnings or errors via stderr
- **Run silently** - Allow operations to proceed (exit code 0)

## Repository Structure

```
hooks/
├── general/          # Language-agnostic hooks
│   ├── block-secrets.ps1
│   ├── block-force-push.ps1
│   └── block-env-commit.ps1
└── dotnet/           # .NET / C# specific hooks
    ├── pre-push-build.ps1
    ├── require-tests-before-push.ps1
    └── block-migrations.ps1
```

## Installation

### Global Installation (All Projects)

1. Create hooks directory and copy the hooks you want:

```powershell
# Create hooks directory if it doesn't exist
New-Item -ItemType Directory -Force -Path ~/.claude/hooks

# Copy desired hooks (examples)
Copy-Item hooks/general/*.ps1 ~/.claude/hooks/
Copy-Item hooks/dotnet/*.ps1 ~/.claude/hooks/
```

2. Add hooks to your global Claude settings file at `~/.claude/settings.json`:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          { "type": "command", "command": "pwsh -File ~/.claude/hooks/block-force-push.ps1" },
          { "type": "command", "command": "pwsh -File ~/.claude/hooks/block-env-commit.ps1" },
          { "type": "command", "command": "pwsh -File ~/.claude/hooks/pre-push-build.ps1" }
        ]
      },
      {
        "matcher": "Write|Edit",
        "hooks": [
          { "type": "command", "command": "pwsh -File ~/.claude/hooks/block-secrets.ps1" },
          { "type": "command", "command": "pwsh -File ~/.claude/hooks/block-migrations.ps1" }
        ]
      }
    ]
  }
}
```

### Per-Project Installation

Add to your project's `.claude/settings.json` for project-specific hooks:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          { "type": "command", "command": "pwsh -File .claude/hooks/pre-push-build.ps1" }
        ]
      }
    ]
  }
}
```

---

## Available Hooks

### General Hooks

#### `block-secrets.ps1`

**Purpose:** Blocks writing files containing hardcoded secrets or credentials.

| Property | Value |
|----------|-------|
| Matcher | `Write\|Edit` (PreToolUse) |

**Detects:**
- Passwords in connection strings
- API keys (common formats)
- AWS access keys
- Private keys (PEM format)
- JWT secrets
- Bearer tokens
- Hardcoded credentials in JSON

**Behavior:** Blocks the write and suggests using environment variables or secret managers.

---

#### `block-force-push.ps1`

**Purpose:** Prevents destructive git operations on protected branches.

| Property | Value |
|----------|-------|
| Matcher | `Bash` (PreToolUse) |

**Blocks:**
- Force push (`--force`, `-f`) to main/master
- Hard reset to origin/main or origin/master
- Deletion of main/master branches

---

#### `block-env-commit.ps1`

**Purpose:** Prevents committing sensitive configuration files.

| Property | Value |
|----------|-------|
| Matcher | `Bash` (PreToolUse) |

**Blocks committing:**
- `.env`, `.env.local`, `.env.production`
- `credentials.json`, `secrets.json`
- `*.pem`, `*.key` files
- Service account JSON files

---

### .NET Hooks

#### `pre-push-build.ps1`

**Purpose:** Blocks `git push` if the .NET build fails.

| Property | Value |
|----------|-------|
| Matcher | `Bash` (PreToolUse) |

**Behavior:**
- Intercepts `git push` commands
- Runs `dotnet build` before allowing the push
- Blocks the push and shows build errors if the build fails

---

#### `require-tests-before-push.ps1`

**Purpose:** Runs .NET tests before allowing `git push`.

| Property | Value |
|----------|-------|
| Matcher | `Bash` (PreToolUse) |

**Behavior:**
- Intercepts `git push` commands
- Runs `dotnet test` before allowing the push
- Blocks the push and shows test failures if any tests fail

> **Note:** This is more comprehensive than `pre-push-build.ps1`. Use one or the other, not both.

---

#### `block-migrations.ps1`

**Purpose:** Prevents hand-writing EF Core migration files.

| Property | Value |
|----------|-------|
| Matcher | `Write\|Edit` (PreToolUse) |

**Behavior:**
- Detects writes to files matching the EF Core migration pattern (`/Migrations/<timestamp>*.cs`)
- Blocks the operation with guidance to use the EF CLI instead
- Ensures migrations are generated properly with correct snapshot updates

---

## Hook Development

### Input Format

Hooks receive JSON on stdin with the following structure:

**For Bash commands:**
```json
{
  "tool_name": "Bash",
  "tool_input": {
    "command": "git push origin main"
  }
}
```

**For file operations (Write, Edit):**
```json
{
  "tool_name": "Write",
  "tool_input": {
    "file_path": "/path/to/file.cs",
    "content": "..."
  }
}
```

### Exit Codes

| Code | Meaning |
|------|---------|
| 0    | Allow the operation |
| 2    | Block the operation (stderr shown to user) |

### Template

All hooks in this repo follow the PowerShell help comment format:

```powershell
<#
.SYNOPSIS
    Brief one-line description of what the hook does.

.DESCRIPTION
    Detailed explanation of the hook's behavior, what it checks,
    and why it's useful.

.MATCHER
    ToolName (PreToolUse or PostToolUse)

.EXAMPLE
    # In ~/.claude/settings.json:
    {
      "hooks": {
        "PreToolUse": [{
          "matcher": "Bash",
          "hooks": [{ "type": "command", "command": "pwsh -File ~/.claude/hooks/your-hook.ps1" }]
        }]
      }
    }
#>

$input = [Console]::In.ReadToEnd() | ConvertFrom-Json

# Your logic here
if ($shouldBlock) {
    Write-Error "BLOCKED: Reason for blocking"
    exit 2
}

exit 0
```

---

## Contributing

1. Add hooks to the appropriate `hooks/<category>/` directory
2. Follow the header comment format (see template above)
3. Update this README with the hook description
4. Test your hook before submitting

---

## License

MIT
