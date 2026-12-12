#!/bin/bash

# Configuration
WORKSPACE_ROOT="/home/donald_trump/developer/n-cmapss-agentic-factory"
TERRAFORM_DIR="$WORKSPACE_ROOT/infrastructure-setup/terraform"
LIVE_DIR="$TERRAFORM_DIR/live"
MODULES_DIR="$TERRAFORM_DIR/modules/ephemeral-ml-node"

echo "# Terraform Infrastructure Context"
echo "Generated at: $(date)"
echo ""

echo "## Directory Structure"
echo '```text'
tree -a "$LIVE_DIR" "$MODULES_DIR"
echo '```'
echo ""

echo "## File Contents"
echo "---"

# Function to process files
process_files() {
    local search_path="$1"
    # Find all files, excluding .terraform directories and hidden files/state files from content dump
    find "$search_path" -type f \
        -not -path '*/.*' \
        -not -name "*.tfstate*" \
        -not -name ".terraform.lock.hcl" | sort | while read -r file; do
        
        # Determine language for highlighting
        lang="tf"
        if [[ "$file" == *.sh || "$file" == *.tftpl ]]; then
            lang="bash"
        fi

        echo "### File: ${file#$WORKSPACE_ROOT/}"
        echo ""
        echo '```'"$lang"
        cat "$file"
        echo '```'
        echo ""
    done
}

process_files "$LIVE_DIR"
process_files "$MODULES_DIR"
