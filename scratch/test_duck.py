import sys
from pathlib import Path
sys.path.append('src')
from n_cmapss_pipeline.dashboard.logic import get_duckdb_path, load_data

try:
    df = load_data(get_duckdb_path(), 'rpt_safety_alerts')
    print("Success! Rows:", len(df))
except Exception as e:
    print("Error:", e)
