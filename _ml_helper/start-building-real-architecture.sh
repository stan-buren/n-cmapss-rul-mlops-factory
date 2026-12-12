#!/bin/bash
# ==============================================================================
# ARCHITECTURAL CONTEXT GENERATOR: REAL-WORLD SYSTEMS STANDARDS (V12.0.6)
# ==============================================================================
#
# PURPOSE:
#   Generates a high-fidelity "Skeleton" manifest for AI context.
#   Focuses on interfaces, docstrings, and project structure while stripping
#   implementation details and binary noise.
#
# USAGE:
#   bash _ml_helper/start-building-real-architecture.sh
# ==============================================================================

set -o errexit
set -o pipefail

WORKSPACE_ROOT="/home/donald_trump/developer/n-cmapss-agentic-factory"
OUTPUT_FILE="$WORKSPACE_ROOT/_ml_helper/output/architectural-context.md"

mkdir -p "$WORKSPACE_ROOT/_ml_helper/output"

{
    echo "# ARCHITECTURAL CONTEXT: INDUSTRIAL COMPLIANCE FACTORY"
    echo "Generated at: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
    echo "Focus: Interfaces, Documentation, and Dependency Trees"
    echo ""

    echo "## 1. Filtered Project Tree"
    echo '```text'
    # Excluding: Virtual env, Backups, Local helpers, Vendor noise, and Git junk
    tree -a -I "__pycache__|.git|.venv|.backup|_ml_helper|bayesrul|.terraform" "$WORKSPACE_ROOT"
    echo '```'
    echo ""

    echo "## 2. System Manifests (Full Integrity)"
    echo "---"
    
    # Process TOML files (pyprojects) in their entirety
    find "$WORKSPACE_ROOT" -maxdepth 3 -name "pyproject.toml" | sort | while read -r file; do
        echo "### Manifest: ${file#$WORKSPACE_ROOT/}"
        echo '```toml'
        cat "$file"
        echo '```'
        echo ""
    done

    echo "## 3. Component Interfaces (Surgical Extraction)"
    echo "---"

    # Define targets for code extraction
    TARGET_CODE=(
        "$WORKSPACE_ROOT/rul-model-factory/src/rul_model_factory/internal/cloud_trainer"
        "$WORKSPACE_ROOT/infrastructure-setup/src/infrastructure_setup/internal"
        "$WORKSPACE_ROOT/infrastructure-setup/scripts/modules/rul-factory"
        "$WORKSPACE_ROOT/infrastructure-setup/terraform/modules/ephemeral-ml-node/scripts"
    )

    for target in "${TARGET_CODE[@]}"; do
        if [ ! -d "$target" ]; then continue; fi
        
        echo "### SECTION: ${target#$WORKSPACE_ROOT/}"
        echo ""

        # Find relevant source files
        find "$target" -type f \( -name "*.py" -o -name "*.sh" -o -name "*.tftpl" \) \
            -not -path '*/.*' \
            -not -path '*/__pycache__/*' | sort | while read -r file; do
            
            # Skip binary files safely
            if grep -qI . "$file"; then
                rel_path="${file#$WORKSPACE_ROOT/}"
                echo "#### File: $rel_path"
                
                case "$file" in
                    *.py)
                        echo '```python'
                        # Extraction Logic: Class/Def lines + Docstrings (nested or top-level)
                        # State machine to capture everything between triple quotes
                        awk '
                            /"""/ { 
                                print $0; 
                                if (in_doc) { in_doc=0 } else { in_doc=1 }; 
                                next 
                            }
                            in_doc { print $0; next }
                            /^[[:space:]]*(def |class )/ { print $0; next }
                        ' "$file"
                        echo '```'
                        ;;
                    *.sh|*.tftpl)
                        echo '```bash'
                        # Extraction Logic: Only comments (Headers and Section markers)
                        grep '^[[:space:]]*#' "$file"
                        echo '```'
                        ;;
                esac
                echo ""
            fi
        done
    done

} > "$OUTPUT_FILE"

echo "SUCCESS: Architectural Context generated at $OUTPUT_FILE"
