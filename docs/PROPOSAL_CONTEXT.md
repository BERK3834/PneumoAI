# Proposal context

This is a summary of the documented proposal, not a replacement for the original presentation file (not present in the supplied source folders).

Problem: build an educational three-class pediatric chest-X-ray prototype. Dataset: Kaggle/Kermany Normal, bacterial and viral filename labels. Workflow: audit and freeze splits; preserve aspect ratio; compare baseline/enhanced images, handcrafted GLCM+SVM and ResNet models; assess lung segmentation independently; compare ROI candidates only after the mask gate. Evaluation: validation macro-F1 selection, then locked test metrics, bootstrap intervals and paired comparisons. Personal motivation and team details should be confirmed before academic submission.
