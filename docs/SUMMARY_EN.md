# PneumoAI — final summary

**Objective.** An educational MATLAB desktop prototype predicts the dataset labels Normal, Bacterial or Viral from pediatric chest X-rays. It is not a clinical diagnostic tool.

**Data and methods.** The frozen split contains 3805 training, 948 validation and 624 original test images. Compared models are handcrafted GLCM+SVM (A), masked SVM (A-ROI), ResNet-18 enhanced (B), ResNet-50 enhanced (C), ResNet-50 baseline (D) and ResNet-50 ROI (E). CNN settings and best-validation checkpoint selection were shared. DeepLabv3+ replaced failed Otsu segmentation: median control Dice 0.5988 versus 0.8596 on a new control set; five-fold development median 0.8695; retention 20/20. Different control sets prevent a paired claim of improvement.

**Main finding.** E performed worse on validation (macro-F1 0.7865 versus D 0.8242) but better on test (0.8934 versus 0.7684). Normal→Viral errors were 14 versus 74/234. Exact McNemar with Bonferroni correction gives D–E p=1.37e-12. D remains the pre-registered validation choice. On 26 December 2026, E was chosen for deployment after inspecting these test results. E accuracy 90.54% is consequently a post-hoc/optimistic estimate; external independent validation is required. The historical selection record and all test numbers remain unchanged.

**Comparison.** C has the same filters without a lung crop: accuracy C 75.48%, E 90.54%, D 77.72%. This supports a cropping contribution rather than a filter-only gain, but does not establish a sole causal mechanism.

**Interpretation.** A possible explanation is that full-image networks learned non-lung shortcuts specific to the training distribution. This is a hypothesis, not established by Grad-CAM or this test set. The next scientific step is independent external validation of the ROI model, not adjustment on these test images.

**Release.** V6.1 defaults to E; config can still load D. D uses the full image without filters; E uses the locked DeepLab 5%-padded lung box, resize 224, median 3×3, CLAHE and padding, with the original full-image fallback. Grad-CAM maps back from the crop; exports include the model and box. Saved predictions reproduce metrics and confidence intervals without repeating test inference. All 624 raw pixel hashes matched the frozen test manifest; no test path/pixel overlap was found in the 60 segmentation development/control sources. Source code is MIT licensed; models are external GitHub Release assets; dataset pixels are excluded.

**Limits.** Student masks, 20 development examples, no verified independent mask reviewer, historical test exposure and unverified patient identity. E reached training F1 1.0 with worsening validation loss after the best checkpoint. Additional E-specific regularization was intentionally not introduced; future work requires new data and a new protocol.

**V6.1 checks.** Functional UI/geometry checks passed. App/offline CPU scores matched exactly. Strict CPU-versus-saved-GPU parity failed (maximum 9.1851e-5 vs tolerance 1e-6); recorded GPU batch-16 replay matched within 4.44e-16. This limitation remains explicit; no scores or tolerance were changed.
