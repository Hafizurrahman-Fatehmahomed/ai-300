#!/bin/bash
# Azure Naming Convention Validation Hook
# Runs after Write/Edit on .bicep and .tf files
# Checks for common naming convention violations
# Token-efficient: Only returns errors, silent on success

set -e

# Get the file path from hook input (passed via stdin as JSON)
INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | grep -o '"file_path":"[^"]*"' | cut -d'"' -f4 2>/dev/null || echo "")

# If no file path or not an IaC file, exit silently
if [[ -z "$FILE_PATH" ]]; then
    exit 0
fi

if [[ ! "$FILE_PATH" =~ \.(bicep|tf)$ ]]; then
    exit 0
fi

# Check if file exists
if [[ ! -f "$FILE_PATH" ]]; then
    exit 0
fi

ERRORS=""

# Check for hardcoded resource names without proper prefix
# Valid prefixes: rg-, vnet-, snet-, vm-, st, kv-, pip-, nsg-, nic-, etc.

# Check for resources without environment code (d, t, a, p)
if grep -qE "name.*=.*['\"][a-z]+-[a-z]+-[a-z]+['\"]" "$FILE_PATH" 2>/dev/null; then
    # Check if environment code pattern is missing
    if grep -E "name.*=.*['\"][a-z]+-[a-z]+-[a-z]+['\"]" "$FILE_PATH" | grep -vqE "-(d|t|a|p)-" 2>/dev/null; then
        ERRORS="${ERRORS}Warning: Some resource names may be missing environment code (d/t/a/p)\n"
    fi
fi

# Check for missing region code
if grep -qE "name.*=.*['\"][a-z]+-[a-z]+['\"]" "$FILE_PATH" 2>/dev/null; then
    if grep -E "name.*=.*['\"][a-z]+-[a-z]+['\"]" "$FILE_PATH" | grep -vqE "-(weu|eus|wus|neu)-" 2>/dev/null; then
        ERRORS="${ERRORS}Warning: Some resource names may be missing region code (weu/eus/etc.)\n"
    fi
fi

# Check for storage accounts with invalid characters (only lowercase alphanumeric allowed)
if grep -qE "(storage.*account|azurerm_storage_account|Microsoft.Storage/storageAccounts)" "$FILE_PATH" 2>/dev/null; then
    if grep -E "name.*=.*['\"].*[-_].*['\"]" "$FILE_PATH" | grep -qE "storage" 2>/dev/null; then
        ERRORS="${ERRORS}Error: Storage account names cannot contain hyphens or underscores\n"
    fi
fi

# Check for Key Vault names (3-24 chars, alphanumeric and hyphens only)
if grep -qE "(key.*vault|azurerm_key_vault|Microsoft.KeyVault)" "$FILE_PATH" 2>/dev/null; then
    if grep -E "name.*=.*['\"].*['\"]" "$FILE_PATH" | grep -qE "vault" 2>/dev/null; then
        # Check for underscores in vault names
        if grep -E "name.*=.*['\"].*_.*['\"]" "$FILE_PATH" | grep -qE "vault" 2>/dev/null; then
            ERRORS="${ERRORS}Error: Key Vault names cannot contain underscores\n"
        fi
    fi
fi

# If errors found, report them
if [[ -n "$ERRORS" ]]; then
    echo "Naming convention issues in: $FILE_PATH" >&2
    echo -e "$ERRORS" >&2
    echo "Refer to docs/standards/naming-convention.md for guidelines." >&2
    # Exit 0 for warnings (non-blocking), exit 2 for errors (blocking)
    if echo -e "$ERRORS" | grep -q "^Error:"; then
        exit 2
    fi
fi

# Success - silent exit
exit 0
