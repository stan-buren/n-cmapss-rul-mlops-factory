#!/bin/bash
# ==============================================================================
# PARANOIDAL MISSION CONTEXT GENERATOR: BAYESIAN RUL FACTORY (V12-MAX)
# ==============================================================================
#
# RULES FOR GENERATION (DEEP AUDIT MODE):
# 1. SCOPE: Infrastructure + Core + Selective Vendor DNA.
# 2. VENDOR FILTER: Include core logic (bayesrul/), Exclude noise (tests, notebooks).
# 3. VISIBILITY: Full structural tree.
# 4. SAFETY: No binaries, No pycache, No hidden junk.
#
# USAGE:
#   bash paranoidal-final-check-generator.sh
# ==============================================================================

set -o errexit
set -o pipefail

# --- CONFIGURATION ---
WORKSPACE_ROOT="/home/donald_trump/developer/n-cmapss-agentic-factory"
HELPER_DIR="$WORKSPACE_ROOT/_ml_helper"
OUTPUT_FILE="$HELPER_DIR/output/paranoidal-final-check-before-ml-job-start.md"

# Targets for the Audit
TARGET_DOCKER="$WORKSPACE_ROOT/infrastructure-setup/docker/rul-model-factory"
TARGET_SCRIPTS="$WORKSPACE_ROOT/infrastructure-setup/scripts/modules/rul-factory"
TARGET_LIVE="$WORKSPACE_ROOT/infrastructure-setup/terraform/live"
TARGET_MODULES="$WORKSPACE_ROOT/infrastructure-setup/terraform/modules/ephemeral-ml-node"
TARGET_INTERNAL="$WORKSPACE_ROOT/rul-model-factory/src/rul_model_factory/internal/vertex_trainer"
TARGET_VENDOR="$WORKSPACE_ROOT/rul-model-factory/src/rul_model_factory/vendor/bayesrul"

mkdir -p "$HELPER_DIR/output"

{
    echo "# PARANOIDAL MISSION MANIFEST: BAYESIAN RUL FACTORY (V12-MAX)"
    echo "Generated at: $(date)"
    echo "Mode: ULTIMATE AUDIT"
    echo ""
    echo "> [!CAUTION]"
    echo "> This document contains internal vendor logic and infrastructure secrets."
    echo "> Use only for deep analysis and critical troubleshooting."
    echo ""

    echo "## 1. Directory Structure (Total Integrity)"
    echo '```text'
    # Use tree with exclude patterns for the structural view
    tree -a -I "__pycache__|notebooks|tests|.git|.github" \
        "$TARGET_DOCKER" \
        "$TARGET_SCRIPTS" \
        "$TARGET_LIVE" \
        "$TARGET_MODULES" \
        "$TARGET_INTERNAL" \
        "$TARGET_VENDOR"
    echo '```'
    echo ""

    echo "## 2. Component Manifests (Source Code)"
    echo "---"

    # Function to process selected directories with custom find filters
    process_dir() {
        local dir_path="$1"
        local title="$2"
        local search_pattern="$3" # Optional custom find overrides

        echo "### SECTION: $title"
        echo ""

        # Default Find Logic: No hidden, No pycache, No binaries
        find "$dir_path" -type f \
            ${search_pattern:-} \
            -not -path '*/.*' \
            -not -path '*/__pycache__/*' \
            -not -path '*/notebooks/*' \
            -not -path '*/tests/*' \
            -not \( -path '*/results/*' -a -not -path '*/results/ncmapss/best_models/*' \) \
            -not -name "*.pyc" \
            -not -name "*.tfstate*" \
            -not -name ".terraform.lock.hcl" \
            -not -name "*.h5" \
            -not -name "*.lmdb" \
            -not -name "*.ipynb" | sort | while read -r file; do
            
            # Determine language for syntax highlighting
            lang="text"
            case "$file" in
                *.tf) lang="tf" ;;
                *.sh|*.tftpl) lang="bash" ;;
                *Dockerfile*) lang="dockerfile" ;;
                *.txt|*.in) lang="text" ;;
                *.md) lang="markdown" ;;
                *.py) lang="python" ;;
                *.toml|*.lock) lang="toml" ;;
                *.json) lang="json" ;;
            esac

            echo "#### File: ${file#$WORKSPACE_ROOT/}"
            echo '```'"$lang"
            cat "$file"
            echo '```'
            echo ""
        done
    }

    process_dir "$TARGET_DOCKER" "INFRA_DOCKER"
    process_dir "$TARGET_SCRIPTS" "INFRA_SCRIPTS"
    process_dir "$TARGET_LIVE" "INFRA_TERRAFORM_LIVE"
    process_dir "$TARGET_MODULES" "INFRA_TERRAFORM_MODULES"
    process_dir "$TARGET_INTERNAL" "ML_INTERNAL_WORKER"
    process_dir "$TARGET_VENDOR" "VENDOR_DNA_CORE"

} > "$OUTPUT_FILE"

echo "SUCCESS: Paranoidal Manifest generated at $OUTPUT_FILE"
