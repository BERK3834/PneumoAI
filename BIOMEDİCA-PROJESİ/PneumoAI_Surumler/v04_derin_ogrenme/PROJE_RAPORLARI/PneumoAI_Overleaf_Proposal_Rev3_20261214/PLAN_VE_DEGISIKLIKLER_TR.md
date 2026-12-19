# Rev3 — Projenin uygulanacak yöntem planı

Bu revizyon ileriye dönük proposal ve sistem tasarımıdır. MATLAB eğitim kodu değiştirilmedi; yeni karşılaştırmalar, segmentasyon ve SVM henüz uygulanıp test edilmedi. Önceki eğitim sonuçları bu yeni yöntemin başarısı olarak sunulmaz.

## Kimlikler

- Berk Kaan — 2211011007
- Huseyin Taskanat — 2311011099
- Mohamed Mostafa — 2211011095
- Abdullah Gül Üniversitesi, Elektrik-Elektronik Mühendisliği.

Adlar verilen biçime göre yazıldı; Berk Kaan için ayrıca soyadı uydurulmadı. İngilizce kurum adı Department of Electrical and Electronics Engineering / Abdullah Gül University olarak kullanıldı.

## Seçilen deneyler

| Deney | Model ve girdi | Soru |
|---|---|---|
| A | 28 GLCM/yoğunluk özelliği + SVM, işlenmiş tam görüntü | Basit doku modeli nasıl sonuç verir? |
| B | ResNet-18, işlenmiş tam görüntü | Daha hafif ağ referansı |
| C | ResNet-50, işlenmiş tam görüntü | Ana derin öğrenme adayı |
| D | ResNet-50, kontrast/median uygulanmayan tam görüntü | Median + CLAHE zincirinin toplam katkısı |
| E | ResNet-50, işlenmiş ROI kırpımı | Segmentasyon destekli kırpmanın katkısı |

ROI: Region of Interest, ilgi bölgesi. GLCM: Gray-Level Co-occurrence Matrix, gri düzey eş oluşum matrisi. SVM: Support Vector Machine, destek vektör makinesi. Bütün deneyler aynı kabul edilmiş üyelikte; model seçimi doğrulama macro-F1 ile yapılır. C/D karşılaştırması iki filtrenin tek tek katkısını ayırmaz. E, maske kontrolünden geçerse çalıştırılır; maske hataları gizlenmez.

## Veri ve ön işleme

Yerel dosya sayımı: train 5216, val 16, test 624; toplam 5856. Normal 1583, Bacterial 2780, Viral 1493. Bunlar yeni bir audit sonrası kabul sayıları değildir. Test korunur; train+val geliştirme havuzundan yaklaşık %20 doğrulama ayrılır. Dosya numaraları kesin hasta kimliği kabul edilmez. Dersin izin kontrolü kullanıcı tarafından doğrulanmış bilgi olarak proposalda ifade edildi; bu işlemde yasaklı PDF bağımsız incelenmedi.

Tam görüntü veya kontrol edilmiş ROI → gri ton → veri tipine göre [0,1] → oran koruyan bilinear resize → işlenmiş kolda 3×3 median/symmetric sınır → CLAHE 8×8 bölge, 0.01 ClipLimit, 256 bin/uniform → merkezli sıfır dolgu → 224×224 → aynı gri kanalın üç tekrarı → hazır ağ giriş ölçeği.

Gaussian bu revizyonda kaldırıldı. Median da kanıtlanmış ideal filtre değildir; tam zincir işlenmemiş referansla sınanacaktır. Float hesaplama, gerekiyorsa 8-bit kayıpsız PNG önbelleği kullanılacak; önceki 16-bit dosyalar silinmeyecek veya topluca dönüştürülmeyecek. Yeni cache sözleşmesi uygulama ham görüntü yolu ile eşleştirilecek.

## Segmentasyon ve morfoloji

512 uzun kenarlı ayrı çalışma görüntüsü; central thorax penceresinde Otsu koyu bölge adayı; dış arka planın temizlenmesi; disk yarıçapı 2 opening, 5 closing, hole filling; %0.5'ten küçük bileşenleri silme; iki taraflı büyük bileşenleri seçme. Birleşik maske %10–70 alan ve iki taraf kontrolünden geçmeli. Birleşik kutu %5 genişletilip özgün görüntüden kırpılacak. Maske içindeki görüntü siyaha boyanmayacak. Boş/tek taraflı/hatalı sonuçta tam görüntüye dönüş kaydedilecek. Otsu gerçek akciğer segmentasyonunu garanti etmez.

40 geliştirme görüntüsünde elle maske: 20 ayar, 20 ayrı kontrol; her grupta üç sınıf. İkinci öğrenci incelemesi; uzman maskesi iddiası yok. Dice, IoU (Intersection over Union; kesişim/birleşim), sınıfa göre hata/fallback ve kırpımda referans akciğer tutma oranı raporlanacak. Kontrol kapısı: median Dice ≥0.80, 20 görüntünün en az 18'inde ≥%95 referans akciğer korunması, bir sınıfa özgü sistematik başarısızlık olmaması. Bunlar önceden belirlenen proje kapılarıdır. Sağlanmazsa segmentasyon sonucu raporlanır, sınıflandırıcı tam görüntüyle kalır.

## Özellikler ve öğrenme

GLCM: sabit 16 gri seviye, 1/2 piksel uzaklık, 0/45/90/135 derece, symmetric. Contrast, homogeneity, energy ve correlation; dört yön ortalaması. Tam alan + sol yarı + sağ yarı: 4×2×3=24 değer. Ortalama, standart sapma, %10/%90 yoğunluk yüzdelikleri ile 28 özellik. Padding çıkarılır. Özellik standardizasyonu ve sabit sütun silme yalnız eğitimde öğrenilir. Korelasyonun sabit alanda tanımsızlığı açık bir sıfır kuralı/kalite bayrağıyla ele alınır.

RBF (Radial Basis Function; radyal taban fonksiyonu) SVM, one-versus-one ECOC (Error-Correcting Output Codes; hata düzeltmeli çıkış kodları); C ∈ {0.1, 1, 10} ve ölçek ∈ {1, √d, 2√d} şeklindeki 9 ayar doğrulamayla seçilir. Buradaki ölçek listesi 1, √d, 2√d'dir; d eğitimden kalan özellik sayısıdır.

ResNet-18/50 hazır ImageNet ağırlıkları, üç çıkış, tüm öğrenilebilir parametrelerde ince ayar; Adam 1e-4, momentler 0.9/0.999, mini-batch 16. Başlangıç 10 epoch, yalnız doğrulama gerekçesiyle ve testten önce karşılaştırılabilir biçimde en fazla 20'ye uzatma. Sınıf ağırlıkları eğitimde N/(3nc). Batch 16 bellek kontrolü geçmezse sessizce farklı ayar uygulanmayacak. Batch 8 için BN (Batch Normalization; yığın normalizasyonu) istatistiklerini sabit tutan ayrı ve test edilmiş yol gerekir; yalnız öğrenme katsayılarını sıfırlamak yeterli değildir.

Yalnız eğitimde ±5 derece dönüş, ±10 piksel öteleme, 0.95–1.05 zoom. Flip ve başlangıç parlaklık artırımı yok. Hazır ağ temsilleri ResNet-18'de 512, ResNet-50'de 2048 havuzlanmış değer; bunlar etiketlenmiş klinik özellikler değildir.

## Değerlendirme ve uygulama

Macro-F1 birincil; sınıf precision/recall/F1, dengeli doğruluk, doğruluk, confusion matrix ve one-versus-rest ROC-AUC eklendi. AUC skor sıralaması kullanır, kalibre olasılık gerektirmez. Seçim testten önce kilitlenir. Daha önce kullanılan mevcut testin tekrar bağımsız/hiç görülmemiş hale gelmediği korunmalı; geçmiş maruziyet açıklanmalı. Yeni sonuçlara göre aynı test üzerinde ayar yapılıp bağımsız başarı iddia edilmemeli.

App Designer uygulaması: yükle, özgün/işlenmiş görüntü, üç skor/tahmin, Grad-CAM, yerel rapor. Grad-CAM (Gradient-weighted Class Activation Mapping; gradyan ağırlıklı sınıf etkinleştirme haritası) tek açıklama yolu; ROI ve padding koordinatları geri eşlenir, hastalık maskesi diye sunulmaz.

Gerekenler: MATLAB + Image Processing + Deep Learning + hazır ağ ağırlıkları; GPU için Parallel Computing; SVM için Statistics and Machine Learning Toolbox. Araç kutusu erişimi kurulmadan kontrol edilmeli, ücretli paket varsayılmamalı. 40 referans maskesi ve yeni deneylerin hesap süresi gerçek ek iş yüküdür. Takvim eklenmedi; kısa önerilen görev dağılımı eklendi. Hastanede kullanım hedefi yok.
