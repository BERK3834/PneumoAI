# V1 teknik inceleme ve deney raporu

Tarih: 2 Aralık 2026. Sürüm: Kaggle V1, dosya adı düzeltmesi ve açıklamalı denetim çıktıları.

## Amaç ve kapsam

Amaç, sonraki görüntü işleme ve üç sınıflı öğrenme deneyleri için izlenebilir bir veri listesi ve tekrarlanabilir bölünme hazırlamaktır. V1 bir sınıflandırıcı eğitmez; görüntüden hastalık tahmini yapmaz. Normal/Bacterial/Viral etiketleri kaynak klasör ve dosya adlarından okunur. Bu etiketleri okumak, modelin başarılı sınıflandırma yaptığı anlamına gelmez.

Veri: https://www.kaggle.com/datasets/paultimothymooney/chest-xray-pneumonia
Özgün kaynak: https://data.mendeley.com/datasets/rscbjbr9sj/2
Ders kısıtları için DERS_UYGUNLUK_TR.md içindeki önceki PDF inceleme kaydı esas alınır; bu çalıştırmada ders belgesi yeniden değerlendirilmedi. Öğretmen onayı iddiası yoktur.

## Nasıl çalışıyor?

1. Açılmış chest_xray kökünü bulur. Doğrudan geçerli kök verilirse onun train/val/test klasörlerini okur; ayrıca bulunan iç içe chest_xray kopyasını tekrar saymaz. Birden fazla aday kök varsa kullanıcıdan açık kök ister.
2. NORMAL dosyalarından Normal; PNEUMONIA dosyalarındaki bacteria/virus parçalarından Bacterial/Viral etiketi çıkarır. Tanınmayan adları tahmin etmez, raporlar.
3. Görüntülerin okunabilirliğini, boyutlarını ve desteklenen piksel biçimini denetler. Açılmış RGB pikselleri, boyut ve veri tipi üzerinden SHA-256 hesaplar; dosya baytı yerine görüntü içeriğini karşılaştırır.
4. Geliştirme havuzundaki aynı etiketli tam kopyadan birini tutar. Testle tam kopya veya konservatif dosya-grubu çakışması olan geliştirme kayıtlarını dışlar. Etiket çatışmasını ayrıca raporlar. Orijinal test görüntülerini değiştirmez; testte bozuk/bilinmeyen/çelişkili kayıt varsa durur.
5. Orijinal train ve küçük val klasörlerini geliştirme havuzunda birleştirir. Dosya grupları ve tam kopya bağlantıları bölünmeler arasında ayrılmaz. Seed=42 ile 1000 grup seçimi arasından üç sınıfın yaklaşık %20 validation hedefine en yakın olanı seçilir. Bu, grup kısıtlı yaklaşık stratifikasyondur; tam %20 garantisi değildir.
6. 8×9 küçültülmüş gri görüntüden 64 bit dHash üretir. Hamming uzaklığı ≤5 olan çiftleri yalnız inceleme adayı olarak kaydeder. Bu eşik nedeniyle hiçbir görüntü otomatik silinmez. ExactPixelMatch sütunu kesin piksel eşleşmesini kaba adaydan ayırır.
7. Manifest, dışlama listesi, kopya çiftleri, dağılım grafiği, ayarlar ve özet oluşturur. Ham dosyaları taşımaz/değiştirmez. Var olan çıktı dizininin üzerine yazmayı reddeder.

V1 içindeki gri dönüşüm ve küçük dHash resmi denetim içindir. Eğitim için 224×224 baseline/CLAHE/CLAHE+Gaussian dosyaları üretmek V2 işidir; V1 run_project bunu başlatmaz. Ortak kod ve testler V2 işlevlerini de içerir.

## Düzeltilenler

- Önceki klasör keşfi hatası düzeltilmişti; üst klasör ve birden fazla kök testleri korundu.
- person447_virus_921_1.jpeg gibi sayısal ek taşıyan geçerli dosyalar artık tanınır. Ek yalnız sayısal olabilir; rastgele metin kabul edilmez. Yeni regresyon testi önce eski kodda hata verdi, düzeltme sonrası geçti.
- Benzerlik CSV'sine ExactPixelMatch; özete doğrulanmamış çift sayısı ve dosya-grubu politikasını açıklayan alanlar eklendi. Kaba benzerlik eşiği sonuçları güzelleştirmek için değiştirilmedi.
- Aynı ortak düzeltmeler V2 kaynak koduna da işlendi; V2 gerçek veri tam ön işlemesi bu teslimin kapsamında değildir.

## Gerçek veri sonucu

Kaynak: C:/Users/ASUS/Desktop/archive/chest_xray
Kaynak görüntü: 5856; kabul: 5377; dışlama: 479.

| Bölünme | Normal | Bacterial | Viral | Toplam |
|---|---:|---:|---:|---:|
| train | 1081 | 1735 | 989 | 3805 |
| validation | 267 | 433 | 248 | 948 |
| test | 234 | 242 | 148 | 624 |

Validation oranı geliştirme havuzu içinde %19.9453. Test orijinal 624 dosyanın tamamıdır. Bu nedenle tüm veriyi yeniden rastgele %80/%20 bölmedik.

Dışlama nedenleri: {"duplicate_development": 26, "filename_group_overlaps_test": 453}.
Önceki çalışmada 5376 kabul/480 dışlama vardı; sayısal dosya eki düzeltmesi sonrası yeni sayılar yukarıdadır. Tanınmayan etiket sayısı sıfırdır.

Benzerlik aday çifti: 653522; farklı splitler arasındaki aday: 306671. Aday havuzundaki tam piksel eşleşme çifti: 6; diğerleri: 653516. Sayılar görüntü değil çift sayısıdır. Testte aynı etiketli kopya notu taşıyan 12 satır korunmuştur.

## Sınırlılıklar ve henüz çözülmemiş incelemeler

- Dosya numarası gerçek hasta kimliği değildir. 979 dosya grubu birden fazla sınıf etiketi içeriyor. Bacteria/virus arasında aynı numarayı aynı konservatif grupta tutmak bazı bağımsız hastaları gereksiz birleştirebilir. Dışlanan 453 görüntünün gerçek hasta sızıntısı olduğu kanıtlanmadı. Bu bir güvenlik tercihi ve örnek kaybı riskidir; gerçek hasta bilgisi olmadan hasta bazlı bağımsızlık garanti edilemez.
- Düşük çözünürlüklü dHash anatomisi benzer röntgenlerde çok sayıda aday üretir. ExactPixelMatch=false olan çiftlerin kopya olup olmadığı doğrulanmadı; hepsi silinmemeli. Eğitim öncesi önceden belirlenmiş bir ikinci aşama görsel inceleme/benzerlik protokolü gerekir. Test performansına bakarak eşik ayarı yapılmamalıdır.
- ReviewRequired=true beklenen ve korunmuş bir uyarıdır. COMPLETED işlem tamamlandı demektir; veri tamamen temiz veya klinik olarak doğrulandı demek değildir.
- Etiketler bağımsız uzman incelemesiyle doğrulanmadı. Sınıflar dengesizdir. Model, accuracy, F1, confusion matrix ve klinik tanı sonucu yoktur.
- Bu Kaggle serisi eski Epic denemelerinden ayrıdır; eski serinin deney sonuçları bu veri için başarı kanıtı değildir.

## Yapılan doğrulamalar

- MATLAB R2025b run_tests: PASS. Üç etiket, sayısal ek, deterministik V1/V2 bölünme, kopya/grup bağlantısı, çatışma/bozuk dosya, test üyeliği, kaynak koruma, 224×224 uint16 PNG dönüşümü ve hata korumaları test edildi.
- Gerçek veri V1 run_project tamamlandı; ayrıntılı günlük TEST_SONUCU.log içinde.
- Manifest bağımsız Python kontrolü: 5856 satır; 624 orijinal test üyesi korunuyor; kabul edilen splitler arasında eşleşen PixelHash veya Group yok; düzeltilen dosyanın Viral etiketi var. Bu kontrol hasta bağımsızlığını kanıtlamaz.
- MATLAB mlint sonucu STATIC_CHECK.txt içinde. ZIP CRC ve iç dosya SHA-256 denetimleri paketleme sırasında uygulanır.

## Başka sohbette inceleme

Bu klasörü veya hazırlanan ZIP'i yükleyin. Önce bu rapor, +cxr/pipeline.m, +cxr/label.m, run_tests.m ve GERCEK_V1_SONUCLARI/summary.json incelensin. Dosya bazlı kanıt manifest.csv ve excluded.csv; çift listelerindeki RowA/RowB, başlık hariç manifestin 1 tabanlı satır numarasıdır. Piksel kopyası ile dosya grubu ve dHash iddiaları ayrı değerlendirilsin. Üç sınıf etiketi kaynağı, test koruması, olası hasta sızıntısı ve sentetik testlerin kapsamı sorgulansın.

ZIP ham görüntüleri içermez; dataset klasörü yer tutucudur. Gerçek görüntüleri açma veya piksel hashlerini yeniden hesaplama için özgün veri gerekir. GERCEK_V1_SONUCLARI içindeki özetler bu makinenin tarihsel mutlak yollarını içerir; başka makinede geçerli yol varsayılmamalıdır. V3–V5 bu inceleme tamamlanmadan geliştirilmedi.
