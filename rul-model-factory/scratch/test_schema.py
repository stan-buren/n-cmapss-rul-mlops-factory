import sys
from pathlib import Path

# Add src to path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "src"))

from rul_model_factory.core.domain.ncmapss_schema import (
    RAW_COLUMNS, 
    SENSOR_COLUMNS, 
    NormalizationStrategy,
    DEFAULT_NORMALIZATION
)

def test_schema_integrity():
    print("Testing N-CMAPSS Schema Integrity...")
    
    # 1. Check constants
    assert "unit" in RAW_COLUMNS
    assert "T24" in SENSOR_COLUMNS
    assert len(SENSOR_COLUMNS) == 10
    
    # 2. Check Enums
    assert isinstance(DEFAULT_NORMALIZATION, NormalizationStrategy)
    assert DEFAULT_NORMALIZATION.value == "Z-SCORE"
    
    print("SUCCESS: Domain Schema is valid and importable.")

if __name__ == "__main__":
    test_schema_integrity()
