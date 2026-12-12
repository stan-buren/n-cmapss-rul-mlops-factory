# REFACTORED CORE ARCHITECTURE AUDIT
Generated: Wed Apr 15 06:15:46 PM MSK 2026
Focus: Python Logic & Bash Automation Only

## 1. PROJECT TAXONOMY
```text
/home/donald_trump/developer/n-cmapss-agentic-factory
├── blueprints
│   └── bayesian-rul-factory.md
├── infrastructure-setup
│   ├── docker
│   │   └── hpc-training-worker
│   │       ├── Dockerfile
│   │       ├── Dockerfile.dockerignore
│   │       ├── requirements.in
│   │       └── requirements.lock
│   ├── pyproject.toml
│   ├── README.md
│   ├── scripts
│   │   ├── artifact-synchronization.sh
│   │   ├── data-lake-ingestion.sh
│   │   ├── image-build-publish.sh
│   │   ├── pipeline-orchestrator.sh
│   │   └── worker-provisioning.sh
│   ├── src
│   │   └── infrastructure_setup
│   │       ├── compliance_ops
│   │       │   ├── dora_compliance_scraper.py
│   │       │   └── __init__.py
│   │       ├── data_logistics
│   │       │   ├── dataset_ingestion.py
│   │       │   └── __init__.py
│   │       ├── __init__.py
│   │       └── py.typed
│   └── terraform
│       ├── live
│       │   ├── _bootstrap
│       │   │   └── main.tf
│       │   └── hpc-training-env
│       │       ├── backend.tf
│       │       ├── main.tf
│       │       ├── terraform.tfvars
│       │       ├── terraform.tfvars.example
│       │       └── variables.tf
│       └── modules
│           └── ephemeral-hpc-worker
│               ├── compute.tf
│               ├── iam.tf
│               ├── outputs.tf
│               ├── scripts
│               │   └── startup.sh.tftpl
│               ├── storage.tf
│               └── variables.tf
├── manifest.yaml
├── pyproject.toml
├── README.md
├── rul-model-factory
│   ├── artifacts
│   │   └── runs
│   │       └── rul_bayesian_20260414T1122Z_cpu_hpc
│   │           ├── data
│   │           │   └── rul_bayesian_20260414T1122Z_cpu_hpc.data.parquet
│   │           ├── logs
│   │           │   └── rul_bayesian_20260414T1122Z_cpu_hpc.training.events
│   │           ├── metadata
│   │           │   ├── provenance.json
│   │           │   └── rul_bayesian_20260414T1122Z_cpu_hpc.hparams.yaml
│   │           ├── model
│   │           │   └── rul_bayesian_20260414T1122Z_cpu_hpc.model.safetensors
│   │           └── security
│   │               ├── provenance.json.cert
│   │               ├── provenance.json.sig
│   │               ├── rul_bayesian_20260414T1122Z_cpu_hpc.model.cert
│   │               └── rul_bayesian_20260414T1122Z_cpu_hpc.model.sig
│   ├── pyproject.toml
│   ├── README.md
│   └── src
│       └── rul_model_factory
│           ├── cloud_trainer
│           │   ├── core
│           │   │   ├── feature_engineering.py
│           │   │   ├── __init__.py
│           │   │   ├── parallel_execution.py
│           │   │   └── vendor_patch_engine.py
│           │   ├── execution_controller.py
│           │   ├── __init__.py
│           │   ├── logistics
│           │   │   ├── artifact_uploader.py
│           │   │   ├── __init__.py
│           │   │   └── path_resolver.py
│           │   └── security
│           │       ├── artifact_sterilizer.py
│           │       ├── cryptographic_signer.py
│           │       ├── __init__.py
│           │       └── provenance_generator.py
│           ├── __init__.py
│           ├── py.typed
│           └── vendor
│               └── __init__.py
└── uv.lock

33 directories, 61 files
```

## 2. CORE LOGIC (CODE ONLY)

### File: infrastructure-setup/scripts/artifact-synchronization.sh
```bash
#!/bin/bash
# ==============================================================================
# CLOUD ARTIFACT HARVESTER (V12.0.5)
# Project: N-CMAPSS RUL Agentic Factory
#
# Architectural Role:
#   Implements the high-performance retrieval and normalization of ML artifacts.
#   Ensures data integrity via Success-Sentinel validation and enforces a 
#   standardized directory structure for industrial-grade traceability.
#
# Technical Specifications:
#   - Retrieval Mechanism: gcloud storage rsync (Full-Fidelity Sink)
#   - Atomic Schema: Normalizes vendor paths into model/data/logs/security
#   - Discovery Logic: Dynamical resolution of the latest checkpoint run
# ==============================================================================

set -o errexit
set -o nounset
set -o pipefail

# --- CONFIGURATION ---
PROJECT_ID=$(gcloud config get-value project)
BUCKET_NAME="ncmapss-data-lake-$PROJECT_ID"
LOCAL_BASE_DIR="$(pwd)/rul-model-factory/artifacts/runs"

# --- 1. RUN DISCOVERY ---
# We look for the most recent model checkpoint to identify the active run path.
LATEST_CKPT=$(gcloud storage ls --long --recursive "gs://$BUCKET_NAME/results/**" | grep ".ckpt" | sort -k 2 -r | head -n 1 | awk '{print $3}')
if [ -z "$LATEST_CKPT" ]; then
    echo "[ERROR:Harvesting] No active runs with checkpoints detected in gs://$BUCKET_NAME/results/"
    exit 1
fi
FULL_RUN_PATH=$(echo "$LATEST_CKPT" | awk -F'/' '{print $4"/"$5"/"$6"/"}')
RUN_LEAF=$(echo "$FULL_RUN_PATH" | awk -F'/' '{print $3}')

TIMESTAMP=$(date +%Y%m%d_%H%M)
TARGET_DIR="$LOCAL_BASE_DIR/${RUN_LEAF}_$TIMESTAMP"
TEMP_DIR="$TARGET_DIR/.raw_sync"

echo "[INFO:Harvesting] Target Directory: $TARGET_DIR"

# --- 2. SUCCESS SENTINEL VALIDATION ---
SUCCESS_LOG="gs://$BUCKET_NAME/logs/ncmapss-factory-worker-*/TRAINING_SUCCESS.log"
if ! gcloud storage ls "$SUCCESS_LOG" > /dev/null 2>&1; then
    echo "[WARNING:Harvesting] Success Sentinel not detected! Downloaded artifacts may be incomplete."
fi

# --- 3. HARVESTING EXECUTION ---
mkdir -p "$TEMP_DIR"
echo "[INFO:Harvesting] Synchronizing raw artifacts from GCS..."
gcloud storage rsync -r "gs://$BUCKET_NAME/$FULL_RUN_PATH" "$TEMP_DIR" --ignore-symlinks

# --- 4. SURGICAL NORMALIZATION ---
echo "[INFO:Harvesting] Applying Architectural Normalization (V12.0.5 Schema)..."
mkdir -p "$TARGET_DIR/model" "$TARGET_DIR/data" "$TARGET_DIR/logs" "$TARGET_DIR/metadata" "$TARGET_DIR/security"

# Model Assets (Renamed for Traceability)
find "$TEMP_DIR" -maxdepth 10 -type f \( -name "*.ckpt" -o -name "*.pt" \) -exec bash -c 'mv "$1" "$2/model/${3}.model.${1##*.}"' _ {} "$TARGET_DIR" "$RUN_LEAF" \; 2>/dev/null || true

# Data & Predictions (Renamed for Traceability)
find "$TEMP_DIR" -maxdepth 10 -type f \( -name "*.parquet" -o -name "*.csv" -o -name "*.json" \) -exec bash -c 'mv "$1" "$2/data/${3}.data.${1##*.}"' _ {} "$TARGET_DIR" "$RUN_LEAF" \; 2>/dev/null || true

# Telemetry & Logs (Simplified names)
find "$TEMP_DIR" -maxdepth 10 -type f -name "events.out.tfevents.*" -exec bash -c 'mv "$1" "$2/logs/${3}.training.events"' _ {} "$TARGET_DIR" "$RUN_LEAF" \; 2>/dev/null || true

# Metadata & Configs
find "$TEMP_DIR" -maxdepth 10 -type f -name "hparams.yaml" -exec bash -c 'mv "$1" "$2/metadata/${3}.hparams.yaml"' _ {} "$TARGET_DIR" "$RUN_LEAF" \; 2>/dev/null || true

# Security Proofs (Sigstore)
find "$TEMP_DIR" -maxdepth 10 -type f \( -name "*.sig" -o -name "*.cert" \) -exec bash -c 'mv "$1" "$2/security/${3}${1##*.}"' _ {} "$TARGET_DIR" "$RUN_LEAF" \; 2>/dev/null || true

# --- 5. CLEANUP & FINALIZATION ---
rm -rf "$TEMP_DIR"

echo "------------------------------------------------------------------"
echo "HARVEST SUCCESSFUL: Artifact structure normalized."
echo "Location: $TARGET_DIR"
echo "------------------------------------------------------------------"
```

### File: infrastructure-setup/scripts/data-lake-ingestion.sh
```bash
#!/bin/bash
# ==============================================================================
# DATA INGESTION ORCHESTRATOR (V12.0.5)
# Project: N-CMAPSS RUL Agentic Factory
#
# Architectural Role:
#   Synchronizes NASA N-CMAPSS HDF5 datasets to the Cloud Data Lake.
#   Implements high-concurrency composite uploads for rapid data provisioning.
#
# Technical Specifications:
#   - Transport Mechanism: gcloud storage cp (Industrial Integrity)
#   - Safety Features: Idempotent transfers (--no-clobber)
# ==============================================================================

set -o errexit
set -o nounset
set -o pipefail

# --- CONFIGURATION ---
INPUT_PATH="${1:-data/n-cmapss-data/17. Turbofan Engine Degradation Simulation Data Set 2}"

if [[ -z "${GCP_PROJECT_ID:-}" ]]; then
    PROJECT_ID=$(gcloud config get-value project)
else
    PROJECT_ID="${GCP_PROJECT_ID}"
fi

if [[ -z "${GCS_BUCKET_NAME:-}" ]]; then
    BUCKET_NAME="ncmapss-data-lake-${PROJECT_ID}"
else
    BUCKET_NAME="${GCS_BUCKET_NAME}"
fi

# Validate source existence
if [[ ! -e "$INPUT_PATH" ]]; then
    echo "ERROR: Data source missing: $INPUT_PATH"
    exit 1
fi

# --- EXECUTION ---
echo "[INFO:Ingestion] Synchronizing $INPUT_PATH to gs://$BUCKET_NAME/raw/"

if [[ -d "$INPUT_PATH" ]]; then
    gcloud storage cp -n "$INPUT_PATH"/*.h5 "gs://${BUCKET_NAME}/raw/"
else
    gcloud storage cp -n "$INPUT_PATH" "gs://${BUCKET_NAME}/raw/$(basename "$INPUT_PATH")"
fi

if [[ $? -eq 0 ]]; then
    echo "[INFO:Ingestion] Data synchronization complete."
else
    echo "[INFO:Ingestion] ERROR: Data transfer failure."
    exit 1
fi
```

### File: infrastructure-setup/scripts/image-build-publish.sh
```bash
#!/bin/bash
# ==============================================================================
# CONTAINER PROVISIONER: BUILD & PUSH (V12.0.5)
# ==============================================================================
#
# DESCRIPTION:
#   Synchronizes the local Docker environment with the Google Artifact Registry.
#   Ensures the trainer image is compiled, tagged, and distributed before 
#   worker dispatch. Critical for ensuring identical runtime on ephemeral nodes.
#
# TECHNICAL SPECIFICATIONS:
#   - Build Context: Repository root (Surgical file manifest).
#   - Target Registry: Artifact Registry (GCP Managed).
#   - Image URI: ${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPO_ID}/cloud-trainer:latest
#   - Dependency Management: Automated UV-compilation for deterministic builds.
# ==============================================================================

set -o errexit
set -o nounset
set -o pipefail

# --- CONFIGURATION ---
REGION="us-central1"
REPO_ID="rul-factory"
IMAGE_NAME="cloud-trainer"
IMAGE_TAG="$IMAGE_NAME:latest"

if [[ -z "${GCP_PROJECT_ID:-}" ]]; then
    PROJECT_ID=$(gcloud config get-value project)
else
    PROJECT_ID="${GCP_PROJECT_ID}"
fi

FULL_IMAGE_NAME="$REGION-docker.pkg.dev/$PROJECT_ID/$REPO_ID/$IMAGE_TAG"

# Determine script context (assuming run from project root)
BASE_DIR="$(pwd)"
DOCKER_DIR="infrastructure-setup/docker/hpc-training-worker"
DOCKERFILE_PATH="$DOCKER_DIR/Dockerfile"

echo "------------------------------------------------------------------"
echo "[PROVISION] Synchronizing Container: $FULL_IMAGE_NAME"
echo "------------------------------------------------------------------"

# 1. Dependency Synchronization
# We ensure the frozen requirements.txt matches our requirements.in intent.
echo "[PROVISION] Compiling deterministic requirements via UV..."
uv pip compile "$DOCKER_DIR/requirements.in" -o "$DOCKER_DIR/requirements.lock" --python-version 3.10 --quiet

# 2. Registry Authentication
echo "[PROVISION] Authenticating with Artifact Registry..."
gcloud auth configure-docker "$REGION-docker.pkg.dev" --quiet

# 3. Industrial Build
echo "[PROVISION] Building production-grade image..."
docker build -t "$IMAGE_TAG" -f "$DOCKERFILE_PATH" .

# 4. Tagging & Deployment
echo "[PROVISION] Tagging image for remote registry..."
docker tag "$IMAGE_TAG" "$FULL_IMAGE_NAME"

echo "[PROVISION] Pushing 10GB payload to Google Cloud... (This may take a moment)"
docker push "$FULL_IMAGE_NAME"

echo "------------------------------------------------------------------"
echo "[PROVISION] SUCCESS: Image is globally available."
echo "------------------------------------------------------------------"
```

### File: infrastructure-setup/scripts/pipeline-orchestrator.sh
```bash
#!/bin/bash
# ==============================================================================
# CLOUD TRAINER ORCHESTRATOR: RUL FACTORY CORE (V12.0.6)
# Project: N-CMAPSS RUL Agentic Factory
#
# Architectural Role:
#   Central dispatch for the end-to-end Bayesian training lifecycle. 
#   Synchronizes infrastructure validation, data logistics, container 
#   provisioning, and high-performance compute (HPC) worker deployment.
#
# Technical Specifications:
#   - Resource Manager: Terraform (IAAS Lifecycle)
#   - Data Manager: GCS Ingestion (Atomic Provisioning)
#   - Compute Manager: Ephemeral GCE (Spot Instance Strategy)
#   - Result Manager: Artifact Harvesting (Structured recovery)
#   - Audit Manager: Git Metadata Collection (Provenance Tracking)
# ==============================================================================

set -o errexit
set -o nounset
set -o pipefail

# --- PATHS & CONTEXT ---
# Note: Paths are resolved relative to the orchestrator script location.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(cd "$SCRIPT_DIR/../../.." && pwd)"
MOD_DIR="$SCRIPT_DIR"
TF_DIR="$BASE_DIR/infrastructure-setup/terraform/live/gcp-rul-training"

# --- AUDIT TRACE COLLECTION ---
# Capture the calling environment state before dispatch.
export GIT_COMMIT_HASH=$(git rev-parse HEAD 2>/dev/null || echo "initial-not-committed")
echo "[INFO:Audit] Identity Trace: $GIT_COMMIT_HASH"

echo "------------------------------------------------------------------"
echo "FACTORY DISPATCH: RUL MODEL PIPELINE (V12.0.6)"
echo "------------------------------------------------------------------"

# --- PHASE 1: INFRASTRUCTURE INTEGRITY ---
echo "[INFO:Orchestration] Phase 1: Validating Cloud Resources (Terraform)..."
cd "$TF_DIR"
terraform init -reconfigure > /dev/null
terraform apply -auto-approve

# --- PHASE 2: DATA LOGISTICS ---
echo "[INFO:Orchestration] Phase 2: Ingesting Data Assets (GCS)..."
cd "$BASE_DIR"
bash "$MOD_DIR/data-lake-ingestion.sh"

# --- PHASE 2.5: CONTAINER LOGISTICS ---
echo "[INFO:Orchestration] Phase 2.5: Provisioning Factory Image..."
bash "$MOD_DIR/image-build-publish.sh"

# --- PHASE 3: WORKER DISPATCH ---
echo "[INFO:Orchestration] Phase 3: Launching Ephemeral Training Worker..."
bash "$MOD_DIR/worker-provisioning.sh"

echo "------------------------------------------------------------------"
echo "MISSION DISPATCHED: Worker active. Monitor logs via GCE console."
echo "------------------------------------------------------------------"

# --- PHASE 4: ARTIFACT HARVESTING (Post-Execution Sink) ---
echo "[INFO:Orchestration] Phase 4: Harvesting Model Artifacts..."
# Note: This can be run independently if orchestration was interrupted.
bash "$MOD_DIR/artifact-synchronization.sh"

echo "------------------------------------------------------------------"
echo "ORCHESTRATION COMPLETE: End-to-end cycle finalized."
echo "------------------------------------------------------------------"
```

### File: infrastructure-setup/scripts/worker-provisioning.sh
```bash
#!/bin/bash
# ==============================================================================
# WORKER DISPATCH ORCHESTRATOR (V12.0.6)
# Project: N-CMAPSS RUL Agentic Factory
#
# Architectural Role:
#   Provisions high-performance GCE Compute instances for ephemeral HPC training.
#   Dynamically resolves infrastructure blueprints via metadata filtering.
#
# Technical Specifications:
#   - Runtime: GCE (Project C2D HPC Quota)
#   - Blueprint: Automated resolution of 'ephemeral-train-template-*'
#   - Lifecycle: Ephemeral (Self-terminating cluster nodes)
#   - Audit: Metadata injection for Git Integrity (V12.0.6)
# ==============================================================================

set -e

# --- 1. Environment Resolution ---
if [[ -z "${GCP_PROJECT_ID:-}" ]]; then
    PROJECT_ID=$(gcloud config get-value project)
else
    PROJECT_ID="${GCP_PROJECT_ID}"
fi

# Audit Trace Propagation: Ensure the calling environment has the hash.
GIT_COMMIT_HASH="${GIT_COMMIT_HASH:-unknown-audit-fail}"

REGION="us-central1"
ZONE="${REGION}-a"
INSTANCE_NAME="ncmapss-factory-worker-$(date +%Y%m%d-%H%M)"

echo "[INFO:Provisioning] Resolving latest high-performance compute blueprint..."
LATEST_TEMPLATE=$(gcloud compute instance-templates list \
    --filter="name ~ ^ephemeral-train-template-" \
    --sort-by="~creationTimestamp" \
    --limit=1 \
    --format="value(name)")

if [[ -z "$LATEST_TEMPLATE" ]]; then
    echo "[INFO:Provisioning] ERROR: No compute template found with prefix 'ephemeral-train-template-'"
    exit 1
fi

echo "[INFO:Provisioning] Selected Template: ${LATEST_TEMPLATE}"
echo "[INFO:Provisioning] Initializing worker: ${INSTANCE_NAME}"

# --- 2. Worker Dispatch ---
# Launching the ephemeral HPC node from the dynamically resolved template.
# We inject the Git commit hash into metadata for capture by the internal Compliance Controller.
gcloud compute instances create "${INSTANCE_NAME}" \
    --project="${PROJECT_ID}" \
    --zone="${ZONE}" \
    --source-instance-template="${LATEST_TEMPLATE}" \
    --metadata="git-commit-hash=${GIT_COMMIT_HASH}"

echo ""
echo "[INFO:Lifecycle] SUCCESS: Worker ${INSTANCE_NAME} dispatched."
echo "[INFO:Lifecycle] Telemetry: gcloud compute ssh --zone=${ZONE} ${INSTANCE_NAME} --command='sudo journalctl -u google-startup-scripts.service -f'"
echo ""
```

### File: infrastructure-setup/src/infrastructure_setup/compliance_ops/dora_compliance_scraper.py
```python
"""
DORA Regulatory Compliance Synchronization Utility.

This module automates the extraction and compilation of the Digital Operational 
Resilience Act (DORA) articles from the official online repository. It parses 
the legislative structure (Chapters, Sections, Articles), scrapes the content, 
and performs an automated synchronization of compliance artifacts.

Workflow:
1. Fetch the main index page to map the document structure.
2. Recursively scrape preamble and article content.
3. Consolidate data into a centralized data directory.
4. Log all operations for auditability.
"""

import os
import datetime
import httpx
from selectolax.parser import HTMLParser
import time
import re
from urllib.parse import urljoin
from loguru import logger
from rich.progress import Progress, SpinnerColumn, TextColumn, BarColumn, TaskProgressColumn, TimeRemainingColumn
from pathlib import Path

# Configuration constants
BASE_URL = "https://www.digital-operational-resilience-act.com/"
INDEX_URL = urljoin(BASE_URL, "DORA_Articles.html")

# Path detection for workspace-relative data and log storage.
# Resolved relative to the script location within the package structure.
PROJECT_ROOT = Path(__file__).resolve().parents[3]
DATA_DIR = PROJECT_ROOT / "data"

# Data output destination for compliance documents.
OUTPUT_FILE = DATA_DIR / "compliance" / "DORA" / "dora.txt"

# Infrastructure-centric logging (DORA Art. 12 compliance).
INFRA_DIR = PROJECT_ROOT / "infrastructure-setup"
LOG_DIR = INFRA_DIR / "data" / "logs"
LOG_FILENAME = f"dora_sync_{datetime.datetime.utcnow().strftime('%Y%m%dT%H%M%SZ')}.log"
LOG_FILE = LOG_DIR / LOG_FILENAME

# Ensure organizational hierarchy in the file system.
OUTPUT_FILE.parent.mkdir(parents=True, exist_ok=True)
LOG_DIR.mkdir(parents=True, exist_ok=True)

# Logger initialization targeting the infra setup logs.
logger.remove()
logger.add(str(LOG_FILE), level="INFO", format="{time:YYYY-MM-DD HH:mm:ss} | {level} | {message}")

def fetch_page(url, retries=3, backoff=5.0):
    """
    Retrieves HTML content from a specific URL with built-in retry logic.
    
    Handles network timeouts, HTTP errors, and implements an exponential 
    backoff strategy for 429 (Rate Limit) responses.
    
    Args:
        url (str): Target URL to fetch.
        retries (int): Maximum number of retry attempts.
        backoff (float): Initial wait time in seconds between retries.
        
    Returns:
        str: Raw HTML content or None if retrieval fails after all retries.
    """
    headers = {
        "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36"
    }
    for i in range(retries):
        logger.info(f"Fetching: {url} (Attempt {i+1})")
        try:
            response = httpx.get(url, headers=headers, follow_redirects=True, timeout=30.0)
            if response.status_code == 429:
                wait_time = backoff * (2 ** i)
                logger.warning(f"Rate limited (429) at {url}. Waiting {wait_time}s...")
                time.sleep(wait_time)
                continue
            response.raise_for_status()
            logger.info(f"Successfully fetched {url}")
            return response.text
        except Exception as e:
            logger.error(f"Error fetching {url}: {e}")
            if i < retries - 1:
                time.sleep(backoff)
            continue
    return None

def scrape_content(url, item_type="article"):
    """
    Parses and cleans the main text body from a specific DORA article page.
    
    Utilizes selectolax CSS selectors to identify legislative text blocks
    while filtering out navigation links, footers, and repetitive metadata.
    
    Args:
        url (str): URL of the specific article or preamble part.
        item_type (str): Categorization for parsing logic (article/preamble).
        
    Returns:
        str: Sanitized plain text content.
    """
    html = fetch_page(url)
    if not html:
        return "ERROR: Could not fetch content."
    
    tree = HTMLParser(html)
    body = tree.body
    if not body:
        return ""
        
    text_blocks = []
    started = False
    start_keywords = ["Article ", "Preamble "]
    
    for node in body.css('p, div, h1, h2, h3, h4, li'):
        text = node.text().strip()
        if not text:
            continue
            
        # Stop indicators to prevent scraping site-wide footers.
        if text.startswith("Note: This is the final text") or text.startswith("Articles, Digital Operational Resilience Act"):
            break
            
        if any(text.startswith(kw) for kw in start_keywords):
            started = True
            
        if started:
            # deduplication logic for nested elements common in the source HTML.
            if text_blocks and text in text_blocks[-1]:
                continue
            if text_blocks and text_blocks[-1] in text:
                text_blocks[-1] = text
                continue
            text_blocks.append(text)
    
    return "\n\n".join(text_blocks)

def main():
    """
    Orchestrates the end-to-end compliance synchronization pipeline.
    
    Includes UI progress tracking via Rich, document structure discovery, 
    sequential content fetching, and deterministic artifact generation.
    """
    logger.info("Starting DORA Compliance Synchronization (Infrastructure Internal)")
    logger.info(f"Project Root: {PROJECT_ROOT}")
    logger.info(f"Output File: {OUTPUT_FILE}")
    
    with Progress(
        SpinnerColumn(),
        TextColumn("[progress.description]{task.description}"),
        BarColumn(),
        TaskProgressColumn(),
        TimeRemainingColumn(),
        transient=True,
        expand=True
    ) as progress:
        
        main_task = progress.add_task("[cyan]Initializing...", total=None)
        
        index_html = fetch_page(INDEX_URL)
        if not index_html:
            logger.critical("Failed to fetch index page. Aborting.")
            progress.update(main_task, description="[red]Failed to fetch index.")
            return

        tree = HTMLParser(index_html)
        
        parts = []
        parts.append("Digital Operational Resilience Act (DORA)")
        parts.append(datetime.datetime.now().strftime("%Y-%m-%d"))
        parts.append("")
        
        progress.update(main_task, description="[yellow]Parsing structure...")
        
        raw_structure = []
        body = tree.body
        
        # Discover Document Hierarchy
        for node in body.css('p, div, b, strong, h1, h2, h3, h4'):
            text = node.text().strip()
            if not text: continue
            
            if text.startswith("Note: This is the final text"):
                break

            header_match = re.match(r'^(CHAPTER [IVXLCDM]+|Section [IVXLCDM]+|Chapter [IVXLCDM]+), (.*)', text)
            if header_match:
                if not raw_structure or raw_structure[-1].get('text') != text:
                    raw_structure.append({'type': 'header', 'text': text})
                    continue

            for link in node.css('a'):
                href = link.attributes.get('href', '')
                link_text = link.text().strip()
                if not href: continue
                
                is_article = "Article_" in href and link_text.startswith("Article ")
                is_preamble = "Preamble_" in href and link_text.startswith("Preamble ")
                
                if is_article or is_preamble:
                    full_href = urljoin(BASE_URL, href)
                    stype = 'article' if is_article else 'preamble'
                    if not raw_structure or raw_structure[-1].get('href') != full_href:
                        raw_structure.append({'type': stype, 'text': link_text, 'href': full_href})

        # Process structure and handle multi-chapter links
        final_structure = []
        seen_links = set()
        pending_headers = []
        for item in raw_structure:
            if item['type'] == 'header':
                pending_headers.append(item)
            else:
                if item['href'] not in seen_links:
                    final_structure.extend(pending_headers)
                    pending_headers = []
                    final_structure.append(item)
                    seen_links.add(item['href'])

        parts.append("## Contents\n")
        for item in final_structure:
            if item['type'] == 'header':
                prefix = "###" if "CHAPTER" in item['text'].upper() else "####"
                parts.append(f"{prefix} {item['text']}")
            else:
                parts.append(f"- {item['text']}")
        parts.append("\n---\n")
        
        total_items = len([i for i in final_structure if i['type'] != 'header'])
        progress.update(main_task, description=f"[green]Scraping {total_items} items...", total=total_items, completed=0)
        
        # Loop through discovered items and scrape actual text
        processed_count = 0
        for item in final_structure:
            if item['type'] == 'header':
                h_level = "##" if "CHAPTER" in item['text'].upper() else "###"
                parts.append(f"\n{h_level} {item['text']}\n")
            else:
                processed_count += 1
                progress.update(main_task, description=f"[cyan]Scraping {item['text'][:30]}...")
                
                content = scrape_content(item['href'], item['type'])
                parts.append(f"#### {item['text']}\n")
                
                lines = content.split('\n\n')
                if lines and (lines[0].startswith("Article ") or lines[0].startswith("Preamble ")):
                    content = "\n\n".join(lines[1:])
                
                parts.append(content)
                parts.append("\n")
                
                progress.update(main_task, advance=1)
                time.sleep(1.2) # Ethics pause to respect server rate limits

        progress.update(main_task, description="[bold green]Success! Extraction complete.")

    # Save compiled data
    with open(OUTPUT_FILE, "w", encoding="utf-8") as f:
        f.write("\n".join(parts))
    
    logger.info(f"Pipeline finished. Data artifact saved to: {OUTPUT_FILE}")

if __name__ == "__main__":
    from rich.console import Console
    console = Console()
    try:
        main()
    except KeyboardInterrupt:
        logger.warning("Scraping interrupted by user.")
        console.print("\n[bold yellow]! [white]Scraping cancelled by user. Progress not saved.[/white][/bold yellow]")
    except Exception as e:
        logger.exception("A critical error occurred in DORA pipeline")
        console.print(f"\n[bold red]X Fatal Error:[/bold red] {e}")
```

### File: infrastructure-setup/src/infrastructure_setup/compliance_ops/__init__.py
```python
```

### File: infrastructure-setup/src/infrastructure_setup/data_logistics/dataset_ingestion.py
```python
"""
NASA N-CMAPSS Dataset Ingestion and Provisioning Utility.

This utility automates the acquisition and preparation of the N-CMAPSS 
Turbofan Engine Degradation Simulation dataset. It supports both remote 
downloading from S3/NASA repositories and local ZIP processing, including 
recursive extraction of nested archives and atomic directory deployment.

Key Features:
- Streaming downloads with progress tracking via Rich.
- Automated handling of nested ZIP structures.
- Atomic swap deployment to prevent corrupted dataset states.
- Industrial Logging: Automated ISO-standard audit trail generation.
- Centralized audit logging in the infrastructure data tree.
"""

import os
import shutil
import zipfile
import datetime
import argparse
from pathlib import Path
from urllib.parse import urljoin
import httpx
from loguru import logger
from rich.progress import Progress, SpinnerColumn, TextColumn, BarColumn, TaskProgressColumn, TimeRemainingColumn, DownloadColumn, TransferSpeedColumn

# Configuration constants
DATASET_URL = "https://phm-datasets.s3.amazonaws.com/NASA/17.+Turbofan+Engine+Degradation+Simulation+Data+Set+.zip"

# Path resolution for workspace-standard data storage.
PROJECT_ROOT = Path(__file__).resolve().parents[4]
DATA_DIR = PROJECT_ROOT / "data"

# Unified target directory for N-CMAPSS artifacts.
TARGET_DIR = DATA_DIR / "n-cmapss-data" / "17. Turbofan Engine Degradation Simulation Data Set 2"
TMP_DIR = DATA_DIR / ".tmp_dataset_ingestion"

# Infrastructure-centric logging (DORA-compliant naming).
INFRA_DIR = PROJECT_ROOT / "infrastructure-setup"
LOG_DIR = INFRA_DIR / "data" / "logs"
LOG_FILE = LOG_DIR / f"dataset_ingestion_{datetime.datetime.utcnow().strftime('%Y%m%dT%H%M%SZ')}.log"

# Directory initialization and logging setup.
LOG_DIR.mkdir(parents=True, exist_ok=True)
logger.remove()
logger.add(str(LOG_FILE), level="INFO", format="{time:YYYY-MM-DD HH:mm:ss} | {level} | {message}")

def download_file(url: str, dest_path: Path, progress: Progress):
    """
    Downloads a large file using streaming to minimize memory footprint.
    
    Args:
        url (str): Remote URL of the dataset archive.
        dest_path (Path): Local destination for the raw ZIP.
        progress (Progress): Rich progress object for UI feedback.
        
    Raises:
        RuntimeError: If the HTTP response is not successful.
    """
    logger.info(f"Starting download from: {url}")
    
    with httpx.stream("GET", url, follow_redirects=True, timeout=None) as response:
        if response.status_code != 200:
            logger.error(f"Failed to download. Status: {response.status_code}")
            raise RuntimeError(f"Download failed with status {response.status_code}")
        
        total = int(response.headers.get("Content-Length", 0))
        task_id = progress.add_task("[cyan]Downloading NASA Dataset...", total=total)
        
        with open(dest_path, "wb") as f:
            for chunk in response.iter_bytes(chunk_size=1024 * 1024):
                f.write(chunk)
                progress.update(task_id, advance=len(chunk))
    
    logger.info(f"Download completed: {dest_path}")

def extract_nested_zips(directory: Path, progress: Progress):
    """
    Scans for and recursively extracts nested ZIP files within a directory.
    
    Datasets often come with internal sub-archives (e.g., individual flight 
    data ZIPs). This function flattens or extracts them in place to ensure 
    raw HDF5/CSV access.
    
    Args:
        directory (Path): Root directory for recursive scanning.
        progress (Progress): UI progress tracker.
    """
    zip_files = list(directory.rglob("*.zip"))
    if not zip_files:
        return

    task_id = progress.add_task("[yellow]Extracting nested archives...", total=len(zip_files))
    for zip_path in zip_files:
        logger.info(f"Extracting nested archive: {zip_path}")
        progress.update(task_id, description=f"[yellow]Extracting {zip_path.name}...")
        
        extract_to = zip_path.parent
        try:
            with zipfile.ZipFile(zip_path, 'r') as zip_ref:
                zip_ref.extractall(extract_to)
            zip_path.unlink() # Cleanup archive after successful extraction
            logger.info(f"Successfully extracted and removed nested zip: {zip_path}")
        except Exception as e:
            logger.error(f"Failed to extract nested zip {zip_path}: {e}")
        
        progress.update(task_id, advance=1)

def main():
    """
    Main orchestration logic for data loading.
    
    Handles argument parsing, temporary workspace setup, acquisition phase, 
    extraction phase, and atomic deployment to the final data directory.
    """
    parser = argparse.ArgumentParser(description="NASA N-CMAPSS Dataset Loader")
    parser.add_argument("--local", type=str, help="Path to a local ZIP file to extract instead of downloading")
    args = parser.parse_args()

    logger.info("Starting Dataset Ingestion Cycle")
    DATA_DIR.mkdir(parents=True, exist_ok=True)
    
    if TMP_DIR.exists():
        shutil.rmtree(TMP_DIR)
    TMP_DIR.mkdir(parents=True)

    try:
        with Progress(
            SpinnerColumn(),
            TextColumn("[progress.description]{task.description}"),
            BarColumn(bar_width=40),
            DownloadColumn(),
            TransferSpeedColumn(),
            TaskProgressColumn(),
            TimeRemainingColumn(),
            transient=True
        ) as progress:
            
            zip_to_extract = None
            
            # Phase 1: Data Acquisition (Remote download or Local file)
            if args.local:
                local_zip = Path(args.local).resolve()
                if not local_zip.exists():
                    logger.error(f"Local file not found: {local_zip}")
                    raise FileNotFoundError(f"Local file not found: {local_zip}")
                logger.info(f"Using local file for extraction: {local_zip}")
                zip_to_extract = local_zip
            else:
                zip_temp_file = TMP_DIR / "dataset_acquisition_raw.zip"
                download_file(DATASET_URL, zip_temp_file, progress)
                zip_to_extract = zip_temp_file

            # Phase 2: Hierarchical Extraction
            logger.info(f"Extracting archive: {zip_to_extract}")
            extract_task = progress.add_task("[green]Extracting archives...", total=None)
            
            extract_content_dir = TMP_DIR / "extracted_content"
            extract_content_dir.mkdir(exist_ok=True)
            
            with zipfile.ZipFile(zip_to_extract, 'r') as zip_ref:
                zip_ref.extractall(extract_content_dir)
            
            extract_nested_zips(extract_content_dir, progress)
            progress.update(extract_task, description="[green]Extraction complete.")
            
            # Phase 3: Atomic Deployment
            # Ensures that TARGET_DIR is only updated if extraction succeeded.
            logger.info("Performing safe deployment...")
            
            if TARGET_DIR.exists():
                logger.info(f"Removing old target directory: {TARGET_DIR}")
                shutil.rmtree(TARGET_DIR)
            
            # Handle root directory ambiguity in ZIP files
            inner_dirs = [d for d in extract_content_dir.iterdir() if d.is_dir()]
            if len(inner_dirs) == 1:
                 shutil.move(str(inner_dirs[0]), str(TARGET_DIR))
            else:
                 shutil.move(str(extract_content_dir), str(TARGET_DIR))
            
            logger.info(f"Successfully deployed N-CMAPSS dataset to: {TARGET_DIR}")

    except Exception as e:
        logger.exception("Critical error during N-CMAPSS data loading")
        print(f"\n[bold red]Fatal Error:[/bold red] {e}")
    finally:
        if TMP_DIR.exists():
            shutil.rmtree(TMP_DIR)

if __name__ == "__main__":
    from rich.console import Console
    console = Console()
    try:
        main()
    except KeyboardInterrupt:
        logger.warning("Process interrupted by user.")
        console.print("\n[bold yellow]! [white]Operation cancelled by user. Cleaning up...[/white][/bold yellow]")
    except Exception as e:
        logger.exception("A critical error occurred in N-CMAPSS loader")
        console.print(f"\n[bold red]X Fatal Error:[/bold red] {e}")
    finally:
        if TMP_DIR.exists():
            shutil.rmtree(TMP_DIR)
```

### File: infrastructure-setup/src/infrastructure_setup/data_logistics/__init__.py
```python
```

### File: infrastructure-setup/src/infrastructure_setup/__init__.py
```python
def hello() -> str:
    return "Hello from infrastructure-setup!"
```

### File: rul-model-factory/src/rul_model_factory/cloud_trainer/core/feature_engineering.py
```python
"""
N-CMAPSS Data Preparation & Ingestion Utility (V12.0.5).

This module acts as the automated data provisioning layer for the RUL Factory.
It manages the transformation of raw NASA N-CMAPSS HDF5 datasets into high-speed 
Parquet and LMDB formats, optimized for tensor-heavy training workloads.

Architectural Roles:
    - Automated Cloud Acquisition: Synchronizes missing datasets from GCS 
      'raw/' storage to local or containerized scratch disks.
    - Vendor Normalization: Uses the 'industrial_compliance_controller' to 
      unify directory structures between the local environment and the 
      original research code.
    - Asset Generation: Triggers multi-stage preprocessing (Parquet/LMDB) 
      to provide low-latency I/O during the Bayesian training phase.
"""

import sys
import os
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
from google.cloud import storage

# Configure system paths to allow imports from our internal modules and vendored packages.
root_dir = Path(__file__).resolve().parents[4]
src_path = root_dir / "rul-model-factory" / "src"
if str(src_path) not in sys.path:
    sys.path.insert(0, str(src_path))

from rul_model_factory.cloud_trainer.compliance_execution_controller import setup_paths, apply_patches

def ensure_data_locally(data_path: Path, dataset_name: str) -> None:
    """
    Implements a dynamic data provisioning strategy for large-scale assets.
    
    Checks for the presence of the HDF5 source on the local filesystem. 
    If absent, it performs an authenticated download from the project's 
    GCS data lake, ensuring the trainer has immediate access to binary assets without 
    manual intervention.

    Args:
        data_path (Path): Target directory for the raw HDF5 storage.
        dataset_name (str): Canonical name of the NASA dataset (e.g., 'N-CMAPSS_DS02-006').

    Returns:
        None
    """
    local_file = data_path / f"{dataset_name}.h5"
    if local_file.exists():
        print(f"[INFO:Ingestion] Local dataset found: {local_file}")
        return

    print(f"[INFO:Ingestion] Local dataset NOT found. Attempting GCS download for {dataset_name}...")
    
    project_id = os.getenv("GCP_PROJECT_ID", "de-zoomcamp-2026-485615")
    bucket_name = f"ncmapss-data-lake-{project_id}"
    blob_path = f"raw/{dataset_name}.h5"
    
    try:
        client = storage.Client()
        bucket = client.bucket(bucket_name)
        blob = bucket.blob(blob_path)
        
        data_path.mkdir(parents=True, exist_ok=True)
        print(f"[INFO:Ingestion] Downloading gs://{bucket_name}/{blob_path} to {local_file}")
        blob.download_to_filename(str(local_file))
        print(f"[INFO:Ingestion] Download complete.")
    except Exception as e:
        print(f"[INFO:Ingestion] ERROR: Failed to acquire data from GCS: {e}")
        print(f"[INFO:Ingestion] Ensure 'gs://{bucket_name}/{blob_path}' exists and permissions are correct.")
        sys.exit(1)

def main():
    """
    Main execution flow for data preparation.
    
    1. Sets up system-wide paths for HDF5 source and processed output.
    2. Ensures raw data is present locally (via GCS if necessary).
    3. Overrides vendor defaults to point to the local 'data/processed' directory.
    4. Patches the vendored preprocessing module to target specific NASA datasets.
    5. Triggers the generation of Parquet files and LMDB databases.
    """
    config = setup_paths()
    
    # Context check: the setup_paths logic uses DATA_DIR which resolved to 
    # root/data/n-cmapss-data/... inside the shim logic. 
    # We ensure the parent directory exists and data is available.
    dataset_name = "N-CMAPSS_DS02-006"
    ensure_data_locally(Path(config["data_path"]), dataset_name)
    
    # Canonical processed data path (within the factory app structure)
    target_processed_path = root_dir / "rul-model-factory" / "data" / "processed"
    target_processed_path.mkdir(parents=True, exist_ok=True)
    config["out_path"] = str(target_processed_path)
    
    print(f"[INFO:Ingestion] Source HDF5 path: {config['data_path']}")
    print(f"[INFO:Ingestion] Target Processed path: {config['out_path']}")

    # Apply shim patches to the vendored bayesrul code
    with apply_patches(config):
        import bayesrul.bayesrul.ncmapss.generate_files as gen_files
        gen_files.ncmapss_files = [dataset_name]
        
        print(f"[INFO:Ingestion] Initializing Parquet and LMDB generation for {dataset_name}...")
        
        import bayesrul.bayesrul.ncmapss.preprocessing as prep
        
        # Define processing parameters. 
        # Note: skip_obs is set to 10 for rapid training phase.
        args = SimpleNamespace(
            out_path = config["out_path"],
            test_path = os.path.join(config["out_path"], "tests"),
            validation = 0.10,
            files = [dataset_name],
            subdata = ['X_s', 'A'],
            moving_avg=False, 
            win_length=30,  
            win_step=10, 
            skip_obs=10, 
            bits=32,
        )

        prep.generate_parquet(args)
        prep.generate_lmdb(args)
        
        print(f"[INFO:Ingestion] COMPLETE: Assets are ready in {config['out_path']}")

if __name__ == "__main__":
    main()
```

### File: rul-model-factory/src/rul_model_factory/cloud_trainer/core/__init__.py
```python
```

### File: rul-model-factory/src/rul_model_factory/cloud_trainer/core/parallel_execution.py
```python
"""
Bayesrul Parallel Processing Engine (V12.0.5).

This module provides isolated worker functions for multi-core data preprocessing.
By defining these workers in a separate module, we ensure compatibility with 
Python's 'multiprocessing' pickling requirements, specifically bypassing 
attribute lookup failures encountered when using 'runpy' with non-package modules.
"""

import os
from pathlib import Path

def preprocessing_worker(task_data):
    """
    Performs asynchronous feature extraction and scaling metadata computation.

    This worker is designed to run in a subprocess. It performs local 
    file extraction, filters the required sensor columns, and computes 
    weighted statistical aggregates for global standardization.

    Args:
        task_data (tuple): A tuple containing:
            - filename (str): The name of the HDF5 file to process.
            - data_path (str/Path): Root directory containing the raw datasets.
            - typ (numpy.dtype): The numeric type for data extraction (float32/64).
            - args_subdata (list): List of sensor subsets to extract (e.g., ['X_s', 'A']).
            - args_validation (float): The validation split ratio.

    Returns:
        tuple: A triplet containing:
            - column_sums (pd.Series): Sum of values for each feature column.
            - total_count (int): Total number of observations in the file.
            - column_list (list): List of feature column names discovered.
    """
    # Deferred import to ensure the vendor environment is fully initialized in the worker process.
    import bayesrul.ncmapss.preprocessing as bp
    filename, data_path, typ, args_subdata, args_validation = task_data
    
    # Path Consistency: verify the infrastructure layer pre-loaded the required assets.
    filepath = os.path.join(data_path, filename)
    if not os.path.exists(filepath):
        raise FileNotFoundError(f"[ERROR:Preflight] Required dataset missing: {filepath}. Verify infrastructure provisioning.")

    # Extract validation-ready dataframes using the vendor's extraction logic.
    train, _, _ = bp.extract_validation(
        filepath=filepath, 
        typ=typ, 
        vars=args_subdata, 
        validation=args_validation
    )
    
    # Filter out technical columns (unit, cycle, etc.) to focus on sensor physics.
    cols = train.columns[~(train.columns.str.contains('unit|cycle|Fc|hs|rul'))]
    
    return train[cols].sum().values, train[cols].var().values * len(train), len(train), list(cols)

def parquet_worker(task_data):
    """
    Parallel worker for the 'generate_parquet' computation phase.
    Handles simultaneous remote acquisition, extraction, and parquet serialization.

    Args:
        task_data (tuple): Contains all metadata, configurations, and 
                         pre-computed scalers for standardization.
    """
    import bayesrul.ncmapss.preprocessing as bp
    import pandas as pd
    import re
    (filename, data_path, typ, subdata, validation, 
     moving_avg, columns, mean, std) = task_data
    
    # Path Consistency Check: Enforce data locality for high-throughput I/O.
    filepath = os.path.join(data_path, filename)
    if not os.path.exists(filepath):
        raise FileNotFoundError(f"[ERROR:Preflight] Required dataset missing: {filepath}")
    
    # Extraction
    train, val, test = bp.extract_validation(
        filepath=filepath,
        typ=typ,
        vars=subdata,
        validation=validation,
    )
    
    match = re.search(r'DS[0-9]{2}', filename)
    short_name = match[0] if match else filename

    # Apply Moving Average Logic (consistent with vendor defaults)
    if moving_avg:
        for df in [train, val, test]:
            if isinstance(df, pd.DataFrame) and not df.empty:
                saved_cols = df[['unit', 'cycle', 'Fc', 'rul']]
                df_proc = df.drop(columns=['Fc', 'rul']).groupby(['unit', 'cycle']).transform(lambda x: x.rolling(10, 1).mean())
                for col in df_proc.columns:
                    df[col] = df_proc[col]
    
    # Global Scaling
    for df in [train, val, test]:
        if isinstance(df, pd.DataFrame) and not df.empty:
            df[columns] -= mean
            df[columns] /= std

    # Persistence to Storage
    parquet_path = Path(data_path, "parquet")
    parquet_path.mkdir(exist_ok=True)
    
    for df, prefix in zip([train, val, test], ["train", "val", "test"]):
        if isinstance(df, pd.DataFrame) and not df.empty:
            df.to_parquet(f"{parquet_path}/{prefix}_{short_name}.parquet", engine="pyarrow")
    
    return short_name
```

### File: rul-model-factory/src/rul_model_factory/cloud_trainer/core/vendor_patch_engine.py
```python
"""
CORE DOMAIN: Vendor Patching & Execution Shim (V12.1.0)
ROLE: Runtime interception and adaptation of the research code.

This is the 'Hacker Department'. It contains all monkeypatching and 
environment shims required to enforce industrial constraints on the 
original 'bayesrul' research codebase without modifying its source.
"""

import os
import sys
import runpy
import argparse
import multiprocessing
import numpy as np
from pathlib import Path
from unittest.mock import patch
from concurrent.futures import ProcessPoolExecutor
from tqdm import tqdm

import torch
import pytorch_lightning as pl

# Relative import for internal workers
from .parallel_execution import preprocessing_worker, parquet_worker

def apply_runtime_patches(paths):
    """
    Implements the 'Surgical Interception' strategy for runtime path decoupling.
    
    Patches 'argparse' to redirect hardcoded vendor I/O defaults to 
    infrastructure-managed secure directories. This ensures environment 
    portability across local development and Cloud Compute instances.

    Args:
        paths (SimpleNamespace): Formal mapping of redirected filesystem targets.
    """
    original_add_argument = argparse.ArgumentParser.add_argument

    def patched_add_argument(self, *args, **kwargs):
        # Intercept and redirect data path CLI argument.
        if '--data-path' in args or 'data_path' in args:
            if 'default' in kwargs:
                old_val = kwargs['default']
                kwargs['default'] = str(paths.data_path)
                print(f"[INFO:Orchestration] Redirected data_path: {old_val} -> {kwargs['default']}")
        
        # Intercept and redirect output storage path CLI argument.
        if any(opt in args for opt in ['--out-path', 'out_path', '--out-dir', 'out_dir']):
            if 'default' in kwargs:
                old_val = kwargs['default']
                kwargs['default'] = str(paths.results_path)
                print(f"[INFO:Orchestration] Redirected out_path:  {old_val} -> {kwargs['default']}")
                
        return original_add_argument(self, *args, **kwargs)

    # Return the patch object for use in a context manager
    return patch('argparse.ArgumentParser.add_argument', patched_add_argument)

def execute_vendor_module(module_name: str, paths):
    """
    Orchestrates the patched execution of a vendor submodule.
    
    Args:
        module_name (str): Dot-notation identifier for the target bayesrul 
            execution module (e.g., 'ncmapss.train_model').
        paths (SimpleNamespace): System-wide path context.
    """
    # 1. Detection of CPU/GPU mode via CLI telemetry
    is_cpu_mode = False
    for i, arg in enumerate(sys.argv):
        if arg == '--GPU' and i + 1 < len(sys.argv):
            try:
                if int(sys.argv[i+1]) < 0:
                    is_cpu_mode = True
                    print("[INFO:Orchestration] Computational backend redirection: Forcing CPU-mode.")
            except ValueError: pass

    # Hardware Isolation for DORA audits
    if is_cpu_mode:
        os.environ["CUDA_VISIBLE_DEVICES"] = ""
        # Force torch to think no CUDA is available
        patch('torch.cuda.is_available', return_value=False).start()

    # --- Lightning Trainer Patching ---
    original_init = pl.Trainer.__init__
    def transparent_init(self, *args, **kwargs):
        if is_cpu_mode:
            kwargs['gpus'] = None
            kwargs['devices'] = None
            kwargs['accelerator'] = 'cpu'
            print("[INFO:Orchestration] Safe CPU forced in Lightning Trainer.")
        return original_init(self, *args, **kwargs)
    pl.Trainer.__init__ = transparent_init

    # --- DataLoader Patching ---
    from torch.utils.data import DataLoader as OriginalLoader
    original_loader_init = OriginalLoader.__init__
    def patched_loader_init(self, *args, **kwargs):
        if kwargs.get('num_workers', 0) == 0:
            kwargs['num_workers'] = multiprocessing.cpu_count() // 2
            print(f"[INFO:Orchestration] High-throughput I/O initialization: n={kwargs['num_workers']}")
        return original_loader_init(self, *args, **kwargs)
    OriginalLoader.__init__ = patched_loader_init

    # --- Vendor Preprocessing Patches (Turbo Mode) ---
    import bayesrul.ncmapss.preprocessing as bp
    
    def patched_compute_scalers(args, typ, arg=""):
        print(f"[INFO:Performance] Parallel Scaler Active (Cores: {multiprocessing.cpu_count()})")
        # Use paths.data_path resolved by the resolver
        tasks = [(f, paths.data_path, typ, args.subdata, args.validation) for f in args.files]
        with ProcessPoolExecutor(max_workers=multiprocessing.cpu_count()) as executor:
            results = list(tqdm(executor.map(preprocessing_worker, tasks), total=len(args.files)))
        
        global_sum = results[0][0] * 0
        global_var_sum = results[0][1] * 0
        total_count = sum(r[2] for r in results)
        for s, v_sum, n, _ in results:
            global_sum += s
            global_var_sum += v_sum
        mean = global_sum / total_count
        std = np.sqrt(np.maximum(global_var_sum / total_count, 1e-9))
        return results[0][3], mean, std

    def patched_generate_parquet(args):
        typ = np.float32 if args.bits == 32 else np.float64
        columns, mean, std = bp.compute_scalers(args, typ)
        print(f"[INFO:Performance] Phase 2: Generating Parquets (Parallel on {multiprocessing.cpu_count()} cores)...")
        tasks = []
        for filename in args.files:
            tasks.append((
                filename, str(paths.data_path), typ, args.subdata, 
                args.validation, args.moving_avg, columns, mean, std
            ))
        with ProcessPoolExecutor(max_workers=multiprocessing.cpu_count()) as executor:
            list(tqdm(executor.map(parquet_worker, tasks), total=len(tasks)))

    # Apply patches to the base module
    bp.compute_scalers = patched_compute_scalers
    bp.generate_parquet = patched_generate_parquet
    bp.generate_unittest_subsample = lambda *a, **k: None
    
    # Force injection into cached modules for runpy visibility
    if 'bayesrul.ncmapss.preprocessing' in sys.modules:
        prep_mod = sys.modules['bayesrul.ncmapss.preprocessing']
        prep_mod.compute_scalers = patched_compute_scalers
        prep_mod.generate_parquet = patched_generate_parquet

    # --- Metrics Device Patching ---
    import bayesrul.utils.metrics
    from torch.distributions import Normal
    def patched_get_proportion_lists(y_pred, y_std, y_true, num_bins, prop_type='interval'):
        target_dev = 'cpu' if is_cpu_mode else y_true.device
        exp_proportions = torch.linspace(0, 1, num_bins, device=target_dev)
        residuals = y_pred - y_true
        normalized_residuals = (residuals.flatten() / y_std.flatten()).reshape(-1, 1)
        dist = Normal(torch.tensor([0.0], device=target_dev), torch.tensor([1.0], device=target_dev))
        if prop_type == 'interval':
            gaussian_lower_bound = dist.icdf(0.5 - exp_proportions / 2.0)
            gaussian_upper_bound = dist.icdf(0.5 + exp_proportions / 2.0)
            above_lower = (normalized_residuals >= gaussian_lower_bound)
            below_upper = (normalized_residuals <= gaussian_upper_bound)
            observed_proportions = (above_lower & below_upper).float().mean(dim=0)
        elif prop_type == 'quantile':
            observed_proportions = (normalized_residuals <= dist.icdf(exp_proportions)).float().mean(dim=0)
        else: raise NotImplementedError
        return exp_proportions, observed_proportions

    bayesrul.utils.metrics.get_proportion_lists = patched_get_proportion_lists

    # --- EXECUTION ---
    print(f"[AUDIT:Orchestration] Initializing secure barrier for vendor module: {module_name}")
    full_module_path = f"bayesrul.{module_name}"
    
    with apply_runtime_patches(paths):
        runpy.run_module(full_module_path, run_name="__main__", alter_sys=True)
```

### File: rul-model-factory/src/rul_model_factory/cloud_trainer/execution_controller.py
```python
"""
CORE DOMAIN: Execution Orchestrator & Compliance Controller (V12.1.0)
ROLE: The Conductor. High-level pipeline management.

This is the central entry point of the Cloud Trainer. It implements a 
clean Facade pattern, delegating specialized tasks to domain-specific 
sub-modules (Security, Logistics, Core).
"""

import sys
import os
from pathlib import Path

# --- Domain Imports ---
from .logistics.path_resolver import resolve_paths
from .core.vendor_patch_engine import execute_vendor_module
from .security.artifact_sterilizer import secure_checkpoints_conversion
from .security.provenance_generator import generate_provenance_manifest
from .logistics.artifact_uploader import upload_results_to_gcs

def wrap_ml_module(module_name: str):
    """
    Executes an industrial AI training cycle within a secured orchestration barrier.
    """
    # 1. Logistics: Synchronize the Factory Map
    paths = resolve_paths()
    
    # Injection of Vendor paths for the execution duration
    for p in [paths.vendor_root, paths.vendor_root / "bayesrul", paths.vendor_root / "tyxe"]:
        if str(p) not in sys.path:
            sys.path.insert(0, str(p))

    try:
        # 2. Core Execution: Patch & Run the researcher's code
        execute_vendor_module(module_name, paths)
        
        # 3. Security & Compliance (Post-Success Handshake)
        # We ensure artifacts are sterile and lineage is captured.
        secure_checkpoints_conversion(paths.results_path)
        generate_provenance_manifest(paths.results_path, paths.data_path)
        
        # 4. Logistics: Commitment to the Data Lake
        upload_results_to_gcs(paths.results_path)
        
        print(f"[AUDIT:Success] Pipeline completed for module: {module_name}")

    except Exception as e:
        # FAIL-CLOSED: Infrastructure failure must terminate execution.
        # We attempt to preserve any forensic telemetry before exit.
        if isinstance(e, SystemExit):
            # Normal termination for CLI tools, still need to finalize
            exit_code = e.code if hasattr(e, 'code') else 0
            if exit_code == 0:
                secure_checkpoints_conversion(paths.results_path)
                generate_provenance_manifest(paths.results_path, paths.data_path)
                upload_results_to_gcs(paths.results_path)
                return

        print(f"[AUDIT:Failure] Pipeline crashed: {e}")
        try:
            secure_checkpoints_conversion(paths.results_path)
            generate_provenance_manifest(paths.results_path, paths.data_path)
            upload_results_to_gcs(paths.results_path)
        except Exception as forensic_error:
            print(f"[AUDIT:Critical] Forensic capture failed: {forensic_error}")
        
        # Re-raise for the system shell to catch the error
        raise

if __name__ == "__main__":
    # Industrial Standard: Command Line Interface for the Orchestrator
    if len(sys.argv) > 1:
        target_module = sys.argv[1]
        # Remove the orchestrator-specific argument to keep sys.argv clean for patches
        sys.argv.pop(1)
        wrap_ml_module(target_module)
    else:
        print("Usage: python execution_controller.py <submodule_path> [args]")
```

### File: rul-model-factory/src/rul_model_factory/cloud_trainer/__init__.py
```python
```

### File: rul-model-factory/src/rul_model_factory/cloud_trainer/logistics/artifact_uploader.py
```python
"""
LOGISTICS DOMAIN: Cloud Artifact Synchronization (V12.1.0)
ROLE: Automated transport of verified assets to Google Cloud Storage.

This module acts as the industrial 'Courier'. It enforces a mandatory 
security handshake by calling the cryptographic signer before ingestion 
into the Cloud Data Lake.
"""

import os
from pathlib import Path
from google.cloud import storage

# Cross-Domain Dependency: Logistics calls Security for clearance.
from ..security.cryptographic_signer import sign_artifact

def upload_results_to_gcs(results_path: Path) -> None:
    """
    Manages the bit-perfect synchronization of verified assets to GCS.
    
    Implements a formal Fail-Closed transfer protocol: all critical artifacts 
    identified by extension mandates must be cryptographically signed 
    prior to ingestion into the Cloud Data Lake.

    Args:
        results_path (Path): Directory containing verified training outputs.

    Raises:
        RuntimeError: If cryptographic verification or upload integrity is compromised.
    """
    # Strict Zero-Trust policy: Project ID must be provided by the environment.
    project_id = os.environ.get("GCP_PROJECT_ID")
    if not project_id:
        raise RuntimeError("CRITICAL LOGISTICS FAILURE: GCP_PROJECT_ID environment variable is not set.")
        
    bucket_name = f"ncmapss-data-lake-{project_id}"
    
    # Ensure results_path is Path object
    results_path = Path(results_path)

    print(f"[AUDIT:Logistics] Initializing secure transfer to gs://{bucket_name}/results/...")
    
    try:
        client = storage.Client()
        bucket = client.bucket(bucket_name)
        
        # Identity-based Signing & Upload Loop
        files_processed = 0
        # We only sign heavyweight or critical meta artifacts.
        critical_extensions = {'.pt', '.ckpt', '.parquet', '.csv', '.safetensors', '.json'}
        
        for local_file in sorted(results_path.rglob("*")):
            if local_file.is_file():
                # Avoid re-signing signatures themselves
                if local_file.suffix in {'.sig', '.cert'}:
                    continue
                
                # Security Mandate: Apply cryptographic signing to critical artifacts.
                artifacts_to_upload = [local_file]
                if local_file.suffix in critical_extensions:
                    sig_path, cert_path = sign_artifact(local_file)
                    artifacts_to_upload.extend([sig_path, cert_path])
                
                for file_to_sync in artifacts_to_upload:
                    relative_path = file_to_sync.relative_to(results_path)
                    blob_path = f"results/{relative_path}"
                    
                    blob = bucket.blob(blob_path)
                    blob.upload_from_filename(str(file_to_sync))
                    files_processed += 1
        
        print(f"[AUDIT:Security] Verification complete: {files_processed} artifacts committed to storage.")
    except Exception as e:
        # FAIL-CLOSED: Infrastructure failure must terminate execution.
        error_msg = f"CRITICAL FAILURE: Artifact integrity check compromised. {e}"
        print(f"[INFO:Orchestration] {error_msg}")
        raise RuntimeError(error_msg) from e
```

### File: rul-model-factory/src/rul_model_factory/cloud_trainer/logistics/__init__.py
```python
```

### File: rul-model-factory/src/rul_model_factory/cloud_trainer/logistics/path_resolver.py
```python
"""
LOGISTICS DOMAIN: Path Resolution & Environment Context (V12.1.0)
ROLE: Centralized map of the Industrial Engine Factory filesystem.

This module is the SOLE source of truth for filesystem locations. 
It ensures bit-perfect parity between local, containerized, and HPC 
execution environments.
"""

import os
from pathlib import Path
from types import SimpleNamespace

# --- Core Anchors ---
# Current Depth: rul-model-factory/src/rul_model_factory/cloud_trainer/logistics/path_resolver.py
# parents[0]=logistics, parents[1]=cloud_trainer, parents[2]=rul_model_factory, 
# parents[3]=src, parents[4]=rul-model-factory, parents[5]=root
ROOT_DIR = Path(__file__).resolve().parents[5]

# --- Functional Nodes ---
VENDOR_ROOT = ROOT_DIR / "rul-model-factory" / "src" / "rul_model_factory" / "vendor"
ARTIFACTS_DIR = ROOT_DIR / "rul-model-factory" / "artifacts"
# New compliant data location (.workspace pattern)
DATA_DIR = ROOT_DIR / ".workspace" / "raw-telemetry"

def resolve_paths() -> SimpleNamespace:
    """
    Resolves canonical locations for raw telemetry assets and execution artifacts.

    Returns:
        SimpleNamespace: Access-optimized container for system paths.
    """
    # Enforce directory existence for artifacts
    ARTIFACTS_DIR.mkdir(parents=True, exist_ok=True)
    
    print(f"[AUDIT:Logistics] Synchronizing Factory Map at root: {ROOT_DIR}")
    
    return SimpleNamespace(
        root_dir=ROOT_DIR,
        vendor_root=VENDOR_ROOT,
        data_path=DATA_DIR,
        results_path=ARTIFACTS_DIR,
        # Helper aliases for legacy and coordination logic
        data_dir=DATA_DIR,
        results_dir=ARTIFACTS_DIR,
        # Backward compatibility with dict-based logic during migration
        out_path=ARTIFACTS_DIR
    )
```

### File: rul-model-factory/src/rul_model_factory/cloud_trainer/security/artifact_sterilizer.py
```python
"""
SECURITY DOMAIN: Artifact Sterilization & RCE Prevention (V12.1.0)
ROLE: Conversion of unsafe Pickle checkpoints to passive Safetensors.

This module acts as a quarantine buffer, ensuring that no executable 
Python objects are retained in the training artifacts. This fulfills 
the cybersecurity robustness mandates of the EU AI Act.
"""

import torch
from safetensors.torch import save_file
from pathlib import Path

def secure_checkpoints_conversion(results_path: Path) -> None:
    """
    Implements mandatory artifact sterilization to eliminate RCE vectors.
    
    Traverses artifacts to identify unsafe PyTorch Lightning checkpoints 
    (Pickle format) and distills them into passive, immutable '.safetensors'.
    Unsafe binaries are purged from the ephemeral buffer to ensure compliance 
    with EU AI Act security mandates.

    Args:
        results_path (Path): Buffer containing raw training output.
    """
    print("[AUDIT:Compliance] Executing Hardened Serialization protocol (V12.1.0)...")
    
    # Safe-Load Detection (weights_only=True available in PyTorch 1.13+)
    use_safe_load = False
    try:
        major, minor = map(int, torch.__version__.split('.')[:2])
        if (major == 1 and minor >= 13) or major >= 2:
            use_safe_load = True
    except (ValueError, AttributeError): pass

    # Ensure results_path is a Path object
    results_path = Path(results_path)

    for ckpt_file in list(results_path.rglob("*.ckpt")):
        try:
            target_file = ckpt_file.with_suffix(".safetensors")
            print(f"[INFO:Security] Neutralizing {ckpt_file.name} -> {target_file.name}")
            
            # ATOMIC DEFENSE: we attempt to restrict pickle to weights only.
            load_kwargs = {"map_location": "cpu"}
            if use_safe_load:
                load_kwargs["weights_only"] = True
                print("[INFO:Security] Safe-Load Active (weights_only=True)")
            
            checkpoint = torch.load(str(ckpt_file), **load_kwargs)
            # Extract state_dict if it's a Lightning checkpoint, otherwise take as is
            weights = checkpoint.get('state_dict', checkpoint)
            
            save_file(weights, str(target_file))
            ckpt_file.unlink()
            print(f"[INFO:Security] PURGE SUCCESSFUL: {ckpt_file.name} removed.")
        except Exception as e:
            print(f"[ERROR:Security] Hardened conversion failed for {ckpt_file.name}: {e}")
```

### File: rul-model-factory/src/rul_model_factory/cloud_trainer/security/cryptographic_signer.py
```python
"""
SECURITY DOMAIN: Cryptographic Signer & Integrity Proof (V12.1.0)
ROLE: Non-repudiable artifact signing via Sigstore/Cosign.

This module is functionally isolated from ML logic. It provides deterministic 
probative value of artifact integrity for DORA and EU AI Act compliance.
"""

import os
import subprocess
from pathlib import Path
from typing import Tuple

def sign_artifact(filepath: Path) -> Tuple[Path, Path]:
    """
    Generates non-repudiable cryptographic proof of artifact integrity.
    
    Leverages OIDC-based Workload Identity to generate ephemeral signatures 
    via Sigstore/Cosign. This establishes a verifiable link between the 
    training worker identity and the produced binary weights.

    Args:
        filepath (Path): Local artifact pending verification.

    Returns:
        Tuple[Path, Path]: References to signed metadata (.sig and .cert).

    Raises:
        RuntimeError: If identity verification or signing fails (Fail-Closed).
    """
    sig_file = filepath.with_suffix(filepath.suffix + ".sig")
    cert_file = filepath.with_suffix(filepath.suffix + ".cert")
    
    print(f"[AUDIT:Security] Generating cryptographic signature for {filepath.name}...")
    
    try:
        # Native Identity Integration: Leverage Sigstore's built-in 
        # Google Workload Identity provider.
        env = os.environ.copy()
        env["COSIGN_YES"] = "true"
        env["COSIGN_EXPERIMENTAL"] = "1"  # Required for --output-certificate
        
        # We explicitly avoid handling OIDC tokens in Python to minimize 
        # the attack surface. cosign handles the metadata handshake natively.
        subprocess.run([
            "cosign", "sign-blob",
            "--output-signature", str(sig_file),
            "--output-certificate", str(cert_file),
            str(filepath)
        ], check=True, capture_output=True, text=True, env=env)
        
        return sig_file, cert_file
    except subprocess.CalledProcessError as e:
        error_msg = f"CRITICAL SECURITY FAILURE: Signing failed for {filepath.name}. Output: {e.stderr}"
        print(f"[INFO:Security] {error_msg}")
        raise RuntimeError(error_msg) from e
```

### File: rul-model-factory/src/rul_model_factory/cloud_trainer/security/__init__.py
```python
```

### File: rul-model-factory/src/rul_model_factory/cloud_trainer/security/provenance_generator.py
```python
"""
SECURITY DOMAIN: Provenance & Regulatory Lineage (V12.1.0)
ROLE: Generation of the immutable 'Model Birth Certificate'.

This module aggregates cryptographic evidence of the training process, 
including data hashes, environment state, and software versions. It 
is the primary record for EU AI Act compliance audits.
"""

import os
import json
import hashlib
import datetime
import platform
import multiprocessing
import importlib.metadata
from pathlib import Path

def calculate_data_lineage_hash(data_path: Path) -> dict:
    """
    Establishes a cryptographically-bound anchor for the input data lineage.
    
    Computes a collective SHA-256 fingerprint for all source telemetry 
    HDF5 files. This ensures that the generated model's 'Birth Certificate' 
    is inextricably linked to the specific state of the training dataset.

    Returns:
        dict: A mapping of filenames to their respective SHA-256 digests.
    """
    print("[AUDIT:Compliance] Calculating multi-file data lineage hashes...")
    lineage = {}
    data_path = Path(data_path)
    try:
        h5_files = sorted(list(data_path.glob("*.h5")))
        if not h5_files:
            return {"status": "no-data-found"}
        
        for h5_file in h5_files:
            sha256_hash = hashlib.sha256()
            with open(h5_file, "rb") as f:
                for byte_block in iter(lambda: f.read(65536), b""):
                    sha256_hash.update(byte_block)
            lineage[h5_file.name] = sha256_hash.hexdigest()
        return lineage
    except Exception as e:
        print(f"[ERROR:Audit] Data lineage calculation failed: {e}")
        return {"error": str(e)}

def generate_provenance_manifest(results_path: Path, data_path: Path) -> None:
    """
    Formally generates the 'Model Birth Certificate' for regulatory compliance.
    
    Aggregates immutable runtime metadata (Git, Environment, Hardware) and 
    cryptographic data lineage into a structured JSON manifest. This fulfills 
    the 'Audit Manager' role mandated by industrial AI safety standards.

    FAIL-CLOSED: Any failure in provenance generation mandates immediate 
    pipeline termination to prevent the release of unverified artifacts.
    """
    print("[AUDIT:Compliance] Compiling cryptographic Model Provenance manifest...")
    
    results_path = Path(results_path)
    data_path = Path(data_path)

    try:
        manifest = {
            "factory_version": "V12.1.0",
            "audit_timestamp": datetime.datetime.utcnow().isoformat() + "Z",
            "identity": {
                "run_name": os.getenv("MODEL_NAME", "unknown_run"),
                "instance_name": platform.node(),
                "git_commit": os.getenv("GIT_COMMIT_HASH", "unknown-audit-fail")
            },
            "software_context": {
                "python_version": platform.python_version(),
                "libraries": {
                    "torch": str(importlib.metadata.version("torch")),
                    "pytorch_lightning": str(importlib.metadata.version("pytorch-lightning")),
                    "safetensors": str(importlib.metadata.version("safetensors"))
                }
            },
            "hardware_context": {
                "system": platform.system(),
                "processor": platform.processor(),
                "cpu_count": multiprocessing.cpu_count()
            },
            "data_lineage": calculate_data_lineage_hash(data_path)
        }

        manifest_path = results_path / "provenance.json"
        with open(manifest_path, "w") as f:
            json.dump(manifest, f, indent=4)
        
        if manifest["identity"]["git_commit"] == "unknown-audit-fail":
            raise RuntimeError("CRITICAL LOGISTICS FAILURE: Missing GIT_COMMIT_HASH.")
            
        print(f"[INFO:Security] PROVENANCE SUCCESS: {manifest_path.name} generated.")
        
    except Exception as e:
        error_msg = f"CRITICAL AUDIT FAILURE: Provenance generation failed. {e}"
        print(f"[INFO:Security] {error_msg}")
        raise RuntimeError(error_msg) from e
```

### File: rul-model-factory/src/rul_model_factory/__init__.py
```python
def hello() -> str:
    return "Hello from rul-model-factory!"
```

### File: rul-model-factory/src/rul_model_factory/vendor/__init__.py
```python
```

