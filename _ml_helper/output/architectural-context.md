# ARCHITECTURAL CONTEXT: INDUSTRIAL COMPLIANCE FACTORY
Generated at: 2026-04-15T14:46:19Z
Focus: Interfaces, Documentation, and Dependency Trees

## 1. Filtered Project Tree
```text
/home/donald_trump/developer/n-cmapss-agentic-factory
├── blueprints
│   └── bayesian-rul-factory.md
├── .gitignore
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
│       │       ├── .terraform.lock.hcl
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
├── .python-version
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
│   ├── notebooks
│   │   ├── 01_discovery_ncmapss_dataset.py
│   │   └── __marimo__
│   │       └── session
│   │           └── 01_discovery_ncmapss_dataset.py.json
│   ├── pyproject.toml
│   ├── README.md
│   └── src
│       └── rul_model_factory
│           ├── cloud_trainer
│           │   ├── compliance_execution_controller.py
│           │   ├── feature_engineering.py
│           │   ├── __init__.py
│           │   └── parallel_execution.py
│           ├── __init__.py
│           ├── py.typed
│           └── vendor
│               └── __init__.py
├── uv.lock
└── .workspace
    ├── compliance-data
    │   ├── processed
    │   │   ├── ai_act_fragments.json
    │   │   ├── cra_fragments.json
    │   │   ├── dora_fragments.json
    │   │   └── nis2_fragments.json
    │   └── raw-xml
    ├── dataset-resources
    │   ├── N-CMAPSS_Example_data_loading_and_exploration.ipynb
    │   └── Run_to_Failure_Simulation_Under_Real_Flight_Conditions_Dataset.pdf
    ├── local-logs
    │   ├── dataset_ingestion_20260415T094544Z.log
    │   └── dora_sync_20260415T094544Z.log
    └── raw-telemetry
        ├── N-CMAPSS_DS01-005.h5
        ├── N-CMAPSS_DS02-006.h5
        ├── N-CMAPSS_DS03-012.h5
        ├── N-CMAPSS_DS04.h5
        ├── N-CMAPSS_DS05.h5
        ├── N-CMAPSS_DS06.h5
        ├── N-CMAPSS_DS07.h5
        ├── N-CMAPSS_DS08a-009.h5
        ├── N-CMAPSS_DS08c-008.h5
        └── N-CMAPSS_DS08d-010.h5

39 directories, 72 files
```

## 2. System Manifests (Full Integrity)
---
### Manifest: infrastructure-setup/pyproject.toml
```toml
[project]
name = "infrastructure-setup"
version = "0.1.0"
description = "Cloud infrastructure management and deployment scripts"
readme = "README.md"
authors = [
    { name = "Stan_Buren", email = "burundu4ok2000@gmail.com" }
]
requires-python = ">=3.13"
dependencies = [
    "httpx>=0.28.1",
    "loguru>=0.7.3",
    "rich>=14.3.4",
    "selectolax>=0.4.7",
]

[build-system]
requires = ["hatchling"]
build-backend = "hatchling.build"
```

### Manifest: pyproject.toml
```toml
[project]
name = "n-cmapss-agentic-factory"
version = "0.1.0"
description = "Autonomous training factory for NASA CMAPSS dataset"
readme = "README.md"
requires-python = ">=3.13"
dependencies = []

[tool.uv.workspace]
members = [
    "rul-model-factory",
    "infrastructure-setup",
]
```

### Manifest: rul-model-factory/pyproject.toml
```toml
[project]
name = "rul-model-factory"
version = "0.1.0"
description = "Simulation and RUL model training"
authors = [{ name = "Antigravity", email = "antigravity@google.dm" }]
dependencies = []
requires-python = ">=3.13"

[project.optional-dependencies]
nasa-research = [
    "h5py>=3.11.0",
    "jupyter>=1.1.1",
    "matplotlib>=3.10.0",
    "numpy>=2.0.0",
    "pandas>=2.2.0",
    "plotly>=6.0.0",
    "seaborn>=0.13.2",
]

[build-system]
requires = ["hatchling"]
build-backend = "hatchling.build"

[tool.hatch.build.targets.wheel]
packages = ["src/rul_model_factory"]

[dependency-groups]
dev = [
    "google-genai>=1.72.0",
    "marimo>=0.23.1",
    "tensorboard>=2.16.0",
]
```

## 3. Component Interfaces (Surgical Extraction)
---
