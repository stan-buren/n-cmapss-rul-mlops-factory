#!/bin/bash

# Clean Industrial Architecture Review (V12.1.1)
# Focus: Only core Python logic and Bash automation.

ROOT_DIR="/home/donald_trump/developer/n-cmapss-agentic-factory"
OUTPUT_FILE="$ROOT_DIR/_ml_helper/output/real-architecture-report.md"

mkdir -p "$(dirname "$OUTPUT_FILE")"

{
    echo "# REFACTORED CORE ARCHITECTURE AUDIT"
    echo "Generated: $(date)"
    echo "Focus: Python Logic & Bash Automation Only"
    echo ""
    echo "## 1. PROJECT TAXONOMY"
    echo '```text'
    tree -I ".workspace|.venv|.backup|_ml_helper|bayesrul|notebooks|__pycache__|.terraform|.git" "$ROOT_DIR"
    echo '```'
    echo ""
    echo "## 2. CORE LOGIC (CODE ONLY)"
    echo ""

    # Find ONLY python and bash files, excluding noisy directories
    find "$ROOT_DIR" -type f \( -name "*.py" -o -name "*.sh" \) \
        -not -path "*/.*" \
        -not -path "*/_ml_helper/*" \
        -not -path "*/vendor/bayesrul/*" \
        -not -path "*/notebooks/*" \
        -not -path "*/__pycache__/*" \
        -not -path "*/.terraform/*" | sort | while read -r file; do
        
        # Add relative path as header
        rel_path=${file#$ROOT_DIR/}
        echo "### File: $rel_path"
        
        # Determine language for markdown syntax highlighting
        ext="${file##*.}"
        lang="text"
        case "$ext" in
            py) lang="python" ;;
            sh) lang="bash" ;;
        esac
        
        echo '```'"$lang"
        cat "$file"
        echo '```'
        echo ""
    done

} > "$OUTPUT_FILE"

echo "Success: Clean architecture report generated at $OUTPUT_FILE"
