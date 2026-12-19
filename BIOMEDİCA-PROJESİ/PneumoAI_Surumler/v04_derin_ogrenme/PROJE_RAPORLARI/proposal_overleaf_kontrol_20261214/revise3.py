from pathlib import Path
from PIL import Image, ImageOps
import json
r=Path(__file__).resolve().parent.parent
p=r/'PneumoAI_Overleaf_Proposal_Rev3_20261214'
(p/'images').mkdir(exist_ok=True)
data=Path('C:/Users/ASUS/Desktop/archive/chest_xray')
spec=[('Normal',data/'train/NORMAL',None),('Bacterial',data/'train/PNEUMONIA','bacteria'),('Viral',data/'train/PNEUMONIA','virus')]
examples=[]
for label,folder,token in spec:
 f=next(f for f in sorted(folder.glob('*.jpeg')) if token is None or token in f.name.lower())
 # Dataset figure: preserve aspect ratio; no enhancement or synthetic content.
 im=Image.open(f).convert('L'); im=ImageOps.contain(im,(700,700)); im.save(p/'images'/f'{label.lower()}.png')
 examples.append({'label':label,'source':str(f),'dimensions':Image.open(f).size})
(p/'example_sources.json').write_text(json.dumps(examples,indent=2),encoding='utf-8')
s=(r/'PneumoAI_Overleaf_Proposal_Rev2_20261214/main.tex').read_text(encoding='utf-8')
head=s[:s.index('\\begin{document}')]
body=r'''
\begin{document}
\title{What Does My Chest X-Ray Show? Classification of Normal, Bacterial Pneumonia, and Viral Pneumonia}
\author{\IEEEauthorblockN{Berk Kaan, Huseyin Taskanat, and Mohamed Mostafa}
\IEEEauthorblockA{Department of Electrical and Electronics Engineering\\
Abdullah G\"ul University, Kayseri, T\"urkiye\\
Student IDs: 2211011007, 2311011099, 2211011095, respectively}}
\maketitle
\begin{abstract}
This proposal describes a MATLAB desktop application that will classify a pediatric chest radiograph as Normal, Bacterial Pneumonia, or Viral Pneumonia. A documented pipeline will connect dataset auditing, preprocessing, exploratory lung-region segmentation, feature extraction, model comparison, and image-upload inference. A gray-level co-occurrence feature baseline with a support vector machine will be compared with ImageNet-pretrained ResNet-18 and ResNet-50 networks. A compact ablation will evaluate contrast enhancement and region-of-interest cropping without expanding the experiment into an unrestricted model search. Otsu thresholding and morphological mask cleanup will be assessed against a small manually outlined development subset before their use as an optional crop generator. Original test membership will be retained; validation macro-F1 will guide selection. Final reporting will include class-specific precision, recall, F1, confusion matrices, and one-versus-rest receiver operating characteristic curves. The selected deep network will be integrated with a shared preprocessing function and a Grad-CAM display. The deliverable will be a local educational application with reproducible dataset-based evaluation.
\end{abstract}
\begin{IEEEkeywords}
chest X-ray, MATLAB, segmentation, morphology, texture features, support vector machine, ResNet, Grad-CAM
\end{IEEEkeywords}

\section{Problem Definition and Project Objective}
The project will design an image-to-label algorithm and a local MATLAB desktop application. A user will load a chest X-ray (CXR), inspect the prepared input, and receive one of three labels: Normal, Bacterial Pneumonia, or Viral Pneumonia. The application will display the three class scores and a class-specific visual explanation. Hospital deployment will not be an objective.

The selected Kaggle dataset is associated with the pediatric radiographs in Kermany et al.\cite{kermany,mooney}. The task will be agreement with its recorded labels. Radiographic patterns can overlap between etiologies\cite{swingler}, so neither a visual texture rule nor a network score will be interpreted as independently establishing an infectious organism. This boundary will be stated once in the interface and report, while the technical work will focus on classification, reproducibility, and usability.

The proposed pipeline will explicitly cover preprocessing, segmentation, feature extraction, and model comparison. Handcrafted texture descriptors will provide an inexpensive baseline, and two residual convolutional neural networks (CNNs) will provide learned feature representations. A full-image route will remain available because errors in an estimated lung mask can remove useful image content. The segmentation route will be an evaluated ablation rather than an assumption that cropping must improve performance.

For input image $I$, saved preprocessing configuration $P$, and model parameters $\theta$, inference will compute
\begin{equation}
\mathbf{p}=f_\theta(P(I)),\qquad \hat y=\arg\max_{c\in\{N,B,V\}}p_c,
\end{equation}
where the output order is Normal, Bacterial, Viral. The same configuration and class order will be used in training, offline evaluation, and the interface. Measured accuracy will be determined by the proposed experiments; no performance result is assumed here.

\section{Dataset Description and Partitioning}
\subsection{Source, Counts, and Label Mapping}
The selected source is \emph{Chest X-Ray Images (Pneumonia)} on Kaggle\cite{mooney}. The project team reports that the selected dataset has been checked against the course restricted list and is not listed. The original source URL and usage conditions will accompany the report. The data are pediatric images with varying dimensions, exposure, and framing; these properties motivate geometric standardization and controlled contrast processing.

Table~\ref{tab:counts} gives an inventory of the selected local download, not the post-audit training sample count. The frequently repeated public total of 5,863 differs from the 5,856 image files present in this release. The report will use the counted files and retain the release identity. Pneumonia filenames containing \texttt{bacteria} or \texttt{virus} will supply the subtype; Normal directory membership will supply the normal label. Unrecognized or conflicting labels will require review.

\begin{table}[t]
\caption{Image Inventory of the Selected Download}
\label{tab:counts}\centering\small
\begin{tabular}{lrrrr}\toprule
Original folder & Normal & Bacterial & Viral & Total\\\midrule
train & 1341 & 2530 & 1345 & 5216\\
val & 8 & 8 & 0 & 16\\
test & 234 & 242 & 148 & 624\\\midrule
Total & 1583 & 2780 & 1493 & 5856\\\bottomrule
\end{tabular}
\end{table}

Figure~\ref{fig:samples} shows one source example per label. These images illustrate differences in appearance and framing, rather than a diagnostic rule. Brightness, ribs, text, and cropping may influence both texture features and networks; qualitative checks will therefore accompany aggregate metrics.

\begin{figure}[t]\centering
\includegraphics[width=.31\columnwidth]{images/normal.png}\hfill
\includegraphics[width=.31\columnwidth]{images/bacterial.png}\hfill
\includegraphics[width=.31\columnwidth]{images/viral.png}\\
\makebox[.31\columnwidth]{\small Normal}\hfill
\makebox[.31\columnwidth]{\small Bacterial}\hfill
\makebox[.31\columnwidth]{\small Viral}
\caption{Examples from the original training folder\cite{mooney}. Display resizing preserves aspect ratio; images are not model outputs. Original source filenames are included in the project package.}
\label{fig:samples}\end{figure}

\subsection{Audit and Fixed Membership}
Before fitting a model, the pipeline will check image decoding, dimensions, channel count, and label validity. Decoded-pixel Secure Hash Algorithm 256-bit (SHA-256) hashes will identify exact duplicates; perceptual screening and normalized image correlation will shortlist related pairs for review. A manifest will record inclusion, exclusion reason, provisional image group, and split. These controls will protect traceability without treating every similarity candidate as a confirmed duplicate.

The original 624 test records will retain their primary evaluation membership. Original train and val folders will form a development pool, with approximately 20\% reserved for validation using class-aware grouped allocation. The very small original val folder contains no viral examples, making it unsuitable as the only validation set. Verified groups, where available, and conservative filename groups will be kept together. Filename numbers alone will not establish verified patient independence.

For an exact duplicate crossing development and test, the development copy will be excluded. A secondary test-internal deduplicated summary may accompany the primary result, clearly identified as a related subset. All model candidates will use the same accepted split. Source images will remain unchanged, and augmented or processed copies will not be counted as additional independent cases.

\section{Workflow and Controlled Comparisons}
Figure~\ref{fig:workflow} summarizes the workflow. Segmentation parameters, feature standardization, and model parameters will be developed without test pixels. Table~\ref{tab:runs} limits the experiment to five planned configurations, rather than crossing every model with every preprocessing possibility.

\begin{figure*}[t]\centering
\begin{tikzpicture}[box/.style={draw,rounded corners,align=center,font=\small,text width=3.35cm,minimum height=1cm},node distance=.55cm and .5cm,a/.style={-{Latex},thick}]
\node[box] (d) {Dataset audit\\Fixed development / test};
\node[box,right=of d] (p) {Shared preprocessing\\Full image or checked ROI};
\node[box,right=of p] (m) {GLCM + SVM\\ResNet-18 / ResNet-50};
\node[box,right=of m] (v) {Validation selection\\Lock model and settings};
\node[box,below=of d] (u) {Upload image\\Saved configuration};
\node[box,right=of u] (i) {Same preprocessing\\Selected deep network};
\node[box,right=of i] (o) {Three scores and label\\Grad-CAM overlay};
\node[box,right=of o] (t) {Final test report\\User guide and export};
\draw[a] (d)--(p);\draw[a] (p)--(m);\draw[a] (m)--(v);
\draw[a] (u)--(i);\draw[a] (i)--(o);\draw[a,dashed] (v)--(t);
\end{tikzpicture}
\caption{Planned development, inference, and final reporting. The selected saved configuration will connect offline development to the upload interface. Final testing follows validation selection. ROI: region of interest; GLCM: gray-level co-occurrence matrix; SVM: support vector machine.}
\label{fig:workflow}\end{figure*}

\begin{table}[t]\caption{Planned Comparisons on Fixed Membership}
\label{tab:runs}\centering\small
\begin{tabularx}{\columnwidth}{@{}lYY@{}}\toprule
Run & Model / input & Purpose\\\midrule
A & GLCM + SVM; enhanced full image & Handcrafted reference\\
B & ResNet-18; enhanced full image & Lighter deep reference\\
C & ResNet-50; enhanced full image & Main deep candidate\\
D & ResNet-50; unenhanced full image & Contribution of the enhancement chain\\
E & ResNet-50; enhanced ROI crop & Effect of checked segmentation-based cropping\\\bottomrule
\end{tabularx}\end{table}

Enhanced means median denoising followed by contrast-limited adaptive histogram equalization (CLAHE). The unenhanced reference will still use the same geometric resize, intensity scaling, and channel adaptation. Runs C and D will compare the complete enhancement chain, not isolate the contribution of each filter. Run E will proceed after the segmentation checks described below; failures will be counted and handled through a fixed full-image fallback.

\section{Preprocessing: Operations and Rationale}
\subsection{Intensity and Geometry}
The image will be decoded and converted to grayscale. Unsigned integer values will be divided by the storage maximum, for example 255 for 8-bit images. Unsupported intensity ranges, non-finite values, and invalid files will receive explicit errors. Per-image min--max stretching will not be added implicitly.

After full-image selection or ROI cropping, height $H$ and width $W$ will be resized using
\begin{equation}
s=\frac{224}{\max(H,W)},\quad H'=\operatorname{round}(sH),\quad W'=\operatorname{round}(sW).
\end{equation}
Bilinear interpolation with antialiasing during reduction will preserve aspect ratio. Centered zero padding will then provide a $224\times224$ input. A $1000\times1500$ image, for example, becomes approximately $149\times224$ with 37 rows above and 38 below. This preserves the complete chosen field while avoiding anisotropic stretching. Padding fraction will be retained for error inspection because border patterns can become shortcuts.

\subsection{Denoising Before Contrast Enhancement}
For the enhanced configurations, a $3\times3$ median filter will operate on the resized non-padded image with symmetric boundary handling. It will replace a pixel by the neighborhood median, suppressing isolated extreme values before local contrast enhancement. Its placement before CLAHE will avoid amplifying those extremes first. A small kernel limits spatial modification, but may still remove subtle detail; comparison with Run D will assess the chain's practical value.

CLAHE will then adjust local intensity histograms with MATLAB \texttt{adapthisteq}, using $8\times8$ contextual tiles, \texttt{ClipLimit=0.01}, 256 bins, and a uniform target distribution\cite{clahe,zuiderveld}. The clipping step limits histogram concentration, and interpolation between tiles reduces block boundaries. This can expose local contrast variation, but also amplify texture or acquisition artifacts. These are engineering motivations, not evidence that the transformation must improve subtype recognition.

Gaussian smoothing will not be stacked on top of the median filter in this plan. This revision selects one denoising operation and one enhancement operation, reducing cumulative blur and configuration count. The median assumption will be checked on development examples rather than declaring all noise to be impulse noise. Both the enhanced and unenhanced transformations will be deterministic at validation and inference.

\subsection{Network Input and Storage}
After padding, the grayscale plane will be replicated into three channels to match the pretrained networks. The actual input normalization of the MATLAB network will be inspected and the required scale applied once; a separate ImageNet standardization will not be blindly duplicated. Preprocessing settings, offsets, and crop coordinates will be stored with the model.

Float arrays will be used during processing. If an on-disk cache is required, 8-bit lossless Portable Network Graphics (PNG) files will suffice for the selected JPEG source and will be decoded consistently in training and the application. There is no requirement to create 16-bit image archives. Cache versus raw-input equivalence will be tested at the chosen quantization boundary, and large image caches will be shared rather than copied into each software release.

\section{Exploratory Lung Segmentation and Morphology}
\subsection{Candidate Mask and ROI Crop}
Segmentation will aim to estimate a useful bilateral lung region for an ROI crop, not delineate pneumonia lesions. On a separate grayscale image resized to a 512-pixel longest side, the algorithm will apply a $3\times3$ median filter and compute an Otsu threshold within a central thoracic search window. Darker pixels below the threshold will form candidate regions. Otsu selects a threshold by maximizing between-class intensity variance\cite{otsu}; exposure, background air, and dense opacities can violate the assumed separation.

The search window will initially span 10--90\% of width and 5--95\% of height. Connected border background will be removed before component selection. Opening with a disk of radius two pixels will remove small protrusions and isolated foreground. Closing with radius five will connect short gaps, and hole filling will fill enclosed mask cavities. Components smaller than 0.5\% of the working image area will be removed. These radii refer to the 512-side working resolution, not the 224-pixel network input.

At most two large remaining components with plausible left/right centroids will be retained. Their union will define a bounding rectangle expanded by 5\% of its width and height, clipped to the image. The crop will be taken from the original grayscale image, preserving intensities; the mask will not black out pixels inside the rectangle. An empty, one-sided, or implausibly small/large mask will trigger full-image processing. Initial validity checks will require two components on opposite sides of the centerline and a combined mask area of 10--70\% of the working image. Every fallback and reason will be logged.

These thresholds are initial development settings. Two largest components can represent incorrect anatomy; a numerical area check alone cannot establish a valid lung mask. Therefore, the pipeline will include a manual reference and a crop-retention check before ROI training.

\subsection{Small Reference-Mask Validation}
Forty accepted development images will be selected with class balance as closely as feasible, using a fixed seed and no test images. Twenty will be used to develop the segmentation settings; twenty held-out examples will check the locked mask procedure. Both subsets will contain all classes. The small size makes this an exploratory feasibility check, not a population-level segmentation study.

Lung fields will be manually outlined using a written protocol that includes visible opaque lung regions and excludes the surrounding background and heart. A second team member will review every contour, with disagreements recorded. These will be student-created reference masks; expert quality will not be assumed. Mask creation and review will be recorded separately from algorithm output.

For predicted mask $M$ and reference $G$, reporting will include
\begin{equation}
\mathrm{Dice}=\frac{2|M\cap G|}{|M|+|G|},\qquad
\mathrm{IoU}=\frac{|M\cap G|}{|M\cup G|},
\end{equation}
where IoU means intersection over union. Empty-mask cases will be retained as failures. Results will include per-class distributions, fallback rates, and the fraction of reference lung pixels retained inside the final crop rectangle. A feasibility gate will require median held-out Dice of at least 0.80, at least 95\% reference-lung retention in at least 18 of 20 cases, and no systematic failure confined to a class. These will be predefined project gates, not external standards. If the gate fails, the segmentation study and errors will still be reported, but cropping will not enter the delivered classifier. Manual-mask validation thus remains a concrete task even when full-image classification is selected.

\section{Feature Extraction and Baseline Model}
\subsection{Handcrafted Feature List}
The baseline will use a compact 28-feature vector from the non-padded $H'\times W'$ grayscale image, excluding artificial canvas borders. This will describe local intensity relationships without requiring an accurate lung mask. A gray-level co-occurrence matrix (GLCM) counts pairs of quantized intensities at specified offsets\cite{glcm}. Images will be quantized into 16 fixed levels over $[0,1]$. Symmetric matrices will be computed for distances one and two pixels, each at four directions: $0^\circ$, $45^\circ$, $90^\circ$, and $135^\circ$.

For each distance, four texture statistics will be summarized across the directions by their mean, producing eight values. The same procedure in left and right halves will add sixteen values; four global intensity statistics will produce a total of 28. Halves are spatial descriptors rather than verified lung fields. Constant-region correlation will be assigned a documented zero value, with a quality flag, to keep the vector finite.

\begin{table}[t]\caption{Features and Their Intended Image Relationship}
\label{tab:features}\centering\small
\begin{tabularx}{\columnwidth}{@{}p{.25\columnwidth}Y@{}}\toprule
Feature group & Mechanism and rationale\\\midrule
GLCM contrast & Weighted squared intensity differences; describes local contrast variation.\\
GLCM homogeneity & Weights near-diagonal intensity pairs more heavily; describes neighboring-intensity similarity.\\
GLCM energy & Sum of squared pair probabilities; describes concentration of the texture distribution.\\
GLCM correlation & Normalized relationship between paired intensities; distinct from image-duplicate correlation.\\
Whole / bilateral summaries & Four features at two distances for the whole image and each half: $4\times2\times3=24$.\\
Mean, standard deviation, 10th and 90th percentiles & Four global intensity summaries; sensitive to exposure as well as image content.\\
CNN spatial maps and pooled vector & Learned representations; standard ResNet-18/50 pooled dimensions are 512/2048, respectively.\\\bottomrule
\end{tabularx}\end{table}

The motivation is that radiographs contain intensity and texture differences at multiple spatial scales. These descriptors will not be assigned universal rules such as ``homogeneous means bacterial.'' The classifier will estimate associations from the training labels, and exposure-related shortcuts will remain a risk. Local binary patterns and Gabor banks will not be added initially, keeping feature dimensionality and dependencies limited.

\subsection{Multiclass Support Vector Machine}
A support vector machine (SVM) baseline will use a Gaussian radial basis function kernel and one-versus-one error-correcting output codes through MATLAB \texttt{fitcecoc}\cite{svm}. Feature means and standard deviations will be fitted only on training rows and reused unchanged. Constant columns will be dropped using training data only. Class weights will be based on the accepted training counts.

After standardization, box constraints $C\in\{0.1,1,10\}$ and kernel scales $\{1,\sqrt d,2\sqrt d\}$, with retained feature dimension $d$, will form a nine-configuration validation search. Macro-F1 will select the baseline configuration; ties will prefer the smaller $C$ and then the smaller kernel scale. Continuous class scores will be retained for ROC evaluation. The baseline will contextualize deep-learning performance without presupposing that a CNN must win.

\section{Deep Learning and Training Configuration}
\subsection{ResNet-18 and ResNet-50}
ImageNet-pretrained ResNet-18 will be the lower-compute reference and ResNet-50 the main higher-capacity candidate\cite{he,matlabnet}. Residual blocks combine a learned transformation with an identity or projected connection, $\mathbf y=F(\mathbf x)+\mathbf x$, supporting optimization of deeper networks. Both classifiers will replace the source classification head with three outputs in the same fixed order.

The standard 224-input final spatial representations have approximately $7\times7\times512$ and $7\times7\times2048$ activations, respectively. Global average pooling will produce 512 or 2048 learned values for a three-output head. Early responses can encode edges and intensity changes, while deeper responses combine local patterns across larger fields. Their exact meaning will be learned; the project will inspect the actual MATLAB graph and tensor dimensions rather than assign disease names to individual channels.

\begin{table}[t]\caption{Initial Deep-Learning Configuration}
\label{tab:training}\centering\small
\begin{tabularx}{\columnwidth}{@{}p{.31\columnwidth}Y@{}}\toprule
Setting & Planned choice\\\midrule
Input & $224\times224\times3$; replicated grayscale\\
Initialization & Verified ImageNet pretrained weights\\
Optimization & Adam; learning rate $10^{-4}$; moment decay 0.9/0.999\\
Mini-batch & 16; identical effective batch policy across comparisons\\
Budget & 10 initial epochs; validation each epoch\\
Loss & Training-count-weighted cross-entropy\\
Selection & Best validation macro-F1; tie: balanced accuracy, then earlier epoch\\
Augmentation & Rotation $\pm5^\circ$; translation $\pm10$ pixels; scale 0.95--1.05\\
Shuffle / seed & Every epoch; initial random seed 42\\\bottomrule
\end{tabularx}\end{table}

\subsection{Epochs, Batch Normalization, and Feasibility}
Adam will adapt updates using gradient moments\cite{adam}. A learning rate of $10^{-4}$ will start fine-tuning conservatively. All learnable parameters will initially be optimized. Mini-batch 16 will reduce the instability risk associated with very small batch-normalization (BN) estimates while remaining a practical starting point for the available device. BN statistics will follow the tested training/inference behavior of the installed MATLAB release and will be logged. A batch of 16 does not guarantee stable statistics by itself.

Before any full experiment, a short memory and save/reload check will run on development data. If batch 16 exceeds memory, the first response will be to revise the explicit execution configuration and rerun the comparable candidates consistently. A fallback with batch eight will freeze BN running statistics through a tested fixed-statistics training path, rather than assume that setting BN learning rates to zero freezes its running moments. An untested fallback will not silently change a reported experiment.

An epoch is one pass through the training examples; an iteration is one mini-batch update. Approximately $\lceil N/B\rceil$ updates will occur per epoch for $N$ images and batch size $B$, depending on partial-batch handling. Ten epochs will be the initial shared budget. If validation is still improving, a documented extension to at most twenty epochs may be applied consistently to the deep candidates before testing. The best validation checkpoint will be restored, avoiding a rule that the final epoch must be best.

For class $c$, with $n_c$ training cases, the initial loss weight will be $w_c=N/(3n_c)$. Cross-entropy for a true class $y$ will use $-w_y\log p_y$. No validation or test class frequency will enter this calculation. This compensates for the larger bacterial category while keeping the validation metric class-balanced.

Augmentation will occur only after splitting and only during training. Small rotations, translations, and zoom will encourage tolerance to positioning differences. The transformation will preserve the output canvas with documented fill behavior; examples will be inspected for unwanted clipping. Brightness augmentation will be omitted initially because CLAHE already changes contrast and another intensity transform would complicate interpretation. Horizontal and vertical flips will be excluded. Validation, testing, and upload inference will use deterministic preparation.

\section{Evaluation and Application Integration}
\subsection{Selection, Metrics, and ROC Curves}
All configurations will be compared on the same validation membership. The highest validation macro-F1 will select each model and the final deep configuration for the application; ties will use balanced accuracy and then the simpler full-image route. SVM will remain a reported baseline even if it outperforms the deep networks; that outcome will be stated directly. Final model files and configurations will be locked before original-test evaluation.

The report will include accuracy, per-class precision/recall/F1, balanced accuracy, and a confusion matrix with actual labels as rows. Macro-F1 is
\begin{equation}
P_c=\frac{TP_c}{TP_c+FP_c},\quad R_c=\frac{TP_c}{TP_c+FN_c},\quad
F_{1,\mathrm{macro}}=\frac13\sum_c\frac{2P_cR_c}{P_c+R_c},
\end{equation}
where TP, FP, and FN denote true positives, false positives, and false negatives. Zero denominators will use an explicit convention. Macro averaging gives each class equal weight; overall accuracy alone could conceal poor performance on the smaller viral category.

Receiver operating characteristic (ROC) curves and area under the curve (AUC) will be computed one class versus the rest, using continuous class scores and a fixed Normal/Bacterial/Viral column order. Per-class and unweighted macro AUC will be reported. SVM scores need not be probabilities for ROC ranking, while deep softmax scores will likewise not be presented as calibrated probabilities. Curves will supplement, rather than replace, the thresholded classification metrics.

The five configurations will be finalized before test inspection and evaluated together once for the planned comparison. Test errors will support discussion, not further hyperparameter selection. Existing exposure to this public test set will be disclosed if relevant. Correct and incorrect cases will be sampled by class and error type; mask failures, annotations, crop retention, and confidence will be inspected. Inference time will be measured with hardware and software versions and separated from initial model-loading overhead.

\subsection{MATLAB Desktop Workflow and Grad-CAM}
MATLAB App Designer will provide upload, original/prepared views, label, three scores, a Grad-CAM toggle, and local result export. The application will load the selected deep model and its preprocessing metadata once. It will not retrain on each uploaded image. Invalid files and failed inference will produce clear messages and clear stale results; cancellation will leave a coherent state.

Gradient-weighted class activation mapping (Grad-CAM) will combine gradients of a selected class score with the final spatial feature maps\cite{gradcam,matlabcam}. Spatially averaged gradients give channel weights; their weighted map sum followed by a rectified linear unit will generate the display. The selected layer and target class will be recorded. This will show relative model sensitivity, without assuming a fixed focal bacterial or diffuse viral appearance.

The heatmap will be resized to the prepared canvas, padding removed, and mapped back through the stored ROI and resize coordinates. If the full-image fallback is used, the overlay will follow that path. A constant or invalid heatmap will be marked unavailable. Raw-gradient saliency and SmoothGrad will remain outside the required scope so that one explanation path can be checked thoroughly.

\begin{table}[t]\caption{Verification Before Final Application Delivery}
\label{tab:gates}\centering\small
\begin{tabularx}{\columnwidth}{@{}p{.27\columnwidth}Y@{}}\toprule
Component & Required evidence\\\midrule
Data & Reproducible labels, exclusion reasons, fixed membership\\
Segmentation & Separate manual-reference subset, Dice/IoU, crop retention and fallback log\\
Features & Fixed dimensions; training-only scaling; no padding-induced texture\\
Model & Save/reload scores agree; fixed class order and preprocessing\\
Evaluation & Hand-checkable metric examples and ROC score-column checks\\
Application & Offline/UI prediction agreement, valid overlay coordinates, upload/cancel/error/export checks\\\bottomrule
\end{tabularx}\end{table}

\section{Resources, Responsibilities, and Deliverables}
The implementation will require MATLAB, Image Processing Toolbox, Deep Learning Toolbox, and pretrained ResNet-18/50 weights. The SVM baseline additionally requires Statistics and Machine Learning Toolbox. GPU training requires Parallel Computing Toolbox and a compatible device/driver. Toolbox and license availability will be checked before implementing the baseline; no paid installation will be assumed. GLCM extraction uses image-processing functions, avoiding a new dependency on a local-binary-pattern package.

Raw data, manual reference masks, code, and outputs will be stored separately. Configuration files will record transformations, network initialization, random seed, class order, split identity, and selected checkpoint. Figures and reports will link back to their source inputs. The desktop archive will reference shared data instead of duplicating the complete image collection.

The proposed group allocation will assign Berk Kaan to dataset auditing, preprocessing, and integration; Huseyin Taskanat to reference masks, segmentation/morphology, and texture extraction; and Mohamed Mostafa to model training, metrics, and Grad-CAM. Another member will review each output, especially contour quality, feature dimensions, label mapping, and application consistency. These are proposed responsibilities rather than a calendar schedule.

The deliverables will be a reproducible MATLAB source project, data and mask manifests, a compact baseline/deep/ROI comparison report, a selected deep model, and the upload application with user instructions. The core pipeline will remain usable if the exploratory segmentation fails its checks: its failure will be documented and the full-image configuration will be evaluated. Classification performance, segmentation quality, and software behavior will be reported as separate outcomes, making the project feasible while covering every requested methodological component.
'''
bib=s[s.index('\\begin{thebibliography}'):]
bib=bib.replace('\\begin{thebibliography}{12}','\\begin{thebibliography}{16}')
extra=r'''
\bibitem{otsu} N. Otsu, ``A threshold selection method from gray-level histograms,'' \emph{IEEE Trans. Systems, Man, and Cybernetics}, vol. 9, no. 1, pp. 62--66, 1979, doi: 10.1109/TSMC.1979.4310076.
\bibitem{glcm} MathWorks, ``graycomatrix: Create gray-level co-occurrence matrix from image.'' [Online]. Available: \url{https://www.mathworks.com/help/images/ref/graycomatrix.html}.
\bibitem{svm} MathWorks, ``fitcecoc: Fit multiclass models for support vector machines or other classifiers.'' [Online]. Available: \url{https://www.mathworks.com/help/stats/fitcecoc.html}.
'''
# Remove sources for methods no longer used.
bib='\n'.join(x for x in bib.splitlines() if not x.startswith('\\bibitem{corr}') and not x.startswith('\\bibitem{gaussian}'))
bib=bib.replace('\\end{thebibliography}',extra+'\\end{thebibliography}')
(p/'main.tex').write_text(head+body+bib,encoding='utf-8')
print('source written; examples',len(examples))
