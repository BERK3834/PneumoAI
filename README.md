# PneumoAI

MATLAB desktop prototype for Normal / Bacterial / Viral chest-X-ray labels, with Grad-CAM and a display-only DeepLabv3+ lung contour. Educational research; not a diagnostic device.

## Setup and run

MATLAB R2025b with Deep Learning, Image Processing, Computer Vision, Statistics and Machine Learning Toolboxes. Parallel Computing Toolbox and a supported GPU are optional for GPU operations. Python with Pillow is required for WebP when MATLAB has no native decoder (`python -m pip install Pillow`; configure MATLAB `pyenv` to that Python). Pretrained ResNet support packages are needed only for historical training workflows, which are disabled in this release.

1. Obtain the [Kaggle dataset](https://www.kaggle.com/datasets/paultimothymooney/chest-xray-pneumonia) separately; do not commit it.
2. Download the model assets from the repository's GitHub Release; verify `models/manifest.json` SHA-256 values.
3. Set `data_root`, `model_dir`, `output_root` in `config.json`. Optional `config.local.json` overrides are ignored by Git. Relative paths resolve from the repository root. Missing models/data produce explicit errors.
4. From the repository directory:

```powershell
matlab -desktop -r "start_pneumoai"
matlab -batch "run_release_tests"
matlab -batch "setup_pneumoai; reproduce_metrics"
```

The last command reproduces statistics from saved predictions, not fresh test inference. Release tests use validation images and synthetic geometry/feature checks; no training. The app uses locked model D regardless of test ranking.

## Results (624 original test images)

A: full-image SVM; A-ROI: masked SVM; B: ResNet-18 enhanced; C: ResNet-50 enhanced; D: ResNet-50 baseline; E: ResNet-50 ROI.

| Model | Accuracy | Macro-F1 [bootstrap 95% CI] |
|---|---:|---|
| A | 73.08% | 0.7201 [0.6814, 0.7574] |
| A-ROI | 71.15% | 0.7014 [0.6633, 0.7367] |
| B | 77.88% | 0.7722 [0.7400, 0.8034] |
| C | 75.48% | 0.7426 [0.7067, 0.7761] |
| D | 77.72% | 0.7684 [0.7322, 0.7984] |
| E | 90.54% | 0.8934 [0.8643, 0.9185] |

E was lower on validation (0.7865 vs D 0.8242) but higher on test (0.8934 vs 0.7684). Normal→Viral errors were 14 vs 74/234; Bonferroni-adjusted McNemar D–E p=1.37e-12. D remains selected: switching after inspecting test performance would leak test information into model selection. A hypothesis is that full-image models relied on non-lung shortcuts specific to the training distribution; this is not proven. Validate ROI on new independent data.

## Limitations and evidence

Student masks lack verified independent expert review; only 20 segmentation development images. Historical test exposure, unverified patient identities and image-level confidence intervals limit claims. E training macro-F1 reached 1.0 while validation loss rose after its best checkpoint; no extra regularization was added for E. Grad-CAM is descriptive, not causal proof. [Turkish report](docs/PROJE_RAPORU_FINAL_TR.pdf), [English summary](docs/SUMMARY_EN.md), [reproducibility](docs/REPRODUCIBILITY.md).

Dataset citation: Kermany DS et al. *Identifying Medical Diagnoses and Treatable Diseases by Image-Based Deep Learning*. Cell 172(5), 1122–1131.e9 (2018). https://doi.org/10.1016/j.cell.2018.02.010

## Team and license

Maintainer: [BERK3834](https://github.com/BERK3834). Additional team-member names were not supplied; confirm them before academic submission. MIT for project code; see [data/dependency notes](docs/DATA_LICENSE.md). No dataset or third-party executable is redistributed.
