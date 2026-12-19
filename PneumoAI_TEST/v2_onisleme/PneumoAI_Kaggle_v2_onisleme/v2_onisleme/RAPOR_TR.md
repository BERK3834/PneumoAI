# V2 — Üç sınıflı görüntü ön işleme: teknik teslim raporu

## Amaç ve kapsam

Kaggle pediatrik akciğer röntgenlerini Normal, Bacterial, Viral araştırma sınıflarına
ayıran tekrar üretilebilir MATLAB veri hazırlama sistemi. Model henüz eğitilmedi.
Gerçek Kaggle verisi pakete eklenmedi ve gerçek veriyle çalıştırılmış sonuç yoktur.

## Yöntem

1. Tek veri kökü seçimi; yalnız JPG/JPEG/PNG taraması; işletim sistemi yan dosyalarını yok sayma.
2. Klasör ve dosya adı üzerinden sınıf ve geçici grup çıkarımı. Etiketi tahmin edilemeyen kayıt raporlanır.
3. uint8/uint16, tek kare, gri veya RGB görüntü okuma. İndeksli/alpha görüntüler manuel incelemeye ayrılır.
4. Boyut/veri tipi ve RGB'ye genişletilmiş decoded pikseller üzerinden SHA-256.
   Dosya sıkıştırması farklı ama pikseller aynıysa kopya bulunabilir; kayıplı JPEG veya bit derinliği farkı tam eşleşmeyebilir.
5. Etiket çelişkisi, tam kopya, bozuk görüntü, grup çakışması denetimi.
6. Testi koruma; train+val içinden grup korumalı yaklaşık %20 doğrulama; seed 42.
   1000 aday grup seçimi arasında sınıf hedefinden göreli karesel sapması en düşük seçim.
7. dHash 64 bit, Hamming <=5 ile manuel inceleme adayları. Filtrelenmez; gerçek hasta bağımsızlığı iddia edilmez.
8. CSV, JSON, PNG ve otomatik çalıştırma raporu üretimi.

## V2 dönüşümleri

Sabit bit derinliği ölçeklemesiyle im2single [0,1]; RGB ise rgb2gray.
En uzun kenar 224 olacak şekilde bilinear/antialias resize; kısa kenara merkezli siyah pad.
Baseline = resize edilmiş gri görüntü. CLAHE: NumTiles=[8 8], ClipLimit=0.01.
CLAHE+Gaussian: aynı CLAHE ardından sigma=0.5 Gaussian. CLAHE/filtre pad öncesi uygulanır.
Her varyant uint16 PNG olarak saklanır; yaklaşık 1/65535 nicemleme adımı vardır.
Kaynak veriden ortalama/standart sapma öğrenilmez; testten normalizasyon istatistiği çıkarılmaz.
Yeniden okumada im2single kullanılır. Görüntüler esnetilmez; siyah çerçeve normaldir.
İşlem sırasındaki kaynak değişikliği hash ile kontrol edilir.

## Beklenen çıktı ve başarı ölçütü

V1: üç sınıf sayıları, üç split, audit CSV ve distribution grafiği.
V2: aynı manifest/split ve kabul edilen her görüntü başına üç 224×224 tek kanallı PNG;
her sınıftan iki eğitim örneği için orijinal + üç varyant panelleri.
Bu aşamadaki başarı ölçütü veri bütünlüğü ve işlem doğruluğudur. Accuracy/F1 yoktur.
İşlem bitişi COMPLETED ile, inceleme gereksinimi summary.json ReviewRequired ile ayrılır.

## Sınırlılıklar

Dosya adından çıkarılan grup klinik olarak doğrulanmış hasta kimliği değildir.
Testteki aynı etiketli kopyalar korunur: sonraki raporda hem standart hem benzersiz-hash
metrikleri düşünülmeli; şu anda model veya metrik hesaplanmamıştır.
Kaynak etiket hataları ve yaklaşık benzerlikler insan değerlendirmesi gerektirir.
Etiket dışı hastalıklar bu üç sınıflı sistemin kapsamına girmez. Eğitimin başarısı garanti edilmez.
V1 ve V2 aynı veri ve ayarlarla aynı bölünmeyi üretmelidir; veriyi değiştirirseniz bu garanti kapsamı değişir.

## Deney bulguları

Gerçek çalışma bulguları, kullanıcı çalıştırdıktan sonra outputs/run_*/RUN_REPORT_TR.md
ve summary.json içinde otomatik oluşur. Bu raporda ölçülmemiş başarı değeri yazılmamıştır.
Paket testlerinin gerçekleşen durumu DOGRULAMA_TR.md ve doğrulama günlüklerindedir.

Tam kopya ile birbirine bağlanan farklı dosya grupları, diğer görüntülerinin de
ayrı splitlere düşmemesi için bölme öncesi birleştirilir. Orijinal ad grubu
FilenameGroup sütununda, birleşik grup Group sütununda korunur.
