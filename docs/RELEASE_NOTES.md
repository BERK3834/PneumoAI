# v6.1.0 — post-hoc deployment of E

- Default app model E; config app_model=D retains the pre-registered full-image model.
- Unchanged E preprocessing and weights: locked DeepLab lung box with 5% margin, resize 224, median 3×3, CLAHE, padding; unchanged full-image fallback.
- Crop-aware Grad-CAM mapping, bilingual model/fallback text, model and box in HTML/JSON exports.
- Deployment was decided on 26 December 2026 after test inspection. D validation F1 0.8242 exceeded E 0.7865; E test F1 0.8934 exceeded D 0.7684. E accuracy 90.54% is post-hoc/optimistic. Independent external validation is required.
- No training, new test inference, changed test numbers or altered historical selection record. Reuse the v6.0.0 model assets listed in models/manifest.json.
- Validation-only release checks cover five saved E scores and five saved D scores, invalid-mask fallback, Grad-CAM geometry, config switching, TR/EN and exports.

## Verification limitation

V6.1 checks: E and D app/offline CPU scores match exactly on five validation images each. Fallback, crop Grad-CAM mapping, TR/EN, export and D config switching passed. **One requested check remains failed:** E CPU single-image scores differ from saved GPU batch-16 validation scores by up to 9.1851e-5 (required ≤1e-6). Replaying the recorded GPU batch-16 execution matches within 4.44e-16. No tolerance was relaxed, no model/preprocessing was changed to hide this difference. `run_release_tests` therefore returns a nonzero exit status after saving its complete summary. See `results/release_checks/v61_tests.json`. Manual clicks and other display sizes were not tested.

## Previous release

PneumoAI V6 final educational prototype. D remains selected by the pre-test validation rule. DeepLabv3+ masks are display-only in the app. Includes reproducible saved predictions and statistics, Turkish report and MIT-licensed project code. Models are external Release assets; no dataset pixels are included. See README for limitations and setup.
