import h5py
import numpy as np
import pandas as pd
import os

file_path = "/home/donald_trump/developer/n-cmapss-agentic-factory/.workspace/raw-telemetry/N-CMAPSS_DS02-006.h5"

def explore_h5(path):
    if not os.path.exists(path):
        print(f"Error: File {path} not found.")
        return

    print(f"--- Exploring {os.path.basename(path)} ---")
    with h5py.File(path, 'r') as f:
        # 1. List all groups/datasets
        print("\nDatasets in file:")
        for key in f.keys():
            ds = f[key]
            print(f"  - {key}: shape={ds.shape}, dtype={ds.dtype}")

        # 2. Map variable names if possible
        var_keys = [k for k in f.keys() if k.endswith('_var')]
        data_keys = [k for k in f.keys() if not k.endswith('_var')]

        print("\nVariable mappings:")
        for vk in var_keys:
            names = [n.decode('utf-8') for n in f[vk][:]]
            print(f"  {vk}: {names}")

        # 3. Peek at some data (A_dev and Y_dev)
        if 'A_dev' in f and 'Y_dev' in f:
            a_dev = f['A_dev'][:5]
            y_dev = f['Y_dev'][:5]
            print("\nFirst 5 rows of A_dev (Auxiliary):")
            print(a_dev)
            print("\nFirst 5 rows of Y_dev (Target RUL):")
            print(y_dev)

if __name__ == "__main__":
    explore_h5(file_path)
