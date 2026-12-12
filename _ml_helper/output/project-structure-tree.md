# PROJECT STRUCTURE TREE
Generated: Wed Apr 15 06:41:07 PM MSK 2026
Focus: Clean Directory Taxonomy

```text
/home/donald_trump/developer/n-cmapss-agentic-factory
├── blueprints
│   └── bayesian-rul-factory.md
├── docs
│   ├── adr
│   │   ├── 0001-use-sigstore-for-provenance.md
│   │   └── 0002-enforce-safetensors-format.md
│   ├── compliance
│   │   ├── data-lineage-audit.md
│   │   └── model-card-v12.md
│   └── ops
│       ├── disaster-recovery.md
│       └── runbook-emergency-stop.md
├── .gitignore
├── infrastructure-setup
│   ├── docker
│   │   └── hpc-training-worker
│   │       ├── Dockerfile
│   │       ├── Dockerfile.dockerignore
│   │       └── requirements.in
│   ├── pyproject.toml
│   ├── scripts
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
├── .python-version
├── README.md
├── research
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
└── .workspace
    ├── compliance-data
    │   └── DORA
    │       └── dora.txt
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

44 directories, 75 files
```
