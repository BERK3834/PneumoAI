# V2 gerçek veri ön işleme raporu — 5 Aralık 2026

V1'in sabit manifesti ve aynı satırları içeren V1.1 denetimi kullanıldı. Kaynak yeniden bölünmedi. V1/V1.1 klasörleri alternatif değildir: V1 etiket/bölünme, V1.1 denetim, V2 görüntü üretimidir.

## Sonuç

- Kabul edilen kaynak: 5377; üretilen uint16 PNG: 16131.
- Yöntemler: baseline, CLAHE, CLAHE+Gaussian. Hedef: 224×224.
- Orijinal test: 624; ek tekilleştirilmiş test: 618.
- Her kabul edilen kaynağın piksel hash'i V1 manifestiyle yeniden karşılaştırıldı.
- Her PNG geri okunup kaydedilen uint16 piksellerle eşitliği doğrulandı. En büyük normalize yuvarlama hatası: 7.688999176e-06.
- Üretim sonrası bağımsız Python kontrolü: tüm satırlarda Path/OriginalSplit/Class/Group/PixelHash/Status/Split/DHash aynı; manifest_input byte düzeyinde V1 ile aynı; PNG sayısı ve bütün kabul edilen çıktı yolları doğru.
- Model eğitilmedi. Kalite/benzerlik uyarıları devam ediyor.

## Sınıfa göre ortalama padding

| Sınıf | Görüntü | Ortalama padding |
|---|---:|---:|
| Bacterial | 2410 | %32.02 |
| Normal | 1582 | %19.07 |
| Viral | 1385 | %33.44 |

Sınıflar arasındaki padding farkları ileride modelin çekim/çerçeve özelliklerini öğrenme riski açısından izlenmeli. Padding sınıf etiketine göre ayarlanmıyor; aynı geometri kuralı uygulanıyor. Ortalama farklar tek başına nedensellik veya model yanlılığı kanıtı değildir.

## Kod ve test kapsamı

Yeni giriş run_v2.m; cxr.preprocess hedef boyutu parametre alıyor ve geometri döndürüyor. CLAHE/Gaussian padding öncesinde uygulanıyor. Dar görüntüde güvenli CLAHE uygulanamıyorsa açık hata veriliyor. Kaynak ve çıktı klasörleri ayrı olmalı; mevcut çıktının üzerine yazılmıyor. Kimliği belirleyen CSV alanları açıkça karşılaştırılıyor; boş isteğe bağlı sütunlarda MATLAB tür çıkarımı hatası giderildi. DHash metin olarak korunuyor.

Son run_tests sentetik entegrasyon testleri; 64/32 hedef boyutları, 2×2 görüntü, aşırı ince görüntüde hata, %50 padding, sabit split, orijinal/ek test listesi ve PNG geri okuma kontrollerini içerir. Sentetik V1.1 girdisi test için fixture'dır; gerçek kalite denetimi diye sunulmaz. Gerçek üretimde kullanıcının v1_1_kendim dosyaları kullanıldı. Çalıştırma günlüğü TEST_SONUCU.log içinde.

## Açık sınırlar

V1.1'deki hasta kimliği belirsizliği, 2802 kalite bayrağı ve ayrıntılı skorlanmayan 3354 pHash çifti devam ediyor. DHashMax yapılandırmasının V1 listesini geriye dönük değiştirmemesi ve JPEG/döndürme/kontrast yanlış pozitif testleri V1.1 açık işleridir. Bunlar ön işlemeyi engellemez; eğitimden önce değerlendirme protokolü kapsamında ele alınmalı. Görsel filtreler hastalık başarısını artırdı iddiası yoktur. V3–V5 başlatılmadı.

## Dosyaların yeri

Gerçek çıktı: C:\Users\ASUS\Desktop\PneumoAI_Ciktilar\v2_20261205
Kod: Desktop/PneumoAI_TEST/V2_GUNCEL
Kendi tekrar çalıştırmanız: V2_CALISTIR_TR.md. Görüntüler teslim ZIP'ine kopyalanmaz; aynı ortak çıktı klasöründen kullanılır. ZIP'te küçük rapor ve örnekler bulunur.
