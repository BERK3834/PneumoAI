# V2.1 MATLAB testleri geçti; eski dHash CSV kaybı ele alındı

Tarih: 11 Aralık 2026

## Yapılan işlem

İlk testte eski V1.1 test CSV dosyasının dHash alanında sayısal dışa aktarma hassasiyet kaybı bulundu (64 bit metin yerine bilimsel gösterim). V2.1 bu eski isteğe bağlı alanı kimlik olarak kullanmıyor; SHA-256 ve sabit bölünme karşılaştırılıyor, V1/V2 ana dHash kontrolü katı kaldı. Yeni test listeleri doğru metin dHash ile yazılıyor. Eski V1.1 dosyası değiştirilmedi.

## Doğrulama ve kanıt

MATLAB R2025b run_v21_tests r2 exit 0. Sentetik 50 kaynak/150 PNG ile V2 ve V2.1 entegrasyonu, kaynak değişimi reddi, çıktı çakışması, düşük disk, eşik kapsamı, 8 dönüşüm/kontrol örneği geçti. 14 MATLAB dosyasında mlint exit 0 ve uyarı yok. Kanıtlar ortak/kaggle_release_checks/v21_tests_20261211_r2.log ve v21_tests_20261211_r2/. İlk başarısız günlük korundu.

## Açık kalanlar

Gerçek veri V2.1 denetimi sürüyor; henüz tamamlandı denemez. Sentetik 3 derece rotasyon kontrolü dHash/pHash eşiklerini aşarak kaçırıldı; bu sistem dönüşüme değişmez ve tam kapsamlı kopya dedektörü değildir. Eşikler klinik kalibrasyon değildir.

## Sonraki adım

Gerçek veri denetimini bitir; bağımsız manifest/çift kapsamı doğrulaması ve ZIP teslimi.

