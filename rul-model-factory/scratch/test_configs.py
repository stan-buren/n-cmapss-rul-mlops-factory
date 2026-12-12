from rul_model_factory.core.domain.training_configs import (
    BayesianMethod, get_config_for_method, apply_stability_caps
)

def test_config_logic():
    print("Testing Training Configs Logic...")
    
    # 1. Test Fallback Retrieval
    flipout_config = get_config_for_method(BayesianMethod.FLIPOUT)
    assert flipout_config.lr == 0.00003 # Legacy Golden LR
    print("SUCCESS: Fallback to Legacy Flipout config works.")
    
    # 2. Test Dynamic Retrieval via Port
    from pathlib import Path
    from rul_model_factory.adapters.bayesrul.config_adapter import BayesrulConfigAdapter
    
    # Use actual vendor path for the test
    vendor_root = Path("src/rul_model_factory/vendor")
    adapter = BayesrulConfigAdapter(vendor_root)
    
    dynamic_flipout = get_config_for_method(BayesianMethod.FLIPOUT, vendor_port=adapter)
    # Vendor JSON says 0.0004
    assert dynamic_flipout.lr == 0.0004
    assert dynamic_flipout.activation == "relu"
    print(f"SUCCESS: Dynamic loading via Port works. LR: {dynamic_flipout.lr}, Activation: {dynamic_flipout.activation}")

    # 3. Test Steel Guardian (CPU Caps)
    # High LR from vendor (0.0004 for Flipout or 0.001 for LRT) should be capped
    test_params = get_config_for_method(BayesianMethod.LRT, vendor_port=adapter) # LR 0.001
    assert test_params.lr == 0.001
    
    capped = apply_stability_caps(test_params, is_cpu_mode=True)
    assert capped.lr == 0.0002
    print(f"SUCCESS: Steel Guardian capped Vendor LR {test_params.lr} -> {capped.lr}")
    
    # 3. Test Batch Size Cap
    from dataclasses import replace
    huge_batch = replace(test_params, batch_size=5000)
    capped_batch = apply_stability_caps(huge_batch, is_cpu_mode=True)
    assert capped_batch.batch_size == 2560
    print(f"SUCCESS: Steel Guardian capped Batch Size {huge_batch.batch_size} -> {capped_batch.batch_size}")

if __name__ == "__main__":
    try:
        test_config_logic()
        print("ALL DOMAIN CONFIG TESTS PASSED.")
    except Exception as e:
        print(f"FAILURE: {e}")
        exit(1)
