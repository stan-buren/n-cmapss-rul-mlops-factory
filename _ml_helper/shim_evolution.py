import os
import subprocess
from pathlib import Path

def generate_evolution_context():
    """
    Generates a high-fidelity evolution manifest for the Cloud Trainer shim layer.
    Aggregates the complete source code of the execution, engineering, and parallel 
    execution modules into a single markdown artifact.
    """
    workspace_root = Path("/home/donald_trump/developer/n-cmapss-agentic-factory")
    target_dir = workspace_root / "rul-model-factory" / "src" / "rul_model_factory" / "cloud_trainer"
    output_dir = workspace_root / "_ml_helper" / "output"
    output_file = output_dir / "shim_evolution.md"

    files_to_include = [
        "compliance_execution_controller.py",
        "feature_engineering.py",
        "parallel_execution.py"
    ]

    output_dir.mkdir(parents=True, exist_ok=True)

    with open(output_file, "w") as f:
        f.write("# SHIM EVOLUTION: INDUSTRIAL HPC ARCHITECTURE\n")
        f.write(f"Generated at: {subprocess.check_output(['date', '--iso-8601=seconds']).decode().strip()}\n\n")

        f.write("## 1. Cloud Trainer Topology\n")
        f.write("```text\n")
        tree_out = subprocess.check_output(["tree", str(target_dir)]).decode()
        f.write(tree_out)
        f.write("```\n\n")

        f.write("## 2. Integrated Source Manifest\n")
        f.write("This section contains the full production logic of the refactored modules.\n\n")

        for filename in files_to_include:
            file_path = target_dir / filename
            if file_path.exists():
                f.write(f"### MODULE: {filename}\n")
                f.write("```python\n")
                with open(file_path, "r") as src:
                    f.write(src.read())
                f.write("```\n\n")
            else:
                f.write(f"### MODULE: {filename} (MISSING)\n\n")

    print(f"SUCCESS: Evolution context generated at {output_file}")

if __name__ == "__main__":
    generate_evolution_context()
