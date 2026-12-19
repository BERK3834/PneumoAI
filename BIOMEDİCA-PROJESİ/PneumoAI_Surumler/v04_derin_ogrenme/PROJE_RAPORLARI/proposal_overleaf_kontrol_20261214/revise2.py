from pathlib import Path
import re
r=Path(__file__).resolve().parent.parent
p=r/'PneumoAI_Overleaf_Proposal_Rev2_20261214'
s=(r/'PneumoAI_Overleaf_Proposal_20261214/main.tex').read_text(encoding='utf-8')
start=s.index('\\begin{table}[t]\n\\caption{Proposed Group Work Packages')
end=s.index('\\section{Expected Deliverables and Conclusion}',start)
s=s[:start]+s[end:]
s=s.replace('Implementation Resources, Risks, and Work Plan','Implementation Resources and Risk Controls')
s=s.replace('Pixel-level lesion detection, clinical deployment, hospital information-system integration, and automatic recognition of every out-of-distribution image will remain outside the required scope.', 'The project will be a local educational image-classification application. Hospital deployment will not be a project objective; pixel-level lesion detection and automatic recognition of every out-of-distribution image will not be required.')
s=s.replace('A broader clinical system would require external evaluation and requirements beyond the scope of this course project.','The project will stop at a local upload-to-label prototype and its dataset-based evaluation.')
s=s.replace('The interface will be developed with MATLAB App Designer or programmatic user-interface components.','The interface will be developed with MATLAB App Designer.')
s=s.replace('Gradient-based visual explanations will be considered a supporting feature rather than proof of correct reasoning.','Grad-CAM will provide a supporting visualization rather than proof of correct reasoning.')
s=s.replace('Optional Grad-CAM','Grad-CAM overlay')
s=s.replace('Supporting visual explanations will be included only if they can be generated and interpreted reliably.','Grad-CAM will be the planned visual explanation method, with an explicit error state if a map cannot be generated.')
s=s.replace('and visual explanation examples if that feature is validated','and checked Grad-CAM examples')
insert=r'''
\subsection{Planned Feature Representation}
The classifier will use learned deep features, not a fixed list of manually measured disease signs. With the standard ResNet-50 backbone and a $224\times224$ input, the final spatial representation is expected to contain $7\times7\times2048$ activations. Global average pooling will reduce each channel to one value, producing a 2048-dimensional feature vector before the three-output fully connected layer\cite{he}. The loaded MATLAB graph and activation dimensions will be checked rather than inferred from a layer name alone.

Table~\ref{tab:features} lists the representation levels and their relationship to grayscale radiographs. These are intended capabilities of convolutional representations, not guarantees that specific channels will encode specific pathology. No channel will be named ``bacterial feature'' or ``viral feature'' without evidence. The pooled vector will remain inside the classifier; it will not feed an additional support vector machine or random forest.

\begin{table}[t]
\caption{Feature Representation and Intended Role}
\label{tab:features}
\centering\small
\begin{tabularx}{\columnwidth}{@{}p{0.28\columnwidth}Y@{}}
\toprule
Representation & Relationship to the images and use \\
\midrule
Early convolution responses & Local grayscale transitions, edges and gradients; possible inputs to higher-level patterns, also sensitive to ribs and text. \\
Intermediate responses & Combinations of local textures and contrast patterns across neighborhoods; no fixed texture-to-etiology rule. \\
Late spatial feature maps & Broad spatial configurations learned from the training labels; retained for Grad-CAM before pooling. \\
2048 pooled values & Global average of each final feature channel; compact learned representation for the three-class head. \\
Three output scores & Softmax-normalized classifier outputs in fixed Normal/Bacterial/Viral order; not handcrafted image features. \\
\bottomrule
\end{tabularx}
\end{table}

\subsection{Morphological Operations: Explicit Decision}
Erosion, dilation, opening, closing, and binary hole filling will not be applied to the classifier input. Such operations normally modify shapes or clean a segmentation mask; this project has no validated binary lung mask to clean. Applying an arbitrary structuring element to grayscale radiographs could erase fine structures or enlarge bright regions without evidence that this helps the three labels. Consequently, no morphology radius will be selected simply to add another image-processing technique. Centered padding, resizing, Gaussian smoothing, and convolutional feature extraction are separate operations and will not be described as mathematical morphology. This decision keeps the input transformation reproducible and avoids an unvalidated segmentation dependency.

'''
s=s.replace('\\section{ResNet-50 Training Plan}',insert+'\\section{ResNet-50 Training Plan}')
start=s.index('\\subsection{Supporting Grad-CAM View}')
end=s.index('\\section{Implementation Resources',start)
s=s[:start]+r'''\subsection{Grad-CAM Saliency Map}
Gradient-weighted class activation mapping (Grad-CAM) will be the selected saliency visualization\cite{gradcam,matlabcam}. The target will default to the predicted class; the interface may also show either alternative class with an explicit label. The last spatial feature layer before global pooling will be selected after inspecting the loaded ResNet-50 graph. For class score $y^c$ and feature channel $A^k$, the map will follow
\begin{equation}
\alpha_k^c=\frac{1}{Z}\sum_{i,j}\frac{\partial y^c}{\partial A^k_{ij}},\qquad
L^c=\operatorname{ReLU}\!\left(\sum_k\alpha_k^c A^k\right),
\end{equation}
where $Z$ is the number of spatial positions and ReLU is the rectified linear unit that retains positive values. MATLAB's \texttt{gradCAM} interface will be checked against the installed release, and the selected feature and score layers will be recorded.

The coarse map will be resized to the prepared canvas for display. Padding offsets will be removed before a map is overlaid on the original image; the remaining image region will be resized back to the source geometry. Display normalization will be identified as relative importance, not a probability scale. A constant or invalid map will trigger an explanation-unavailable message rather than a misleading colored overlay.

Grad-CAM will not provide a lesion mask or establish the biological cause of an image pattern. No expected focal-bacterial or diffuse-viral map shape will be enforced. Correct and incorrect cases from each class will be inspected using a recorded sampling rule. Separate raw-gradient saliency or SmoothGrad methods will not be added to the required workflow; Grad-CAM supplies one manageable, class-specific view. A visualization failure will leave the saved classifier prediction intact and visibly mark the missing map.

''' + s[end:]
s=s.replace('Adam (adaptive moment estimation) will use estimates of gradient moments to adapt parameter updates\\cite{adam}.','Adam (adaptive moment estimation) will use estimates of gradient moments to adapt parameter updates\\cite{adam}. The initial moment-decay factors will be 0.9 and 0.999; the implementation configuration will record these explicitly.')
s=s.replace('\\bibitem{gradcam}', '\\bibitem{matlabcam} MathWorks, ``gradCAM: Explain network predictions using Grad-CAM.'' [Online]. Available: \\url{https://www.mathworks.com/help/deeplearning/ref/gradcam.html}. Accessed: Dec. 14, 2026.\n\\bibitem{gradcam}')
# No timetable, role allocation, or retrospective implementation claims.
assert 'Team Responsibilities and Acceptance' not in s and 'Week 1' not in s
(p/'main.tex').write_text(s,encoding='utf-8')
readme=(r/'PneumoAI_Overleaf_Proposal_20261214/README_OVERLEAF_TR.md').read_text(encoding='utf-8')
readme=readme.replace('PneumoAI_Overleaf_Proposal_20261214.zip','PneumoAI_Overleaf_Proposal_Rev2_20261214.zip').replace('DEGERLENDIRME_TR.md','DEGISIKLIKLER_TR.md').replace('Tarih/takvim ve veri seti izin kontrolünü','Veri seti izin kontrolünü')
(p/'README_OVERLEAF_TR.md').write_text(readme,encoding='utf-8')
(p/'DEGISIKLIKLER_TR.md').write_text('''# Revizyon 2 — seçilen teknik plan

Zaman çizelgesi, haftalık iş bölümü ve Team Responsibilities and Acceptance bölümü kaldırıldı. Hastanede/klinikte kullanım hedeflenmiyor; amaç yerel MATLAB eğitim projesi. Kısa skor/etiket sınırlamaları doğru yorumlama için korundu.

## Kullanılacaklar

- Veri: Kaggle Chest X-Ray Images (Pneumonia); dosya adlarından Normal/Bacterial/Viral etiketleri. Orijinal test korunur, geliştirme havuzunun yaklaşık %20'si doğrulama olur.
- Ön işleme: gri ton → veri tipine göre [0,1] ölçek → oran koruyan 224 sınırına bilinear resize → CLAHE (8×8 bölge, ClipLimit 0.01, uniform) → Gaussian (sigma 0.5 piksel, 3×3, replicate sınır) → merkezli sıfır dolgu → üç aynı gri kanal → ağın beklediği giriş ölçeği.
- Ağ: ImageNet ağırlıklı ResNet-50, üç çıkışlı son katman, bütün öğrenilebilir katmanlarda ince ayar. İkinci sınıflandırıcı eklenmez.
- Eğitim: Adam, öğrenme oranı 1e-4, moment katsayıları 0.9/0.999, mini-batch 8, başlangıç 10 epoch. En iyi doğrulama macro-F1 kontrol noktası saklanır. 10 epoch optimal/yeterli ilan edilmez; değişiklik gerekirse yalnız doğrulama üzerinde, test açılmadan yapılır.
- Dengesizlik: ağırlıklı çapraz entropi; sınıf ağırlıkları yalnız eğitim sayılarından.
- Artırma: yalnız eğitimde ±5 derece ve her eksende ±4 piksel kaydırma; diğer kümelerde deterministik hazırlama.
- Özellikler: erken kenar/yoğunluk yanıtları, ara doku/kontrast birleşimleri, geç mekânsal haritalar ve global ortalama havuzlama ile 2048 değer. Bunlar öğrenilen temsillerdir, kanıtlanmış hastalık işaretleri değildir. Özellik tablosu eklendi.
- Açıklama: tek Grad-CAM yöntemi; sınıf seçimi, formül, dolgunun çıkarılması, haritanın özgün görüntüye geri eşlenmesi ve geçersiz harita davranışı açıklandı.
- Uygulama: MATLAB App Designer; görüntü yükleme, öncesi/sonrası, üç skor/tahmin, Grad-CAM ve yerel sonuç özeti.

## Kullanılmayacaklar ve nedeni

Erosion/dilation/opening/closing/hole filling ana girdiye uygulanmayacak. Bunlar için doğrulanmış akciğer maskesi veya gösterilmiş ihtiyaç yok; yapıları değiştirme riski var. Morphology (matematiksel morfoloji) bölümü bu kararı açıklar. Zorunlu U-Net/Otsu, GLCM/LBP/Gabor, SVM/RF, ham gradyan saliency ve SmoothGrad eklenmez; özellik öğrenimi ResNet-50 içinde kalır. Korelasyon yalnız görüntü benzerliği denetiminde kullanılır.

## Gerekenler

MATLAB, Image Processing Toolbox, Deep Learning Toolbox ve ResNet-50 hazır ağırlıkları; GPU için uygun cihaz/sürücü ve Parallel Computing Toolbox. Veri kaynağı/lisansı ve dersin yasaklı listesi ayrıca doğrulanmalı. Ekip bilgisi yer tutucuları doldurulmalı. Tekrar veri/eğitim yapılmadı, mevcut MATLAB kaynakları değiştirilmedi. Önceki proposal dosyaları korundu.
''',encoding='utf-8')
print(p)
