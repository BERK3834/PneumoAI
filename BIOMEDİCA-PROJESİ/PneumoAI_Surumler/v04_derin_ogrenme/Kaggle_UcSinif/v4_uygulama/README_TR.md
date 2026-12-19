# PneumoAI V4 — Çalışan MATLAB masaüstü uygulaması

## Aç
PowerShell:

    Set-Location 'C:\Users\ASUS\Desktop\PneumoAI_TEST\V4_GUNCEL'
    .\Calistir_V4.ps1 -Mode app

Bu komut sen çalıştırdığında MATLAB masaüstünü ve uygulamayı açar. MATLAB içinde kullanmak istersen Current Folder V4_GUNCEL yap, Command Window'a pneumo_app yaz.

Görüntü yükle → JPEG/PNG/TIFF seç → hesaplamanın bitmesini bekle. Orijinal ve model girdisi, üç sınıfın skorları ve birinci/ikinci skor farkı gösterilir. Grad-CAM seçiliyse CPU üzerinde açıklama haritası da hesaplanır. Sonucu dışa aktar bir üst klasör seçtirir; yeni tarihli klasöre HTML/JSON ve görseller yazar. Var olan çıktı üzerine yazmaz.

## Sekmeler
- Görüntü ve sonuç: Normal/Bacterial/Viral model skorları. Skor yüzdesi kalibre edilmiş hastalık olasılığı değildir.
- Grad-CAM: Gradient-weighted Class Activation Mapping; gradyan ağırlıklı sınıf etkinlik haritası. Seçilen sınıf skoruna duyarlı bölgeler. Padding çıkarılır ve harita orijinal görüntü koordinatlarına döndürülür; lezyon maskesi değildir. Hesaplanamazsa tahmin korunur, haritanın hata durumu yazılır.
- Deneysel segmentasyon: Otsu/morfoloji aday maskesi. 40 insan referansıyla henüz doğrulanmadı. Teslim edilen baseline model bu maskeyi kullanmaz.
- Özellik laboratuvarı: GLCM (Gray-Level Co-occurrence Matrix; gri seviye eş oluşum matrisi) ve yoğunluk tabanlı28 özellik. Görüntü dokusunu inceleme amaçlı; bu tablo derin ağın sınıflandırma başlığına verilmez.

## Model
models/selected_model.mat pakete dahil. V3.1 full deneyinin doğrulama ile seçilen ResNet-50 baseline modeli. Aynı +p31/input.m, segment.m,features.m ve +cxr/read_image.m hashleri kontrol edilir; arayüzde kullanıcı filtre değiştirerek modeli farklı girdiye zorlayamaz. Pilot veya sınıf sırası uyumsuz model reddedilir. Sınıflar Normal/Bacterial/Viral.

V3.1'in kayıtlı624test sonucu: doğruluk%77.7244, makroF1=.768358, makroROC-AUC=.929404. Önceki test maruziyeti var; hasta bağımsızlığı ve klinik doğrulama yok. Bu veri çocuk röntgenlerinden gelir; uygulama röntgen olmayan veya farklı dağılımdaki görüntüleri güvenilir biçimde saptayan bir denetleyici içermez. Yerel eğitim/proje uygulamasıdır.

## Kontrol

    .\Calistir_V4.ps1 -Mode check

Gerçek model tahmini/Grad-CAM/JSON-HTML dışa aktarımı/bozuk dosya ve hash korumaları test edilir. Görünmez arayüz oluşturulur; ekran kontrolü alınmaz. Manuel tıklama ve farklı ekran boyutundaki görünüm kullanıcı tarafından kontrol edilmelidir. Eğitim başlamaz.

## Segmentasyonun kalan insan çalışması
MASKE_ADIMLARI_TR.md dosyasını izle. 40 gerçek referans maske çizilmeden Dice sonucu üretilemez. Otomatik aday maskeyi insan referansı diye kaydetmeyin. Son uygulama bu çalışmayı beklemeden tam görüntüyle tahmin yapar.

dataset klasörü yalnız yer tutucudur; inference için veri setini kopyalama. Model yeni bilgisayarda da aynı sürüm MATLAB ve araç kutularını gerektirir; bağımsız EXE değildir. Çizim ve değerlendirme araçları aynı pakettedir. Eğitim için V31_R2_GUNCEL korunur.
