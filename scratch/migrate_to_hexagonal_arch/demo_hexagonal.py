import os
import structlog
from rul_model_factory.core.logistics.path_resolver import PathResolver
from rul_model_factory.adapters.local.infrastructure_provider import LocalAdapter
from rul_model_factory.adapters.gcp_hpc.infrastructure_provider import GcpHpcAdapter

# Simple console logging for demo
structlog.configure(
    processors=[structlog.dev.ConsoleRenderer(colors=True)],
    logger_factory=structlog.PrintLoggerFactory(),
)

logger = structlog.get_logger()

def demonstrate():
    print("\n" + "="*60)
    print("DEMO: HEXAGONAL ARCHITECTURE IN ACTION")
    print("="*60)

    # --- Сценарий 1: Работа на вашем Dell (Local) ---
    print("\n[SCENARIO 1: Local Dell Workstation]")
    try:
        local_infra = LocalAdapter()
        resolver_local = PathResolver(local_infra)
        
        # Using internal masking for compliant console output
        mask = resolver_local._mask_path
        print(f"  -> Run ID:   {resolver_local.run_id}")
        print(f"  -> Data Dir: {mask(resolver_local.raw_telemetry_dir)}")
        print(f"  -> Results:  {mask(resolver_local.results_path)}")
        print(f"  -> Vendor:   {mask(resolver_local.best_models_root)}")
    except Exception as e:
        print(f"  [ERROR] Local scenario failed: {e}")

    # --- Сценарий 2: Симуляция облака (Cloud/Docker) ---
    print("\n[SCENARIO 2: GCP HPC Worker (Simulation)]")
    # Симулируем поведение startup.sh: прокидываем RUN_ID в окружение
    os.environ["RUN_ID"] = "bayesian-cloud-2026-demo"
    
    try:
        cloud_infra = GcpHpcAdapter()
        resolver_cloud = PathResolver(cloud_infra)
        
        # Using internal masking for compliant console output
        mask = resolver_cloud._mask_path
        print(f"  -> Run ID:   {resolver_cloud.run_id}")
        print(f"  -> Data Dir: {mask(resolver_cloud.raw_telemetry_dir)}")
        print(f"  -> Results:  {mask(resolver_cloud.results_path)}")
        print(f"  -> Vendor:   {mask(resolver_cloud.best_models_root)}")
    except Exception as e:
        print(f"  [ERROR] Cloud scenario failed: {e}")

    print("\n" + "="*60)
    print("CONCLUSION: PathResolver code remained UNTOUCHED.")
    print("="*60 + "\n")

if __name__ == "__main__":
    demonstrate()
