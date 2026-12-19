# PneumoAI V3.1 — Türkçe kullanım

Yeni median → CLAHE yöntemi, deneysel Otsu/morfoloji maskesi, 28 GLCM/yoğunluk özelliği + SVM kodu, ResNet-18/50 karşılaştırması, ROC-AUC ve tek görüntü tahmini içerir. Eski V3 sonuçları korunur. V4 son uygulama arayüzü bu paket değildir.

## Başlangıç
ZIP'i yeni V31_R2_GUNCEL klasörüne aç. Calistir_V31.ps1 bu klasörün doğrudan içinde olmalı. PowerShell:

    Set-Location 'C:\Users\ASUS\Desktop\PneumoAI_TEST\V31_R2_GUNCEL'
    .\Calistir_V31.ps1 -Mode check

Beklenen: temel test PASS; environment.json. StatisticsInstalled=false ise SVM testi SKIP olur; tam eğitim başlayamaz. MATLAB R2025b mevcut lisansının ürün ekleme ekranında Statistics and Machine Learning Toolbox seçilmeli. Ücretli deneme veya yeni lisans başlatma. GPU ve hazır ResNet ağırlıkları ayrıca kontrol edilir. Önceki sürümde eksik Statistics ürünü R2 doğrulamasında yeniden kontrol edilir; güncel kanıt DOGRULAMA_KANITLARI/v31_svm_verified_20261216.log dosyasındadır.

## Veri yolları
+p31/defaults.m içindeki Raw, V2, V21 alanları mevcut bilgisayara ayarlıdır. Raw: C:/Users/ASUS/Desktop/archive/chest_xray. Yeni dataset kopyalama. Boş dataset klasörü taşınabilir kurulum için ayrılmıştır; kullanırsan Raw alanını kendi chest_xray köküne ayarla.

## Maske referansları
40 örnek listesi bu bilgisayarda zaten hazır:
C:/Users/ASUS/Documents/ChatGPT/BIOMEDİCA-PROJESİ/PneumoAI_Surumler/ortak/v31_masks_20261216

Yeni listede çalışmak istersen PowerShell: .\Calistir_V31.ps1 -Mode prepare
Bu yalnız 40 eğitim görüntüsünün listesini oluşturur. Çıktı yolunu not et. 20 development, 20 control; görüntü kopyası yok.

MATLAB masaüstünü kendin aç. Current Folder V31_R2_GUNCEL olmalı. Command Window'a:

    annotate_masks_v31('C:/Users/ASUS/Documents/ChatGPT/BIOMEDİCA-PROJESİ/PneumoAI_Surumler/ortak/v31_masks_20261216')

Her görüntüde iki akciğer sınırını ayrı çokgen olarak çiz. Her çokgeni çift tıklayarak bitir, iki çizim sonrası Kaydet. Dur dersen sonraki çalıştırma kaydedilmeyen ilk maskeden devam eder. Bu öğrenci referansıdır; klinik uzman maskesi değildir. İkinci ekip üyesi bütün maskeleri görüntüyle karşılaştırmalı. İki kişinin gerçek kontrolü tamamlandıktan sonra:

    approve_masks_v31('MASKE_KLASORU','Cizen kişinin adı','Kontrol eden kişinin adı')
    evaluate_masks_v31('MASKE_KLASORU')

İsim yer tutucularını gerçek kişilerle değiştir; kontrol yapılmadan onay verme. reference_review.json kilitlenir, maskelerin değişmesi değerlendirmeyi durdurur. mask_metrics.csv ve mask_evaluation.json oluşur. ROI kapısı: kontrol medyan Dice≥.80; 20 örneğin en az18'inde akciğer korunması≥%95; sınıf başına fallback≤1. Bu proje ölçütüdür, klinik standart değildir. Eşik başarısızsa tam görüntü kullanılır. Yeni eşik seçmek için kilitli control sonuçlarıyla tekrar ayar yapma.

## Pilot ve tam deney
PowerShell:

    .\Calistir_V31.ps1 -Mode pilot -Device gpu

36 eğitim/18 doğrulama görüntüsü; üç derin aday, iki epoch, batch16. Statistics yoksa yalnız pilotta SVM açık uyarıyla atlanır. Bu durumda pilot tamamlanması SVM testi geçti demek değildir. Batch16 sığmazsa otomatik daha küçük batch veya rastgele ağırlık kullanılmaz; hata kaydı paylaşılır. BN dondurma alternatifi bu sürümde uygulanmadı; GPU pilotu batch16'yı doğrularsa gerekmez.

Statistics kurulduktan ve pilot kontrolünden sonra:

    .\Calistir_V31.ps1 -Mode full -Device gpu

A: dokuz ayarlı klasik SVM karşılaştırması; B/C/D: üç derin aday. ROI onayı için:

    .\Calistir_V31.ps1 -Mode full -Device gpu -Masks 'MASKE_KLASORU'

Maskeler değerlendirme kapısını geçerse E adayı eklenir. Maskeler yoksa B/C/D çalışabilir; segmentasyon çalışması tamamlanmış sayılmaz. Varsayılan10 epoch, batch16; en az5GiB boş alan. Kesilen deney otomatik sürdürülmez; tamamlanan modeller korunur. Yeni komut yeni klasör açar. Tam deney en iyi derin modeli validation ile seçer, seçim kaydını yazıp sonra624 test ve618 ek test raporlar. SVM klasik referanstır, masaüstüne seçilen model derin adaylar arasındadır. Geçmişte test görülmüş olduğu raporda açıkça belirtilir.

## Çıktılar
V31_GORSEL_RAPOR.html; candidates.csv; svm_validation.json (SVM çalıştıysa); seçilmiş selected_model.mat; full modunda test_metrics.json, test_predictions.csv, test_roc.json ve deduplicated_test_metrics.json. Model dosyaları ZIP içinde değildir.

MATLAB Command Window tek görüntü:

    predict_v31('TAM_CIKTI_YOLU/selected_model.mat','GORUNTU_YOLU.jpeg')

Tahmin skoru klinik olasılık değildir. Pilot modeli nihai model diye kullanma. Bu veriyle eğitimden rastgele bir internet röntgeninde güvenilirlik sonucu çıkarılmaz.

## Yöntem özeti
GLCM: Gray-Level Co-occurrence Matrix; gri seviye eş oluşum matrisi. 16 seviye,1/2px mesafe, dört yön; kontrast/homojenlik/enerji/korelasyon; tam/sol/sağ bölgelerden24, yoğunluklardan4 özellik. SVM: Support Vector Machine; destek vektör makinesi; Gaussian çekirdek, eğitimden standardizasyon,9 seçenek.
CLAHE: Contrast-Limited Adaptive Histogram Equalization; kontrastı sınırlı uyarlamalı histogram eşitleme; .01 clip,8×8 tile,256 bin. Median3×3 symmetric sınır, ardından CLAHE; oranlı resize ve merkezî sıfır padding224. Yeni zincir float işler, eski16bitPNG'leri yeniden üretmez.
ROC: Receiver Operating Characteristic; alıcı işletim karakteristiği. AUC: Area Under the Curve; eğri altı alan. Her sınıf bire karşı diğerleri ve makro ortalama. F1 birincil seçim ölçütüdür.
GPU: Graphics Processing Unit; grafik işlem birimi. Eğitim artırması yalnız train: ±5° dönme,±10px öteleme,.95–1.05 izotropik ölçek. Flip yok. BN: Batch Normalization; mini grup normalizasyonu; normal öğrenme davranışı batch16 ile kullanılır.

## Açık kalan işler
40 manuel maske ve ikinci kontrol; gerçek SVM testi için Statistics; yeni tam deney; V4 son arayüz/Grad-CAM. V3.1'in hazırlanması bu işleri kendiliğinden tamamlamaz.

Hazır pilot raporu: C:/Users/ASUS/Documents/ChatGPT/BIOMEDİCA-PROJESİ/PneumoAI_Surumler/ortak/v31_pilot_20261216_r2/V31_GORSEL_RAPOR.html. Bu pilot yeniden çalıştırılmak zorunda değil. Statistics kurulumu kullanıcı tarafından tamamlandı. R2 kanıtlarını incele; tekrar kurulum gerekmez.

