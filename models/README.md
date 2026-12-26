# Model assets (not stored in Git)

Attach these unchanged files to the GitHub Release. Set model_dir in config.json or config.local.json to their directory. The local release-preparation assets are in the sibling PneumoAI_RELEASE_MODELS directory. Do not commit MAT files.

| Asset | SHA-256 | Role |
|---|---|---|
| D_model.mat | `67da9f516756f37d488b0144f37174bd2d38cb7b68829caa0b59ecdd593f5f51` | Pre-registered full-image D; config app_model=D |
| E_roi_model.mat | `5c7ff47ac83890055185b34d5694bbce8e2af8d13927222d78a86a9c566e5f25` | V6.1 default E; post-hoc deployment choice |
| A_ROI_svm_model.mat | `49325e3a3216c65d575853f3877a5586454ab4d613335bb98471c28a1d2cf142` | Masked-feature SVM |
| seg_model_v6.mat | `518ad5430762ec7b2dfd96107e07fc3c3bd78c490f2818f15fff4c04b61e82b2` | Locked DeepLabv3+ for E cropping and D display |

The MIT license covers project code, not MATLAB, the source dataset, or third-party pretrained assets. Review upstream weight/data terms before distributing trained weights. Historical local paths may remain inside unchanged model metadata; runtime ignores them.

V6.1 reuses the exact v6.0.0 model assets: no weights changed. D uses the full image without median/CLAHE; E uses the DeepLab box plus median/CLAHE. E was deployed after test evaluation; its reported 90.54% accuracy is optimistic and needs external validation. The pre-registered selection remains D.
