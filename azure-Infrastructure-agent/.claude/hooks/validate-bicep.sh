#!/bin/bash
# Bicep Validation Hook
# Runs after Write/Edit on .bicep files
# Token-efficient: Only returns errors, silent on success

set -e

# Get the file path from hook input (passed via stdin as JSON)
INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | grep -o '"file_path":"[^"]*"' | cut -d'"' -f4 2>/dev/null || echo "")

# If no file path or not a .bicep file, exit silently
if [[ -z "$FILE_PATH" ]] || [[ ! "$FILE_PATH" =~ \.bicep$ ]]; then
    exit 0
fi

# Check if file exists
if [[ ! -f "$FILE_PATH" ]]; then
    exit 0
fi

# Check if az CLI is available
if ! command -v az &> /dev/null; then
    # No az CLI, skip validation silently
    exit 0
fi

# Run Bicep validation
OUTPUT=$(az bicep build --file "$FILE_PATH" --stdout 2>&1) || {
    echo "Bicep validation failed for: $FILE_PATH" >&2
    echo "$OUTPUT" >&2
    exit 2
}

# Success - silent exit
exit 0
