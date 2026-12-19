# V1.1 teknik inceleme

## Gerçekleştirilen işlemler

V1.1, tamamlanmış V1 manifestini ve özgün görüntüleri yeniden okuyan ayrı MATLAB denetimidir. Mevcut konservatif dosya grubu bölünmesini değiştirmez. Özgün test listesini ve tam piksel kopyaları çıkarılmış ek test listesini üretir. V1 ve V1.1 klasörleri ayrıdır; V1.1 ham görüntüleri taşımaz veya silmez.

Kalite ölçümleri: genişlik/yükseklik, en boy oranı, normalize ortalama ve standart sapma, 16 kutulu histogram, 64×64 Laplasyen varyansı, dış kenar siyahlık payı, doygun piksel oranı. Eşik aşımı `QualityReviewRequired` olarak işaretlenir. Eşikler keşif amaçlıdır, klinik geçerlilik ölçütü değildir. Sınıf başına ortalama yoğunluk/kontrast ayrı raporlanır; farklılıklar ileride modelin görüntü çekim özelliklerini öğrenme riskine işaret edebilir.

Benzerlik aşamaları: V1 dHash adayları, V1.1 pHash Hamming uzaklığı, önceliklendirilmiş en çok 400 çiftte SSIM ve NCC. Yüksek benzerlik de yalnız insan incelemesi adayıdır. Ayrıntılı skorlanmayan çiftler `NaN` olarak kalır; `DetailedEvaluationCapped` bunu belirtir. Hiçbir tahmini benzerlik yüzünden görüntü otomatik çıkarılmaz. Eşikler `configuration.json` dosyasında değiştirilebilir; bunlar geliştirme verisiyle klinik olarak kalibre edilmedi. Test doğruluğuna göre seçilmedi.

## Dataset Limitations

Gerçek hasta kimliği/metadata yoktur. `person` numaraları aynı hastayı kanıtlamaz. V1'deki gruplama konservatif bir dosya adı vekilidir. Grup çakışmasıyla dışlanan görüntülerin gerçekten aynı hastaya ait olduğu iddia edilmez. Hasta bazlı bağımsızlık garanti edilmez. Bakteriyel ve viral etiketler dosya adından okunur; bağımsız klinik uzman doğrulaması yoktur. dHash, pHash, SSIM ve NCC aynı hastayı veya aynı tanıyı kanıtlamaz.

## V1 ve V1.1 karşılaştırması

| Özellik | V1 | V1.1 |
|---|---|---|
| Ana bölünme | Seed 42, grup bazlı | Aynı manifest okunur, bölünme değişmez |
| Orijinal test | Korunur | Aynı 624 üye ayrıca manifest olarak kaydedilir |
| Tam kopyası ayıklanmış test | Yok | Ek ve deterministik liste |
| Piksel kopyası | SHA-256 | V1 sonucu doğrulanır |
| Yakın benzerlik | dHash adayları | pHash, seçilmiş çiftlerde SSIM/NCC |
| Kalite | Okunabilirlik, düşük dinamik aralık | Ölçüm tablosu ve inceleme bayrakları |
| Model eğitimi | Yok | Yok |

V1 referans sayıları: 5.856 ham, 5.377 kabul, 479 dışlama; train 3.805, validation 948, orijinal test 624. V1.1 bu sayıları kodda sabitlemez; manifestten yeniden sayar. Gerçek V1.1 sonuçları `GERCEK_V1_1_SONUCLARI/summary.json` ve sınıf tablolarında bulunur. Bir çalışma `FAILED` ise rapor sonuç yerine geçmez.

## 2 Aralık 2026 gerçek çalışma sonucu

MATLAB R2025b ile `run_v1_1` tamamlandı ve `STATUS.txt` COMPLETED oldu. Orijinal test 624, piksel kopyası ayıklanmış ek liste 618 görüntüdür. Kabul edilen splitler arasında tam piksel hash ve dosya grubu örtüşmesi sıfır; sınıflar arası tam piksel çatışması sıfırdır. dHash splitler arası 306.671 aday çift verdi. pHash koşulunu sağlayan 3.754 çift arasından önceden belirlenen öncelik kuralıyla 400 çiftte SSIM/NCC hesaplandı; kalan 3.354 çift ayrıntılı skorlanmadı. Seçilen 400 çiftin hiçbiri hem SSIM hem NCC ≥0,90 kuralını karşılamadı. Bu, tüm yakın kopyaların yokluğunu kanıtlamaz. Kalite kontrolü 2.802 görüntüyü inceleme için işaretledi; hiçbiri bu nedenle dışlanmadı.

| Sınıf | Ham | Kabul | Dışlama | Dışlama oranı | Grup çakışması dışlaması |
|---|---:|---:|---:|---:|---:|
| Normal | 1.583 | 1.582 | 1 | %0,06 | 0 |
| Bacterial | 2.780 | 2.410 | 370 | %13,31 | 352 |
| Viral | 1.493 | 1.385 | 108 | %7,23 | 101 |

Bacterial sınıfındaki daha yüksek kayıp, konservatif ortak numara gruplamasıyla ilişkilidir; bunun gerçek hasta tekrarını ne ölçüde temsil ettiği bilinmiyor. Etiket ve kalite özellikleri arasında olası ilişki model yanlılığı açısından ayrıca incelenmelidir.

Sentetik `run_tests` aynı MATLAB sürümünde PASS (çıkış kodu 0); V1.1 çıktı dosyaları ve 10 görüntülük yapay testten 9 temsilci seçimi doğrulandı. Sentetik test JPEG yeniden sıkıştırma, hafif döndürme ve tüm benzerlik yanlış pozitiflerini kapsamıyor; gerçek veri sonuçları bu eksik testlerin yerine geçirilmemelidir.

## Bilinen eksikler

Hasta kimliği doğrulaması veri kaynağında bilgi bulunmadığı için yapılamaz. Benzer çiftlerin klinik/görsel nihai kararı otomatik verilemez. SSIM/NCC yüksek hacim nedeniyle yalnız öncelikli çiftlerde hesaplanır; eksik skorlar açıkça belirtilir. 224×224 parametresi mevcut V2 uygulamasında henüz yapılandırılabilir değildir. V2 gerçek görüntü üretimi ve model eğitimi ayrı aşamalardır.
