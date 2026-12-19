# PneumoAI V3 — eğitim, değerlendirme ve model paketi

Kalan proje iki aşamada tamamlanacak: **V3 eğitim/değerlendirme/model kaydı**, ardından **V4 MATLAB masaüstü arayüzü/entegrasyon/son test/teslim**. Eski plandaki V5 işleri V4'e birleşti. Bu paket V3'tür; arayüz V4'te hazırlanacak.

## V3 neleri birleştirdi?

Ortam ve veri ön kontrolü; kısa pilot eğitim; iki ResNet (Residual Network; artık bağlantılı sinir ağı) mimarisi × üç ön işleme karşılaştırması; doğrulama verisiyle seçim; seçilen modelin test değerlendirmesi; model/ayar kaydı; tek görüntü tahmin fonksiyonu; Türkçe rapor ve komutlar.

V2.1 verileri yeniden üretilmez/kopyalanmaz. Bu ZIP içinde hazır eğitilmiş pnömoni modeli bulunduğu varsayılmamalı; gerçek gerçekleştirilen kontroller SURUM_RAPORU_TR.md dosyasında belirtilir. Önkoşul eksikse üretim, rastgele ağırlıklı başka bir modele sessizce geçmez.

## Kullanılacak klasörler

- Kod: C:/Users/ASUS/Desktop/PneumoAI_TEST/V3_GUNCEL
- V2 veri: C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v2_kendim_20261205_153639_v2
- V2.1 kontrol: C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v2_1_kendim_20261211_185930
- Yeni sonuçlar: C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v3_..._<zaman>

dataset klasörü yer tutucudur. Ham veriyi veya 16131 PNG (Portable Network Graphics; kayıpsız görüntü biçimi) dosyasını buraya yeniden kopyalama. Kaynaklar taşınırsa fonksiyon/komut parametrelerini güncelle.

## 1. Önce kod ve ortam kontrolü

PowerShell'de:

```powershell
Set-Location 'C:\Users\ASUS\Desktop\PneumoAI_TEST\V3_GUNCEL'
.\Calistir_V3.ps1 -Mode check
```

Bu komut küçük yapay görüntüler üzerinde gerçek bir CPU (Central Processing Unit; merkezi işlem birimi) eğitim testi yapar; ardından kendi V2/V2.1 girdilerini ve yerel hazır ağırlıkları kontrol eder. Sentetik sonuçlar zatürre başarısı değildir. Model türü bu testte açıkça synthetic_tiny olarak görünür.

Beklenen test sonu: `PASS V3: ...`. Ön kontrol `READY_GPU`, `READY_CPU_ONLY` veya `SETUP_REQUIRED` bildirir. `SETUP_REQUIRED` yazılım testinin başarısızlığı değildir; eksik kurulumlar tamamlanmalıdır. `.ps1` çalıştırma politikası engelliyorsa güvenlik ayarını değiştirmek yerine aşağıdaki doğrudan MATLAB komutlarını kullan.

```powershell
Set-Location 'C:\Users\ASUS\Desktop\PneumoAI_TEST\V3_GUNCEL'
$zaman = Get-Date -Format 'yyyyMMdd_HHmmss'
matlab -batch "run_v3_tests('C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v3_test_$zaman')" -logfile "v3_test_$zaman.log"
if ($LASTEXITCODE -eq 0) {
    matlab -batch "run_v3_preflight('C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v2_kendim_20261205_153639_v2','C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v2_1_kendim_20261211_185930','C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v3_onkontrol_$zaman')" -logfile "v3_onkontrol_$zaman.log"
}
```

## 2. Kurulum tamamlanınca kısa pilot

```powershell
.\Calistir_V3.ps1 -Mode pilot -Device gpu
```

GPU (Graphics Processing Unit; grafik işlem birimi) kullanımı hazır değilse sistem saatlerce sürebilecek işlemci eğitimine kendiliğinden geçmez. Bilinçli CPU denemesi istenirse `-Device cpu` kullanılabilir; büyük eğitim yavaş olabilir.

Pilot: ResNet-50, baseline, her sınıftan en fazla 12 eğitim/6 doğrulama görüntüsü, 2 epoch (eğitim verisi üzerinden geçiş). Test pikselleri okunmaz; sonuçta `TestImagesEvaluated=0`, `ReleaseEligible=false` beklenir. Pilot model son uygulama için yeterli sayılmaz. Görüntü seçimi seed=42 ile tekrarlanabilir; bunlar gerçek görüntülerin küçük alt kümeleridir.

Doğrudan alternatif (aynı pencerede veya yeni zaman değişkeniyle):

```powershell
$zaman = Get-Date -Format 'yyyyMMdd_HHmmss'
matlab -batch "run_v3('C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v2_kendim_20261205_153639_v2','C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v2_1_kendim_20261211_185930','C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v3_pilot_$zaman','pilot','gpu')" -logfile "v3_pilot_$zaman.log"
```

## 3. Pilot tamamlanınca tam eğitim

```powershell
.\Calistir_V3.ps1 -Mode full -Device gpu
```

Tam mod: 3805 eğitim ve 948 doğrulama görüntüsü; ResNet-18/50 × baseline/yerel kontrast/yerel kontrast+Gaussian = altı aday; aday başına 10 epoch. Bu sabit başlangıç bütçesidir, optimum süre veya yüksek başarı garantisi değildir. Her adayın doğrulama makro F1 değeriyle en iyi kontrol noktası alınır. Adaylar makro F1, ardından dengeli doğruluk, eşitlikte önceden tanımlı sıra ile seçilir (hafif model ve baseline önce). Süreler raporlanır; bu sürümde otomatik seçimde süre eşiği yoktur.

Seçim kaydedildikten sonra yalnız kazanan model orijinal 624 testte çalışır; ek 618 test alt kümesinin sonuçları aynı tahminlerden çıkarılır. Test değerleriyle aday seçilmez. Test skorlarına bakarak yeniden ayar yapıp aynı testi yeni bağımsız başarı gibi raporlama.

Üç aşamalı komut kullanımı, üç yeni proje sürümü anlamına gelmez: kontrol/pilot/tam eğitim aynı V3 paketinin modlarıdır.

## Çıktıda ne olacak?

- STATUS.txt: tamamlandı/başarısız durumu.
- configuration.json: bütün eğitim ve ön işleme seçimleri.
- training_rows.csv, validation_rows.csv: gerçekten kullanılan görüntü listeleri.
- candidate_results.csv: adayların doğrulama sonuçları ve eğitim süreleri.
- Her aday klasöründe model.mat, validation_metrics.json, validation_predictions.csv.
- selected_model.mat: seçilen model, sınıf sırası, ön işleme ve veri kökeni.
- selection_locked.json: testten önce yapılan seçimin kaydı ve model SHA-256 (Secure Hash Algorithm 256 bit; dosya özeti).
- Tam modda test_metrics.json, test_predictions.csv, deduplicated_test_metrics.json.
- V3_GORSEL_RAPOR.html: çift tıklayarak okunabilir sonuç özeti.

Makro F1, üç sınıfın kesinlik ve duyarlılık birleşik skorunun eşit ağırlıklı ortalamasıdır. Karışıklık matrisi JSON ölçüm dosyasındadır: satır gerçek sınıf, sütun tahmin; sıra Normal/Bacterial/Viral. Hiçbir çıktı için şimdiden başarı yüzdesi vaat edilmiyor.

## Tek görüntüyle tahmin (V4 arayüzünün temel fonksiyonu)

```matlab
predict_v3('C:/.../v3_full_.../selected_model.mat','C:/.../goruntu.jpeg')
```

Çıktı sınıf ve üç skoru içerir. Eğitimdeki ön işleme kodunun SHA-256 özeti doğrulanır; aynı 16 bit nicemleme de uygulanır. Pilot/test modeli kullanılırsa açık uyarı verilir. İndirilen tanımadığın model dosyalarını yükleme; burada kendi oluşturduğun model dosyası kullanılmalıdır. Skorlar kalibre klinik tanı yüzdesi değildir. Akciğer dışı görüntüleri otomatik güvenilir ayırma iddiası yoktur.

## Hata ve tekrar çalışma

Her komut yeni zaman damgalı klasör kullanır. Mevcut çıktının üzerine yazılmaz. İşlem yarıda kalırsa tamamlanmış aday dosyaları korunur; bu sürüm otomatik checkpoint resume (kaldığı iterasyondan sürdürme) sağlamaz. Yeni çıktı adıyla tekrar başlatmak gerekir. En az 3 GiB (gibibyte; 2^30 bayt) boş alan kontrol edilir; başka süreçlerin disk tüketimine karşı garanti değildir.

V4: Seçilen tam modelin masaüstü arayüzüne bağlanması, açıklama görselleri ve kullanıcı testleri, son ZIP (sıkıştırılmış arşiv) paketi. V4 içinde eski V5 teslim işleri de tamamlanacak.
