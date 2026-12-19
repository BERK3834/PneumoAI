# V4 teslim raporu — 17 Aralık 2026

Uygulandı: MATLAB uifigure masaüstü uygulaması, yerel görüntü seçimi, orijinal/model girdisi, üç sınıf skoru ve skor farkı, Grad-CAM, deneysel maske,28 el yapımı özellik incelemesi, HTML/JSON/PNG dışa aktarımı. Referans maskeleri ikinci kişinin gezip kontrol etmesi ve hash kilidi için review_masks_v4 eklendi. Son kullanıcının çalıştıracağı Calistir_V4.ps1 app/check/masks/review modlarını sunar.

Model: V3.1 full deneyinde doğrulamayla seçilen ResNet50 baseline. models/selected_model.mat pakete dahil; SHA256 67da9f516756f37d488b0144f37174bd2d38cb7b68829caa0b59ecdd593f5f51. Eğitimde kullanılan ön işleme dosyaları değiştirilmeden kopyalandı ve model hash sözleşmesi korunuyor. V4 yeni model eğitmez, mevcut baseline tahmininde segmentasyon kullanmaz.

MATLAB gerçek model testleri exit0: orijinal tahmin eşitliği, gerçek Grad-CAM üretimi/haritayı orijinal boyuta taşıma, JSON/HTML/PNG dışa aktarım, varolan çıktıya yazmayı reddetme, bozuk görüntü ve kod hash uyumsuzluğu, görünmez uifigure kurulumu. Manuel dosya seçici/tıklama ve farklı ekran boyutları test edilmedi. Test kanıtı DOGRULAMA_KANITLARI içinde. Bir validation görüntüsü kullanıldı; yeni test seti değerlendirmesi veya eğitim yapılmadı.

Statik MATLAB analizinde sözdizimi hatası bildirilmedi; eski annotate_masks dosyasında1ALIGN ve yeni uygulama/testlerde5NOCOMMA biçim uyarısı var. PowerShell ayrıştırması geçti. Arayüz otomasyonu veya ekran kontrolü kullanılmadı.

Açık kalan insan işi:40 gerçek referans maskeyi çizme/ikinci kontrol ve ardından Dice kapısı. Henüz hiçbir referans maske yok; segmentasyon doğruluğu iddia edilmez. Kapı geçerse ayrı ROI deneyi V3.1 ile yapılır. V4 uygulama çalışır, ancak bu segmentasyon çalışmasının tamamlandığı anlamına gelmez. Kullanıcı uygulamanın görünür tıklama akışını kontrol etmeli.
