# V1 ve V1.1 girdilerinden V2 gerçek ön işleme üretimi

Tarih: 5 Aralık 2026

## Yapılan işlem

run_v2 girişine geçildi: v1_kendim manifesti ile v1_1_kendim denetimi birlikte kullanıldı. Yeniden bölünme yapılmadı. Hedef boyut ayarlanabilir; görüntü başına resize/padding ve sınıfa göre ortalama kaydediliyor. 5377 kaynaktan üç yöntemle 16131 uint16 PNG üretildi. V2_GUNCEL aktif kod klasörü ve tarihli V2 ZIP'i oluşturuldu. Eski V1/V1.1 dosyaları korunuyor.

## Doğrulama ve kanıt

MATLAB son run_tests ve gerçek üretim günlüğü: ortak/kaggle_release_checks/v2_final_tests_and_real_20261205.log. Kaynak piksel hashleri doğrulandı; tüm PNG'ler geri okunup uint16 eşitliği ve normalizasyon hatası kontrol edildi. Bağımsız paketleme kontrolünde satırların Path/Class/Group/PixelHash/Status/Split/DHash alanları ve orijinal manifest byte'ları aynı; PNG sayısı ve yolları doğru. Orijinal test 624, ek test 618. İlk Normal önce/sonra görseli incelendi. mlint ve ZIP CRC/SHA kontrolleri geçti.

## Açık kalanlar

V1.1 hasta kimliği belirsizliği, 2802 kalite bayrağı ve ayrıntılı skorlanmayan 3354 pHash adayı sürüyor. DHashMax tutarsızlığı ve dönüşüm bazlı benzerlik yanlış pozitif testleri ayrı açık işler. V2 model eğitimi veya tanı sonucu üretmez. Sonuçlar bunların çözüldüğü anlamına gelmez.

## Sonraki adım

Kullanıcı V2_GORSEL_SONUCLAR.html ve resize_padding.csv ile V2 çıktısını inceleyebilir. Kendi tekrar çalıştırması için V2_GUNCEL/V2_CALISTIR_TR.md kullanılacak. V3–V5 ve model eğitimi için ayrıca sonraki aşama kararı bekleniyor.

