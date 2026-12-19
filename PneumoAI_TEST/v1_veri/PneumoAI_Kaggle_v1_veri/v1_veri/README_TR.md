Güncel gerçek veri sonucu ve bağımsız inceleme rehberi: V1_INCELEME_RAPORU_TR.md. Hazır çıktı kanıtları: GERCEK_V1_SONUCLARI/.

# V1 — Üç sınıflı veri denetimi ve bölünme

## V1.1 ek denetimi: kendi bilgisayarında çalıştır

Önce `run_tests`, ardından yeni bir V1 çıktı klasörü için `run_project`, sonra da yeni bir V1.1 çıktı klasörü için `run_v1_1` çalıştır. Proje klasöründe PowerShell açıp aşağıdaki üç komutu sırayla gir:

```powershell
matlab -batch "run_tests" -logfile "test_v1_1.log"
matlab -batch "run_project('C:/Users/ASUS/Desktop/archive/chest_xray','C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v1_kendi_20261202')" -logfile "v1_kendi.log"
matlab -batch "run_v1_1('C:/Users/ASUS/Desktop/archive/chest_xray','C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v1_kendi_20261202','C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v1_1_kendi_20261202')" -logfile "v1_1_kendi.log"
```

Komutları, içinde `run_project.m` ve `run_v1_1.m` olan ayıklanmış klasörde çalıştır. Her sonuç klasöründe `STATUS.txt` dosyasını aç; `COMPLETED` görmelisin. Aynı adla tekrar denemede üzerine yazılmaz: yalnız çıktı klasörü adını değiştir. İlk komut yapay görüntülerle kodu sınar; sonraki iki komut gerçek veri içindir. `v1_1_kendi_20261202` içinde `summary.json`, `image_quality.csv`, `class_retention.csv`, iki test manifesti ve `similarity_candidates.csv` beklenir. Sonuçlar dosya içeriklerinden tekrar hesaplanır; 5.856 gibi sayıların koda sabitlenmiş olması gerekmez. Gerçek hasta kimliği bilinmediği için hasta bağımsızlığı garanti edilmez. V1.1 test performansı veya hastalık tanısı üretmez.

Bu seri Kaggle/Kermany içindir. Eski Epic Chittagong v01/v02/v03 serisinden ayrıdır.
Bu sürümde model eğitimi, başarı yüzdesi ve tanı tahmini YOKTUR.
Sınıflar gerçek kaynak dosya adlarından belirlenir: Normal, Bacterial, Viral.

Güncelleme 2 Aralık 2026: Found: 0 klasör keşfi hatası düzeltildi; iki sürümün sentetik MATLAB testleri geçti. Ayrıntılar DOGRULAMA_TR.md ve TEST_SONUCU.log içinde.

## Gereksinimler

MATLAB R2021a veya sonrası önerilir; doğrulama makinesinde R2025b bulunuyor.
Image Processing Toolbox ve MATLAB Java desteği gereklidir.
İlk iki sürüm için Deep Learning Toolbox, GPU veya Python gerekli değildir.
Program yeni paket/lisans kurmaz. R2021a uyumluluğu ayrıca test edilmemiştir.

## Veri yerleştirme

1. https://www.kaggle.com/datasets/paultimothymooney/chest-xray-pneumonia üzerinden arşivi indirin (Kaggle oturumu istenebilir).
2. Arşivi açın. Bu paketin dataset/ klasörüne chest_xray klasörünü koyun.
3. Beklenen yollar: dataset/chest_xray/train/NORMAL ve PNEUMONIA;
   dataset/chest_xray/test/NORMAL ve PNEUMONIA; varsa val/NORMAL ve PNEUMONIA.
4. Normal görüntü adları IM-... veya NORMAL2-IM-...; zatürre adları
   person123_bacteria_456.jpeg ya da person123_virus_456.jpeg şeklindedir.
   Dosya adlarını değiştirmeyin, sınıfları elle tahmin etmeyin.

Sizin veri yolunuz zaten uygun: `C:\Users\ASUS\Desktop\archive\chest_xray`.
Bu klasörü proje içine kopyalamanız gerekmiyor. Komutlarda bu mevcut adresi kullanacağız.
İndirilen arşiv `archive.zip` adını taşısa da yeniden adlandırmayın; program ZIP'i değil,
açılmış `chest_xray` klasörünü okuyacak.

ZIP dosyasını açmadan dataset içine bırakmak yeterli değildir.
Kaggle arşivindeki tekrarlanan dizinler iki kez sayılmaz. Birden fazla bağımsız kök
bulunursa işlem durur. Gerçek train/test kökünü açıkça belirtin:
`run_project('C:/veri/chest_xray')`.

## Adım adım: nereye tıklayıp ne yazacağım?

1. Dosya Gezgini'nde indirdiğiniz ZIP dosyasını bulun. Üzerine sağ tıklayın → **Tümünü ayıkla**.
   Varsa ilk olarak `PneumoAI_Kaggle_v1_veri.zip` dosyasını ayıklayın.
2. Ayıklama hedefi olarak örneğin `C:\Users\ASUS\Desktop\PneumoAI_Test\v1_veri` seçin.
   ZIP içinde sürüm klasörü bulunduğundan gerekirse bir alt klasöre daha girin. Çalıştırma klasöründe `README_TR.md`, `run_project.m`, `run_tests.m` ve `+cxr` klasörleri görünmeli.
3. Bu ayıklanmış klasör açıkken Dosya Gezgini'nin en üstteki adres çubuğuna tıklayın,
   `powershell` yazın ve Enter'a basın. Siyah terminal açılır.
4. Önce MATLAB kodunun yapay örnek testini çalıştırın:

```powershell
matlab -batch "run_tests" -logfile "test_log.txt"
```

Test başarılıysa terminalde `PASS:` ile başlayan satır ve sıfır çıkış kodu görürsünüz.
Hata çıkarsa sonraki komutu çalıştırmayın; `test_log.txt` içeriğini paylaşın.

5. Test başarılı olduktan sonra gerçek veri denetimini/işlemesini başlatın:

```powershell
matlab -batch "run_project('C:/Users/ASUS/Desktop/archive/chest_xray','C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v1_yeni_kontrol')" -logfile "run_log.txt"
```

6. Çalışma bitince `run_log.txt` içinde `COMPLETED` yazısını bulun. Masaüstündeki
`PneumoAI_Ciktilar\v1_yeni_kontrol` klasörünü açın. Orada `RUN_REPORT_TR.md`, `summary.json`,
`manifest.csv` ve sınıf dağılım grafiği bulunmalı.

`matlab` komutu bulunamazsa tam MATLAB yoluyla deneyin:

```powershell
& 'C:\Program Files\MATLAB\R2025b\bin\matlab.exe' -batch "run_tests" -logfile "test_log.txt"
& 'C:\Program Files\MATLAB\R2025b\bin\matlab.exe' -batch "run_project('C:/Users/ASUS/Desktop/archive/chest_xray','C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v1_yeni_kontrol')" -logfile "run_log.txt"
```

Dataset'i başka yere taşıma, `archive.zip` dosyasının adını değiştirme veya ZIP'in içine
tekrar dataset kopyalama gerekmez. V1 ve V2 aynı kaynak klasörünü okur; çıktı klasörleri ayrıdır.
Çıktı klasörü zaten varsa komutta son klasör adını `/v1_ikinci` olarak değiştirin.

## Ne görmeliyim?

- `STATUS.txt`: COMPLETED. Bu yalnız işlem tamamlandığını bildirir.
- `manifest.csv`: her kaynak görüntü, etiket, dosya grubu, hash, eski/yeni split, durum.
- `excluded.csv`: geliştirme verisinden çıkarılan kayıtlar ve gerekçeleri.
- `duplicates.csv`: decoded-pixel SHA-256 tam eşleşmeleri; RowA/RowB manifest satırlarıdır (başlık hariç 1 tabanlı).
- `near_duplicate_candidates.csv`: dHash yakınlık adayları. Bunlar doğrulanmış kopya değildir.
- `summary.json`: train/validation/test × Normal/Bacterial/Viral sayı matrisi; gerçekleşen doğrulama oranı.
- `class_distribution.png`: üç sınıfın üç split'teki sayıları.
- `config.json`: sabit deney ayarları.
- `RUN_REPORT_TR.md`: gerçek çalıştırmanızdan üretilen sonuç raporu.

`ReviewRequired=true` ise dışlanan, kalite/tekrar uyarısı veya splitler arası benzerlik
adayı vardır. CSV kayıtlarını inceleyin; COMPLETED yazması veri temizliği garantisi değildir.
Üç sınıfın her birinde eğitim, doğrulama ve test sayısı sıfırdan büyük olmalıdır.
İnceleme bitince run_log.txt, summary.json ve RUN_REPORT_TR.md'yi paylaşmanız yeterli.
Başlangıçta yalnız dağılım ve işlenmiş görüntü görülür; model tahminini v4'te planlıyoruz.

## Bölme ve denetim politikası

Orijinal test üyeleri korunur. Testte okunamayan, etiketi bilinmeyen veya çelişkili
tam kopya bulunursa rapor bırakılıp işlem durur; sessizce test küçültülmez.
Aynı etiketli test kopyaları korunur ve raporlanır. Testle tam kopya veya dosya-grubu
örtüşmesi olan geliştirme kayıtları dışlanır. Geliştirmede aynı etiketli tam kopyadan
tek kayıt tutulur; çelişkili tam kopyaların tümü dışlanır.

Orijinal train ve küçük val klasörü geliştirme havuzudur. Seed=42 ile grup bazlı,
sınıf sayılarını %20 validation hedefine yaklaştıran deterministik bölme yapılır.
Grup bütünlüğü nedeniyle tam %20 garanti edilmez; gerçekleşen oran raporlanır.
Pneumonia person numaraları bacteria/virus arasında muhafazakâr biçimde aynı grup
sayılır; numaranın farklı kişiler için tekrar kullanılmış olması mümkündür.
Normal için IM ve NORMAL2-IM ayrı ad uzaylarıdır. Hiçbiri doğrulanmış hasta kimliği
değildir. Yakın benzerlik kontrolü tüm sızıntı türlerini yakalayamaz.

## Sürüm sırası

1. v1: veri denetimi, üç etiket, bölme ve rapor — bu teslim.
2. v2: gri görüntü, orantılı 224×224 resize/pad, üç yöntem ve örnekler — bu teslim.
3. v3: planlanan klasik ML karşılaştırması ve eğitim/doğrulama ölçümleri.
4. v4: planlanan üç çıkışlı CNN ve açıklanabilirlik.
5. v5: planlanan görüntü yüklemeli MATLAB uygulaması, son değerlendirme ve teslim.

V3–V5 henüz oluşturulmadı. Kullanıcı v1/v2 gerçek veri çıktılarını onaylamadan sonraki
aşamalara geçilmeyecek. Sonraki modeller validation üzerinden seçilecek; test sonuçlarıyla
ayar yapılmayacak. Eski Epic V6 test sonuçları bu yeni Kaggle deneyinin başarımı değildir.

Ayrıntılı ders uygunluğu: DERS_UYGUNLUK_TR.md. Teknik rapor: RAPOR_TR.md.
Doğrulama durumu: DOGRULAMA_TR.md. Kodlar bu görev için hazırlanmıştır;
GitHub projesinin eğitilmiş modeli veya doğruluk iddiası bu pakete aktarılmamıştır.

Tam kopya ile birbirine bağlanan farklı dosya grupları, diğer görüntülerinin de
ayrı splitlere düşmemesi için bölme öncesi birleştirilir. Orijinal ad grubu
FilenameGroup sütununda, birleşik grup Group sütununda korunur.
