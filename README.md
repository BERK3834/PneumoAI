# PneumoAI

MATLAB desktop prototype for Normal / Bacterial / Viral chest-X-ray labels, with Grad-CAM and DeepLabv3+ lung cropping (model E by default). Educational research; not a diagnostic device.

## Setup and run

MATLAB R2025b with Deep Learning, Image Processing, Computer Vision, Statistics and Machine Learning Toolboxes. Parallel Computing Toolbox and a supported GPU are optional for GPU operations. Python with Pillow is required for WebP when MATLAB has no native decoder (`python -m pip install Pillow`; configure MATLAB `pyenv` to that Python). Pretrained ResNet support packages are needed only for historical training workflows, which are disabled in this release.

1. Obtain the [Kaggle dataset](https://www.kaggle.com/datasets/paultimothymooney/chest-xray-pneumonia) separately; do not commit it.
2. Download the model assets from the repository's GitHub Release; verify `models/manifest.json` SHA-256 values.
3. Set `app_model` (`E` by default, or `D` for the pre-registered full-image reference), `data_root`, `model_dir`, `output_root` in `config.json`. Optional `config.local.json` overrides are ignored by Git. Relative paths resolve from the repository root. Missing models/data produce explicit errors.
4. From the repository directory:

```powershell
matlab -desktop -r "start_pneumoai"
matlab -batch "run_release_tests"
matlab -batch "setup_pneumoai; reproduce_metrics"
```

The last command reproduces statistics from saved predictions, not fresh test inference. Release tests use validation images and synthetic geometry/feature checks; no training. V6.1 deploys the unchanged E weights by default, a post-hoc decision made after inspecting test results. D remains the pre-registered selection and is available through config. No retraining or repeated test inference was performed for this update.

V6.1 checks: E and D app/offline CPU scores match exactly on five validation images each. Fallback, crop Grad-CAM mapping, TR/EN, export and D config switching passed. **One requested check remains failed:** E CPU single-image scores differ from saved GPU batch-16 validation scores by up to 9.1851e-5 (required ≤1e-6). Replaying the recorded GPU batch-16 execution matches within 4.44e-16. No tolerance was relaxed, no model/preprocessing was changed to hide this difference. `run_release_tests` therefore returns a nonzero exit status after saving its complete summary. See `results/release_checks/v61_tests.json`. Manual clicks and other display sizes were not tested.

## Results (624 original test images)

A: full-image SVM; A-ROI: masked SVM; B: ResNet-18 enhanced; C: ResNet-50 enhanced; D: ResNet-50 baseline; E: ResNet-50 ROI.

| Model | Accuracy | Macro-F1 [bootstrap 95% CI] |
|---|---:|---|
| A | 73.08% | 0.7201 [0.6814, 0.7574] |
| A-ROI | 71.15% | 0.7014 [0.6633, 0.7367] |
| B | 77.88% | 0.7722 [0.7400, 0.8034] |
| C | 75.48% | 0.7426 [0.7067, 0.7761] |
| D | 77.72% | 0.7684 [0.7322, 0.7984] |
| E (post-hoc/optimistic) | 90.54% | 0.8934 [0.8643, 0.9185] |

E was lower on validation (0.7865 vs D 0.8242) but higher on test (0.8934 vs 0.7684). Normal→Viral errors were 14 vs 74/234; Bonferroni-adjusted McNemar D–E p=1.37e-12. On 26 December 2026, deployment changed to E **after** test evaluation. The original validation selection remains D (0.8242 vs E 0.7865); its selection record is unchanged. E’s reported test accuracy 90.54% and macro-F1 are therefore **post-hoc/optimistic estimates**, not an independent confirmation of the deployed choice. See [decision record](results/deployment_decision.json). A hypothesis is that full-image models relied on non-lung shortcuts specific to the training distribution; this is not proven. Validate ROI on new independent data.

D uses the full image without median/CLAHE filters. E uses the locked DeepLabv3+ mask’s 5%-padded bounding box, aspect-preserving resize to 224, median 3×3, CLAHE and zero padding. Invalid masks use the identical full-image enhanced fallback as E’s evaluation. The crop is a rectangle, not removal of every non-lung pixel. Grad-CAM is computed on that input and mapped back to the original image.

C uses the same filters without cropping: accuracy C 75.48%, E 90.54%, D 77.72%. This comparison supports a contribution from cropping rather than a benefit from filters alone; it does not prove that cropping is the sole cause.

## Limitations and evidence

Student masks lack verified independent expert review; only 20 segmentation development images. Historical test exposure, unverified patient identities and image-level confidence intervals limit claims. E training macro-F1 reached 1.0 while validation loss rose after its best checkpoint; no extra regularization was added for E. Grad-CAM is descriptive, not causal proof. [Turkish report](docs/PROJE_RAPORU_FINAL_TR.pdf), [English summary](docs/SUMMARY_EN.md), [reproducibility](docs/REPRODUCIBILITY.md).

Dataset citation: Kermany DS et al. *Identifying Medical Diagnoses and Treatable Diseases by Image-Based Deep Learning*. Cell 172(5), 1122–1131.e9 (2018). https://doi.org/10.1016/j.cell.2018.02.010

## Team and license

Maintainer: [BERK3834](https://github.com/BERK3834). Additional team-member names were not supplied; confirm them before academic submission. MIT for project code; see [data/dependency notes](docs/DATA_LICENSE.md). No dataset or third-party executable is redistributed.
