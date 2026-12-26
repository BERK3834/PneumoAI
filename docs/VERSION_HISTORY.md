# Version history

- V1: dataset audit, three labels, grouped split and preserved original test membership.
- V1.1: quality and duplicate-review refinements.
- V2 / V2.1: preprocessing and frozen data identity checks.
- V3 / V3.1: SVM and ResNet comparisons, validation-only model selection; D locked.
- V4 / V4.1: desktop app and saved-model comparative evaluation.
- V5: Otsu/morphology segmentation; control median Dice 0.5988 failed the gate.
- V6: DeepLabv3+ segmentation; new-control Dice 0.8596 passed; E and A-ROI evaluated once. D remains selected despite E's stronger test score.
- FINAL: portable config, clean source/results/docs, MIT license, validation-only release checks. No retraining or model reselection.

- V6.1 (26 December 2026): E deployed after test inspection; historical D selection preserved. Crop-aware UI/export and bilingual notes. Functional checks passed; CPU-vs-saved-GPU strict score parity remains failed and documented. No retraining or new test inference.
