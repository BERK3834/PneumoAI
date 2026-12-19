# Teslim doğrulaması — 26 Kasım 2026

## Ortam ve sonuç

- MATLAB 25.2.0.3150157 (R2025b), Update 4 kullanılarak gerçekten çalıştırıldı.
- Image Processing Toolbox lisansı ve `adapthisteq` erişimi doğrulandı.
- Son tam test çalışması: **7 başarılı, 0 başarısız, 0 eksik**; 50.1228 saniye.
- 11 MATLAB `.m` dosyasında `checkcode(...,'-id')`: **0 açık uyarı**.
- R2021a uyumluluğu için eski `verLessThan` sürüm kontrolü bilinçli olarak
  korunmuştur; bu satırın yeni API önerisi açıklamalı olarak bastırılmıştır.
- R2021a dahil başka MATLAB sürümlerinde çalıştırılmadı.

## Gerçekte test edilenler

26 sentetik PNG: iki sınıfın her birinde 10 training ve 3 test örneği.
RGB ve grayscale girişler birlikte kullanıldı. Üç varyantla toplam 78 MAT
ve 78 PNG çıktısı üretildi. Her sınıfta 8 training / 2 validation / 3 test
doğrulandı. Görüntüler 224×224 single [0,1], siyah padding ve 16-bit PNG
kuantizasyon toleransı bakımından denetlendi. Manifest'in test atamaları
değişmedi; ikinci çalışmada aynı split elde edildi.

Testler ayrıca bozuk PNG, yanlış yerdeki görüntü, train/test arasında tam
kopya, sınıflar arasında etiket çelişkisi, boş dataset, çıktı üzerine yazma
engeli, dataset içine çıktı yazma engeli, uint16 okuma ve SHA-256 bilinen
`abc` örneğini kapsadı. Başarısız denetimde kaynakların korunması ve hata
summary'sinin yazılması doğrulandı. Önce/sonra PNG üretimi kontrol edildi.

## Henüz doğrulanmayanlar

**Gerçek Epic Chittagong V6 dosyaları mevcut değildi. Gerçek veri setinde
çalıştırılmadı.** Veri sayıları, gerçek görüntü kalitesi, tanısal içerik,
yakın kopyaların doğruluğu ve hasta bağımsızlığı bu testlerden çıkarılamaz.
EXIF yönlerinin tümü, saydam/indexed görüntüler ve bütün desteklenen
formatlar için ayrı çalışma zamanı testleri yapılmadı.

Eski `PneumoAI_Preprocessing.zip` çalışma klasöründe ve sohbetin erişilebilir
eklerinde bulunmadı. Önceki sohbet okunmuş, sistem istenen özelliklere göre
MATLAB'da yeniden yazılmıştır; eski Python koduyla birebir eşdeğerlik testi
yapılmamıştır. Paket `dataset/` klasörünü boş olarak içerir.

## Tekrar kontrol

MATLAB'da paket klasörünü açıp `run_tests` çalıştırın. Testler gerçek dataset
yerine kendi geçici sentetik dosyalarını kullanır ve yalnız o geçici klasörü
temizler. Gerçek veri için `run_preprocessing` ardından `summary.json`,
`audit.csv`, `manifest.csv` ve örnek görüntüleri inceleyin.
