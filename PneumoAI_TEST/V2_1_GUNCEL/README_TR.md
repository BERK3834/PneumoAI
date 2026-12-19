# PneumoAI V2.1 — veri denetimini tamamlama ve eğitim hazırlığı

V2.1, V2'nin üzerine eklenen ayrı bir denetim sürümüdür. Normal / Bacterial / Viral etiketleri ve V1 bölünmesi korunur. Model eğitmez, hastalık tahmini yapmaz ve mevcut görüntüleri değiştirmez.

## Bu sürümde ne değişti?

- V2 PNG üretimine başlangıç ve her 100 kaynakta disk alanı kontrolü eklendi. Kalan PNG'ler için ihtiyatlı tahmin ve 2 GiB boş alan payı kullanılır. Bu, başka uygulamaların diski doldurmasına karşı mutlak garanti değildir.
- V2.1 mevcut V2 PNG'lerini yeniden üretmeden kullanır. Kaynak piksel SHA-256 ve dHash değerleri yeniden doğrulanır; manifestler, bölünmeler, orijinal/tekilleştirilmiş test listeleri karşılaştırılır. PNG yollarının varlığı kontrol edilir. V2.1 PNG piksellerini yeniden okuyup doğruladığını iddia etmez; önceki V2 geri-okuma kanıtı ayrı kalır.
- dHash eşiği gerçekten uygulanır. Varsayılan 5; kaynak V1 kapsamını aşan değer açık hatayla reddedilir. Adaylar doğrulanan görüntülerden yeniden hesaplanır. V1.1 kodu değiştirilmez; düzeltme bu bağımsız sürümdedir.
- dHash/pHash kısa listesindeki tüm tam-kopya olmayan çiftlere SSIM/NCC uygulanır; önceki 400 çift sınırı kaldırıldı. SSIM/NCC için açıkça bilinear 224x224 ölçekleme kullanılır. Önceki V1.1 varsayılan bicubic skorlarıyla birebir aynı sayılar beklenmemeli.
- Sıfır varyansta NCC tanımsız olarak işaretlenir. Benzerlik sinyalleri otomatik silme/dışlama kararı değildir. Dönüşüm ve yanıltıcı dHash eşitliği için sentetik kontroller vardır.
- Eski V1.1 test CSV'lerinde sayı olarak dışa aktarılıp hassasiyeti kaybolan dHash alanı kullanılmaz. Kimlik eşleştirmesi SHA-256 ile yapılır; V1/V2 ana manifestlerinde dHash katı biçimde doğrulanır. V2.1 kendi test listelerini doğru metin dHash alanıyla yeniden yazar; eski dosyalar korunur.
- Görsel HTML raporu, CSV inceleme listesi ve MATLAB/lisans/eklentiler/RAM/GPU envanteri oluşturulur. Kurulum, indirme, ücretli abonelik veya eğitim yapılmaz.

## Klasörlerin görevi

| Konum | İçerik |
|---|---|
| `V2_1_GUNCEL` | Bu kod ve açıklamalar |
| `C:/Users/ASUS/Desktop/archive/chest_xray` | Mevcut ham veri; yeniden kopyalama |
| `.../PneumoAI_Ciktilar/v1_kendim` | Sabit V1 manifesti |
| `.../PneumoAI_Ciktilar/v1_1_kendim` | V1.1 kalite ve test listeleri |
| `.../PneumoAI_Ciktilar/v2_kendim_20261205_153639_v2` | Mevcut 16.131 işlenmiş PNG |
| Yeni `.../PneumoAI_Ciktilar/v2_1_kendim_<zaman>` | Küçük V2.1 denetim çıktısı; PNG veri setinin kopyası yok |

Paket içindeki `dataset` yalnız boş yer tutucudur. Mevcut bilgisayarda veriyi oraya taşıman gerekmiyor. Başka bilgisayarda `dataset/chest_xray/train`, `val`, `test` yerleşimini kullanıp aşağıdaki yolları değiştir. V1/V1.1/V2 çıktıları da gereklidir; bu paket onları yeniden üretmez.

## Kendim nasıl çalıştırırım?

1. ZIP'i aç. İçindeki `V2_1_GUNCEL` klasörünü `C:/Users/ASUS/Desktop/PneumoAI_TEST` altına koy. Mevcut `V2_GUNCEL` klasörünü değiştirme.
2. PowerShell açıp aşağıdaki kodu tek seferde yapıştır. Test başarısızsa gerçek denetim başlamaz. MATLAB masaüstü açılmaz.

```powershell
Set-Location 'C:\Users\ASUS\Desktop\PneumoAI_TEST\V2_1_GUNCEL'
$zaman = Get-Date -Format 'yyyyMMdd_HHmmss'
$test = "C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v2_1_test_$zaman"
$cikti = "C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v2_1_kendim_$zaman"
matlab -batch "run_v21_tests('$test')" -logfile "v21_test_$zaman.log"
if ($LASTEXITCODE -eq 0) {
    matlab -batch "run_v21('C:/Users/ASUS/Desktop/archive/chest_xray','C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v1_kendim','C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v1_1_kendim','C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v2_kendim_20261205_153639_v2','$cikti')" -logfile "v21_gercek_$zaman.log"
    if ($LASTEXITCODE -eq 0) {
        Write-Host "TAMAMLANDI: $cikti/V21_GORSEL_RAPOR.html"
    } else {
        Write-Host 'Gercek denetim hata verdi; logu incele. Basarisiz ciktiyi silmeden yeni adla tekrar calistir.'
    }
} else {
    Write-Host 'Test basarisiz. Gercek denetim baslatilmadi; test logunu incele.'
}
```

3. Yazdırılan çıktı klasöründeki `V21_GORSEL_RAPOR.html` dosyasına çift tıkla. `STATUS.txt` COMPLETED ile başlamalı. `summary.json` otomatik kontrol sonuçlarını, `detailed_pair_review.csv` bütün kısa listeyi, `preview_index.csv` görsellerin kaynaklarını gösterir.
4. Test çıktısındaki `transformation_controls.csv` yapay regresyon örnekleridir. Gerçek çalışma `run_v21` ile Kaggle görüntülerini kullanır. Bu test tablosu tanı başarısı değildir.

Yeni klasör adı kullanmak zorunludur. V2.1 yarım bir denetimi sürdürmez; hata olursa neden giderildikten sonra yeni çıktı adıyla çalıştır. Ham veri, eski çıktılar veya başarısız çalışma otomatik silinmez.

## Beklenen gerçek veri sayıları

Mevcut doğrulanmış girdiler için 5.856 manifest satırı, 5.377 kabul edilen kaynak, 16.131 mevcut PNG yolu, 624 orijinal test ve 618 ek tekilleştirilmiş test beklenir. Varsayılan eşiklerde 3.754 tam-kopya olmayan pHash çifti ayrıntılı skorlanmalıdır. `GeneratedPNGs=0`, `ModelTrained=false`, `AutomaticExclusions=0` normaldir. `ReviewRequired=true` başarısızlık değildir; insan incelemesi ve veri sınırlılıkları sürer.

## Disk korumalı PNG üretimi gerekirse

Mevcut V2 tamamlandığı için tekrar üretmek gerekli değildir. V2.1 paketinin `run_v2` fonksiyonu aynı imzayı korur; ayrı yeni çıktı klasörüyle çalıştırılır. Koruma yalnız bu paketteki `run_v2` için geçerlidir; eski `V2_GUNCEL` kopyası değiştirilmedi.

## Gerekenler ve sınırlar

MATLAB ve Image Processing Toolbox gerekir. Ortam envanteri, lisans/kurulu dosya varlığını bildirir; önceden eğitilmiş ağı yüklemez veya eğitim lisansının fiilen çalıştığını kanıtlamaz. GPU bulunmaması bu denetimi engellemez.

Dosya grupları doğrulanmış hasta kimliği değildir. Eşikler keşifseldir; düşük skor veya boş inceleme listesi kopya yokluğunun kanıtı değildir. Görüntüler kayıtlanmaz (registration yok); açı, kırpma ve kontrast farklılıkları sonucu etkiler. Kalite bayrakları otomatik dışlama değildir. Test görüntülerindeki denetim skorları gelecekte model/ön işleme seçmek için kullanılmamalıdır.

Kaynak: https://www.kaggle.com/datasets/paultimothymooney/chest-xray-pneumonia
Kaynak çalışma/veri bağlantısı: https://data.mendeley.com/datasets/rscbjbr9sj/2

Bu sürüm dersin yasak veri seti listesini yeniden doğrulamaz. Önceki onay/kısıtlama belgesi nihai proje tesliminde ayrıca referanslanmalıdır.
