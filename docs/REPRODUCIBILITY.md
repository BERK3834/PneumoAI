# Reproducibility

The frozen split and pixel hashes are in results/manifests. Relative image paths resolve through config.json data_root. Model SHA-256 values are in models/manifest.json. Source model files are unchanged; their internal historical Config paths are not used by release inference. These external binary assets may retain original local metadata; review it before publishing assets.

Run `matlab -batch "setup_pneumoai; reproduce_metrics"` to reproduce all six metric rows, 1000 bootstrap confidence intervals (seed 42), and exact Bonferroni-adjusted McNemar tests from saved predictions. This does not re-run test inference.

Run `matlab -batch "run_release_tests"` for validation-only UI/ROI/segmentation verification. Training and held-out inference are intentionally not launched by the final release. The original entry-point bodies are retained in src/research for provenance, with an unconditional guard. They are not on the startup path; do not remove the guards to tune against these test results. A future independent dataset requires a new protocol and output directory.

The old test ROI was built in memory directly from raw test images, not from train/validation cache. The 624 raw pixel hashes were freshly verified against the frozen manifest during release preparation. The segmentation development/control sets have zero test path or pixel-hash overlap.

Masks and dataset pixels are not redistributed. Reproducing segmentation training requires separately obtained student reference masks. Existing control/CV measurements are supplied as evidence, not regenerated claims. A/B/C historical weights are not in this package; their saved predictions support arithmetic reproduction. Released model assets cover D, E, A-ROI and segmentation.

## V6.1 execution parity

V6.1 checks: E and D app/offline CPU scores match exactly on five validation images each. Fallback, crop Grad-CAM mapping, TR/EN, export and D config switching passed. **One requested check remains failed:** E CPU single-image scores differ from saved GPU batch-16 validation scores by up to 9.1851e-5 (required ≤1e-6). Replaying the recorded GPU batch-16 execution matches within 4.44e-16. No tolerance was relaxed, no model/preprocessing was changed to hide this difference. `run_release_tests` therefore returns a nonzero exit status after saving its complete summary. See `results/release_checks/v61_tests.json`. Manual clicks and other display sizes were not tested.
