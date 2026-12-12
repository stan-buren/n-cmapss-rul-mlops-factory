#!/bin/bash
# ==============================================================================
# DOCSTRING ANALYSIS TOOL: CLOUD TRAINER & BACKUP DISCOVERY (V12.0.7)
# ==============================================================================
#
# PURPOSE:
#   Parses cloud_trainer components and its high-quality backup counterparts.
#   Identifies "golden record" docstrings from old architecture for reuse.
#
# USAGE:
#   bash _ml_helper/figure-out-docstrings.sh
# ==============================================================================

set -o errexit
set -o pipefail

WORKSPACE_ROOT="/home/donald_trump/developer/n-cmapss-agentic-factory"
CURRENT_DIR="$WORKSPACE_ROOT/rul-model-factory/src/rul_model_factory/cloud_trainer"
BACKUP_DIR="$WORKSPACE_ROOT/.backup/cloud_trainer"
OUTPUT_FILE="$WORKSPACE_ROOT/_ml_helper/output/cloud-trainer-audit.md"

mkdir -p "$(dirname "$OUTPUT_FILE")"

{
    echo "# 🔎 COMPONENT AUDIT: CLOUD TRAINER (CURRENT vs OLD)"
    echo "Generated at: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
    echo "Focus: Docstrings extraction and Architectural Comparison"
    echo ""

    echo "## 1. Directory Structures"
    echo '```text'
    echo "--- CURRENT ---"
    if [ -d "$CURRENT_DIR" ]; then tree -a "$CURRENT_DIR"; fi
    echo ""
    echo "--- OLD ARCHITECTURE (BACKUP) ---"
    if [ -d "$BACKUP_DIR" ]; then tree -a "$BACKUP_DIR"; fi
    echo '```'
    echo ""

    # Function to process files in a directory
    process_directory() {
        local dir=$1
        local label=$2
        
        echo "## 2. $label"
        echo "---"

        if [ -d "$dir" ]; then
            find "$dir" -type f \( -name "*.py" -o -name "*.sh" \) \
                -not -path "*/__pycache__/*" | sort | while read -r file; do
                
                rel_path="${file#$WORKSPACE_ROOT/}"
                echo "### File: $rel_path"
                [ "$label" == "OLD ARCHITECTURE (BACKUP)" ] && echo "> [!NOTE]" && echo "> High-quality docstrings available in this legacy version."
                
                case "$file" in
                    *.py)
                        echo '```python'
                        cat "$file"
                        echo '```'
                        ;;
                    *.sh)
                        echo '```bash'
                        cat "$file"
                        echo '```'
                        ;;
                esac
                echo ""
                echo "---"
                echo ""
            done
        fi
    }

    process_directory "$CURRENT_DIR" "CURRENT ARCHITECTURE"
    process_directory "$BACKUP_DIR" "OLD ARCHITECTURE (BACKUP)"

} > "$OUTPUT_FILE"

echo "SUCCESS: Comparative Cloud Trainer audit report generated at $OUTPUT_FILE"
