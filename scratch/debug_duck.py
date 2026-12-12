import sys
from pathlib import Path
import os
import duckdb
import polars as pl

sys.path.append(str(Path(__file__).parent.parent / "src"))
from n_cmapss_pipeline.dashboard.logic import get_duckdb_path, load_data

path = get_duckdb_path()
print(f"Checking path: {path}")
print(f"Exists: {path.exists()}")

tables = ["rpt_safety_alerts", "rpt_engine_pnl", "fct_engine_health_per_cycle"]

for t in tables:
    try:
        df = load_data(path, t)
        print(f"Table {t}: {len(df)} rows")
    except Exception as e:
        print(f"Table {t} FAILED: {e}")

