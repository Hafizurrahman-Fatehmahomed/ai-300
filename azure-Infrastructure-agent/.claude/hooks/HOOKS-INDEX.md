# Hooks Quick Reference

## Overview

Hooks are automated scripts that run in response to Claude Code events. They execute **externally** (not in Claude's context) and only return minimal results, making them **token-efficient**.

**Key Benefits:**
- Zero tokens for script execution (runs in shell)
- Only error messages consume tokens (~50-100)
- Catches issues early, prevents wasted work
- Enforces standards automatically

---

## Hook Architecture

```
Claude generates code
        │
        ▼
    Write/Edit tool
        │
        ▼ PostToolUse triggers
┌───────────────────────────────────┐
│     EXTERNAL PROCESS (0 tokens)   │
│                                   │
│  validate-bicep.sh                │
│  validate-terraform.sh            │
│  validate-naming.sh               │
│                                   │
└───────────────────────────────────┘
        │
        ▼
   Exit 0 = Success (silent, ~0 tokens)
   Exit 2 = Error (message, ~50 tokens)
```

---

## Available Hooks

### 1. validate-bicep.sh

| Property | Value |
|----------|-------|
| **Trigger** | PostToolUse (Write, Edit) |
| **Files** | `*.bicep` |
| **Command** | `az bicep build --file <path>` |
| **Timeout** | 30 seconds |

**What it checks:**
- Bicep syntax errors
- Invalid resource definitions
- Missing required properties

**Requirements:**
- Azure CLI installed (`az`)
- Bicep CLI installed (`az bicep install`)

---

### 2. validate-terraform.sh

| Property | Value |
|----------|-------|
| **Trigger** | PostToolUse (Write, Edit) |
| **Files** | `*.tf` |
| **Commands** | `terraform fmt -check`, `terraform validate` |
| **Timeout** | 30 seconds |

**What it checks:**
- Terraform formatting issues
- Configuration validity (if initialized)
- HCL syntax errors

**Requirements:**
- Terraform CLI installed
- `terraform validate` only runs if `.terraform/` exists (already initialized)

---

### 3. validate-naming.sh

| Property | Value |
|----------|-------|
| **Trigger** | PostToolUse (Write, Edit) |
| **Files** | `*.bicep`, `*.tf` |
| **Timeout** | 10 seconds |

**What it checks:**
- Missing environment codes (d/t/a/p)
- Missing region codes (weu/eus/etc.)
- Invalid storage account names (hyphens/underscores)
- Invalid Key Vault names (underscores)

**Reference:**
- `docs/standards/naming-convention.md`

---

## Token Impact

| Scenario | Tokens |
|----------|--------|
| Hook script loading | **0** (external file) |
| Hook execution | **0** (shell process) |
| Success (exit 0) | **~0-5** |
| Warning (exit 0 + message) | **~20-50** |
| Error (exit 2) | **~50-100** |
| Prevented wasted work | **Saves 500-2000+** |

---

## Configuration

Hooks are configured in `.claude/settings.local.json`:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [
          {
            "type": "command",
            "command": "bash .claude/hooks/validate-bicep.sh",
            "timeout": 30
          }
        ]
      }
    ]
  }
}
```

---

## Exit Codes

| Code | Behavior | Claude Sees |
|------|----------|-------------|
| `0` | Success | Nothing (silent) |
| `0` + stdout | Success with info | Message in verbose mode only |
| `2` | Blocking error | stderr message, must fix |
| Other | Non-blocking error | stderr message, continues |

---

## Available Hook Events

| Event | When | Use Case |
|-------|------|----------|
| `PreToolUse` | Before tool runs | Block dangerous operations |
| `PostToolUse` | After tool completes | Validate output, run linters |
| `UserPromptSubmit` | User sends prompt | Add context, validate input |
| `SessionStart` | Session begins | Load environment, setup |
| `SessionEnd` | Session ends | Cleanup, logging |
| `Stop` | Claude finishes | Check if truly complete |

---

## Adding New Hooks

1. Create script in `.claude/hooks/`:

```bash
#!/bin/bash
# my-hook.sh

INPUT=$(cat)  # Read JSON input from stdin
FILE_PATH=$(echo "$INPUT" | grep -o '"file_path":"[^"]*"' | cut -d'"' -f4)

# Your validation logic here

if [[ error_condition ]]; then
    echo "Error message" >&2
    exit 2  # Blocking error
fi

exit 0  # Success (silent)
```

2. Add to settings.local.json:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "ToolName",
        "hooks": [
          {
            "type": "command",
            "command": "bash .claude/hooks/my-hook.sh",
            "timeout": 30
          }
        ]
      }
    ]
  }
}
```

---

## Best Practices

1. **Exit silently on success** - Only output on errors
2. **Use exit 2 for blocking errors** - Stops Claude to fix issue
3. **Set reasonable timeouts** - Prevent hanging
4. **Check tool availability** - Skip gracefully if CLI not installed
5. **Filter by file type** - Only process relevant files
6. **Keep scripts simple** - One validation per script

---

## Troubleshooting

**Hooks not running?**
- Check file permissions: `chmod +x .claude/hooks/*.sh`
- Verify bash is available
- Check settings.local.json syntax

**Too many false positives?**
- Adjust regex patterns in scripts
- Change exit 2 to exit 0 for warnings

**Hooks too slow?**
- Reduce timeout values
- Optimize script logic
- Skip expensive checks when not needed

---

## File Structure

```
.claude/hooks/
├── HOOKS-INDEX.md          # This documentation
├── validate-bicep.sh       # Bicep syntax validation
├── validate-terraform.sh   # Terraform format/validate
└── validate-naming.sh      # Naming convention checks
```
