#!/bin/bash

# Clean Project Tree Generator (V12.1.2)
# Focus: Visual directory taxonomy without implementation noise.

ROOT_DIR="/home/donald_trump/developer/n-cmapss-agentic-factory"
OUTPUT_FILE="$ROOT_DIR/_ml_helper/output/project-structure-tree.md"

mkdir -p "$(dirname "$OUTPUT_FILE")"

{
    echo "# PROJECT STRUCTURE TREE"
    echo "Generated: $(date)"
    echo "Focus: Clean Directory Taxonomy"
    echo ""
    echo '```text'
    # Исключаем мусорные папки и исполняемые скрипты для чистоты структуры
    tree -a -I ".venv|.backup|_ml_helper|bayesrul|notebooks|__pycache__|.terraform|.git|*.sh|*.pyc|*.lock|*.lock.hcl" "$ROOT_DIR"
    echo '```'
} > "$OUTPUT_FILE"

echo "Success: Project tree generated at $OUTPUT_FILE"
