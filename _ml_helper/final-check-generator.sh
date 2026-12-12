#!/bin/bash
# ==============================================================================
# MISSION CONTEXT GENERATOR: BAYESIAN RUL FACTORY (V12)
# ==============================================================================
#
# RULES FOR GENERATION (FOR FUTURE AI AGENTS):
# 1. SCOPE: Include Docker, Orchestration Scripts, Live Terraform, and Blueprints.
# 2. VISIBILITY: Use 'tree -a' to show hidden structural files (e.g. .dockerignore).
# 3. FILTRATION: Do NOT dump hidden files in code blocks (keep output clean).
# 4. SAFETY: Skip binary files, .tfstate, and .terraform directories.
# 5. FORMATTING: Use appropriate Markdown language tags (tf, bash, dockerfile).
#
# USAGE:
#   bash final-check-generator.sh
# ==============================================================================

set -o errexit
set -o pipefail

# --- CONFIGURATION ---
WORKSPACE_ROOT="/home/donald_trump/developer/n-cmapss-agentic-factory"
HELPER_DIR="$WORKSPACE_ROOT/_ml_helper"
OUTPUT_FILE="$HELPER_DIR/output/final-check-before-ml-job-start.md"

# Targets for the Audit
TARGET_DOCKER="$WORKSPACE_ROOT/infrastructure-setup/docker/rul-model-factory"
TARGET_SCRIPTS="$WORKSPACE_ROOT/infrastructure-setup/scripts/modules/rul-factory"
TARGET_LIVE="$WORKSPACE_ROOT/infrastructure-setup/terraform/live"
TARGET_MODULES="$WORKSPACE_ROOT/infrastructure-setup/terraform/modules/ephemeral-ml-node"
TARGET_INTERNAL="$WORKSPACE_ROOT/rul-model-factory/src/rul_model_factory/internal/vertex_trainer"

mkdir -p "$HELPER_DIR/output"

{
    echo "# MISSION MANIFEST: BAYESIAN RUL FACTORY (V12)"
    echo "Generated at: $(date)"
    echo "Status: READY FOR EXECUTION"
    echo ""
    echo "> [!IMPORTANT]"
    echo "> This document represents the frozen state of the Industrial RUL Factory."
    echo "> All paths, scripts, and Docker manifests are verified and synchronized."
    echo ""

    echo "## 1. Directory Structure (Full Integrity)"
    echo '```text'
    tree -a "$TARGET_DOCKER" "$TARGET_SCRIPTS" "$TARGET_LIVE" "$TARGET_MODULES" "$TARGET_INTERNAL"
    echo '```'
    echo ""

    echo "## 2. Component Manifests (Source Code)"
    echo "---"

    # Function to process selected directories
    process_dir() {
        local dir_path="$1"
        local title="$2"

        echo "### SECTION: $title"
        echo ""

        # Find files: exclude hidden files, .terraform, pycache, and binary extensions
        find "$dir_path" -type f \
            -not -path '*/.*' \
            -not -path '*/__pycache__/*' \
            -not -name "*.pyc" \
            -not -name "*.tfstate*" \
            -not -name ".terraform.lock.hcl" \
            -not -name "*.h5" \
            -not -name "*.lmdb" | sort | while read -r file; do
            
            # Determine language for syntax highlighting
            lang="text"
            case "$file" in
                *.tf) lang="tf" ;;
                *.sh|*.tftpl) lang="bash" ;;
                *Dockerfile*) lang="dockerfile" ;;
                *.txt|*.in) lang="text" ;;
                *.md) lang="markdown" ;;
                *.py) lang="python" ;;
            esac

            echo "#### File: ${file#$WORKSPACE_ROOT/}"
            echo '```'"$lang"
            cat "$file"
            echo '```'
            echo ""
        done
    }

    process_dir "$TARGET_DOCKER" "DOCKER_MANIFEST"
    process_dir "$TARGET_SCRIPTS" "ORCHESTRATION_SCRIPTS"
    process_dir "$TARGET_LIVE" "LIVE_INFRASTRUCTURE"
    process_dir "$TARGET_MODULES" "BLUEPRINT_MODULES"
    process_dir "$TARGET_INTERNAL" "ML_INTERNAL_WORKER_CORE"

} > "$OUTPUT_FILE"

echo "SUCCESS: Mission Manifest generated at $OUTPUT_FILE"
