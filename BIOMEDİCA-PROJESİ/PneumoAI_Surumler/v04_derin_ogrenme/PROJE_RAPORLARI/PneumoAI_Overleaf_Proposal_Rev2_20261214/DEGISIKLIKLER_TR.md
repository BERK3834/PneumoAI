# Revizyon 2 — seçilen teknik plan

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
