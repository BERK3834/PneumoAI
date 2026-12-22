# PneumoAI — final summary

**Objective.** An educational MATLAB desktop prototype predicts the dataset labels Normal, Bacterial or Viral from pediatric chest X-rays. It is not a clinical diagnostic tool.

**Data and methods.** The frozen split contains 3805 training, 948 validation and 624 original test images. Compared models are handcrafted GLCM+SVM (A), masked SVM (A-ROI), ResNet-18 enhanced (B), ResNet-50 enhanced (C), ResNet-50 baseline (D) and ResNet-50 ROI (E). CNN settings and best-validation checkpoint selection were shared. DeepLabv3+ replaced failed Otsu segmentation: median control Dice 0.5988 versus 0.8596 on a new control set; five-fold development median 0.8695; retention 20/20. Different control sets prevent a paired claim of improvement.

**Main finding.** E performed worse on validation (macro-F1 0.7865 versus D 0.8242) but better on test (0.8934 versus 0.7684). Normal→Viral errors were 14 versus 74/234. Exact McNemar with Bonferroni correction gives D–E p=1.37e-12. D remains selected under the pre-test rule; choosing E after viewing test scores would contaminate model selection.

**Interpretation.** A possible explanation is that full-image networks learned non-lung shortcuts specific to the training distribution. This is a hypothesis, not established by Grad-CAM or this test set. The next scientific step is independent external validation of the ROI model, not adjustment on these test images.

**Release.** The app retains D and shows DeepLab contours for inspection only. Saved predictions reproduce metrics and confidence intervals without repeating test inference. All 624 raw pixel hashes matched the frozen test manifest; no test path/pixel overlap was found in the 60 segmentation development/control sources. Source code is MIT licensed; models are external GitHub Release assets; dataset pixels are excluded.

**Limits.** Student masks, 20 development examples, no verified independent mask reviewer, historical test exposure and unverified patient identity. E reached training F1 1.0 with worsening validation loss after the best checkpoint. Additional E-specific regularization was intentionally not introduced; future work requires new data and a new protocol.
