#!/bin/bash
# Terraform Validation Hook
# Runs after Write/Edit on .tf files
# Token-efficient: Only returns errors, silent on success

set -e

# Get the file path from hook input (passed via stdin as JSON)
INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | grep -o '"file_path":"[^"]*"' | cut -d'"' -f4 2>/dev/null || echo "")

# If no file path or not a .tf file, exit silently
if [[ -z "$FILE_PATH" ]] || [[ ! "$FILE_PATH" =~ \.tf$ ]]; then
    exit 0
fi

# Check if file exists
if [[ ! -f "$FILE_PATH" ]]; then
    exit 0
fi

# Check if terraform is available
if ! command -v terraform &> /dev/null; then
    # No terraform, skip validation silently
    exit 0
fi

# Get the directory containing the .tf file
TF_DIR=$(dirname "$FILE_PATH")

# Run Terraform fmt check (doesn't require init)
FMT_OUTPUT=$(terraform fmt -check -diff "$FILE_PATH" 2>&1) || {
    echo "Terraform formatting issues in: $FILE_PATH" >&2
    echo "$FMT_OUTPUT" >&2
    echo "Run 'terraform fmt' to fix formatting." >&2
    exit 2
}

# Run Terraform validate if .terraform exists (already initialized)
if [[ -d "$TF_DIR/.terraform" ]]; then
    VALIDATE_OUTPUT=$(cd "$TF_DIR" && terraform validate 2>&1) || {
        echo "Terraform validation failed in: $TF_DIR" >&2
        echo "$VALIDATE_OUTPUT" >&2
        exit 2
    }
fi

# Success - silent exit
exit 0
