# PneumoAI — MATLAB ön işleme sistemi

Epic Chittagong V6 için MATLAB tabanlı, tekrar üretilebilir ön işleme paketi.
Gereksinimler: MATLAB R2021a veya üzeri, Image Processing Toolbox, MATLAB'ın
standart Java çalışma ortamı. Statistics / Deep Learning Toolbox gerekli değildir.
Paket gerçek veri içermez. `dataset/` bilinçli olarak boştur.

## 1. Veri setini yerleştir

V6: https://data.mendeley.com/datasets/wndbd5r26y/6
DOI: 10.17632/wndbd5r26y.6. Veri lisansı CC BY 4.0; kaynak atfını koruyun.
İndirdiğiniz arşivi **açın**, içeriğini `dataset/` içine koyun. ZIP dosyasını
tek başına koymak yeterli değildir. Örneğin:

```text
PneumoAI_MATLAB/
  run_preprocessing.m
  dataset/
    herhangi_bir_ust_klasor/
      images/
        train/
          Normal/      (*.jpg, *.png ...)
          Pneumonia/
        test/
          Normal/
          Pneumonia/
```

`train`/`training` ve `test`/`testing`, büyük-küçük harften bağımsız tanınır.
Normal/Pneumonia klasörleri zorunludur. Üst klasörler serbesttir; yolun içinde
birden fazla split veya sınıf klasörü olmamalıdır. JPEG, PNG, BMP ve tek kare
TIFF desteklenir. CSV/PDF/TXT/ZIP gibi görüntü dışı dosyalar audit'e yazılıp
atlanır. Yanlış yerdeki görüntüler sessizce atlanmaz; işlem durur.
DICOM bu paketin kapsamında değildir. Saydam/multi-frame görüntüler inceleme ister.

## 2. Çalıştır

MATLAB'da Current Folder'ı bu paketin klasörü yapın:

```matlab
run_preprocessing
```

Veya PowerShell'de paketin klasöründeyken:

```powershell
matlab -batch "run_preprocessing"
```

Varsayılan olarak baseline ve CLAHE üretilir. Üçünü birden üretmek için:

```matlab
cfg = pneumo_config();
cfg.Variants = ["baseline", "clahe", "clahe_gaussian"];
cfg.OutputDir = fullfile(pwd, 'outputs_all');
summary = preprocess_pneumo(cfg);
```

Yalnız Gaussian deneyi:

```matlab
cfg = pneumo_config();
cfg.Variants = "clahe_gaussian";
cfg.OutputDir = fullfile(pwd, 'outputs_gaussian');
preprocess_pneumo(cfg);
```

**Var olan çıktı klasörünün üzerine yazılmaz.** Hata sonrası yeniden çalıştırırken
yeni bir `cfg.OutputDir` seçin. Dataset ve çıktı klasörleri birbirinin içinde
olamaz. Kaynak dosyalar değiştirilmez veya silinmez.

## 3. İşlem sırası ve deneyler

1. Dosyaları sıralayıp kaynak split/sınıf bilgisini klasörden çıkarır.
2. Dosya SHA-256 ve açılmış piksel SHA-256 hesaplar; bozuk görüntü, tam kopya,
   çelişkili etiket ve yanlış klasör yapısını denetler.
3. Denetim geçerse training içinden **her sınıfta %20 validation** ayırır.
   Seed=42, MATLAB Twister; yuvarlama sınıf başına en yakın tam sayıyadır.
   En az bir training ve bir validation örneği korunur; çok küçük sınıflarda
   oran tam %20 olamaz. Her training sınıfında en az 2, testte en az 1 görüntü gerekir.
4. EXIF yönünü uygular; RGB'yi grayscale'e dönüştürür. uint8/uint16 değerlerini
   veri tipinin tam aralığına göre `single [0,1]` yapar. Görüntü bazında min-max
   germe veya tüm veri üzerinden öğrenilen bir normalizasyon uygulanmaz.
5. En-boy oranını koruyarak bicubic resize uygular; 224×224 içine ortalar.
   Tek piksellik yuvarlama farkları olabilir; kırpma/esnetme yoktur.
6. Baseline içerik değişmez; CLAHE için `adapthisteq`, 8×8 tile ve ClipLimit=0.01;
   CLAHE+Gaussian için ardından `imgaussfilt`, sigma=0.5 uygulanır.
   Bu işlemler yeniden boyutlandırılmış içerikte yapılır, **siyah padding sonra
   eklenir**. Böylece padding histogramı etkilemez, kenarlar tam sıfır kalır.
7. Her varyant aynı manifest ve split'i kullanır; `.mat` single [0,1] ve 16-bit
   PNG kaydeder. PNG kuantizasyonu nedeniyle eğitim için MAT tercih edilebilir.

V6 sayfası 1994 training (991 Normal, 1003 Pneumonia), 511 test (256/255)
bildirir. Bu dosyalar eksiksiz ve denetimden geçerse bizim ayrımımız training
793/802, validation 198/201, test 256/255 olur. Kod sayıları zorlamaz;
gerçek dosyalardan hesaplar. V6 içindeki `benchmark_splits.csv` okunmaz:
bu paket kullanıcının istediği yeni MATLAB ayrımını yapar. Aynı seed Python
ve MATLAB'da aynı dosyaların seçileceği anlamına gelmez.

## 4. Kopya ve bozuk dosya politikası

Tam kopyalar farklı dosya adları veya kayıpsız kodlamalarda da açılmış pikseller
üzerinden yakalanır. Kanonik hash, EXIF sonrası normalize RGB single dizisi,
boyut başlığı ve MATLAB sütun sırasından hesaplanır. Bu nedenle yayımlayıcının
hash değeriyle doğrudan karşılaştırılmamalıdır; aynı MATLAB ortamında tekrarlanabilir.
Dosya SHA-256 ayrıca byte düzeyinde kontrol içindir.

**Tam kopya, etiket çelişkisi, bozuk/desteklenmeyen görüntü veya hatalı görüntü
yolu varsa audit/duplicates/summary yazılır ve işlem durur.** Otomatik silme,
etiket değiştirme veya testten training'e taşıma yapılmaz. Raporu inceleyin,
gerekirse veri setinin doğrulanmış kopyasını yeniden açın. Bu sıkı politika,
orijinal test kümesini sessizce küçültmeyi önler.

Benzer görüntü adayları 64-bit **dHash**, Hamming mesafesi ≤4 ile raporlanır;
bu, yayımlayıcının pHash yöntemiyle aynı değildir. Adaylar otomatik elenmez.
İnceleme adaylarıdır; eşitlik veya hasta eşleşmesi kanıtı değildir. Hesap O(N²),
V6 boyutu için uygundur; büyük arşivler için tasarlanmamıştır.

## 5. Çıktılar

| Dosya / klasör | İçerik |
|---|---|
| `audit.csv` | Tüm bulunan dosyalar, kaynak yollar, durum, hash, boyut, hata |
| `duplicates.csv` | Tam kopya/etiket çelişkisi gruplarında ilk üyeye bağlı çiftler |
| `manifest.csv` | Kabul edilen her görüntü için tek satır; kaynak ve final split, etiket |
| `artifacts.csv` | Her görüntü/varyant için MAT/PNG yolu, resize/padding geometrisi |
| `summary.json` | Durum, ayarlar, sürüm, sınıf/split sayıları, aday kopya sayıları |
| `near_duplicate_candidates.csv` | Benzer çiftlerin ID'leri, mesafe, split/etiket farklılığı |
| `baseline/`, `clahe/`, `clahe_gaussian/` | Seçilen varyant / split / sınıf altında MAT ve PNG |
| `examples/*_before.png` | Training'den seçilen örneğin doğal boyutta grayscale hali |
| `examples/*_comparison.png` | Solda geometrisi eşitlenmiş baseline referansı, ardından seçilen varyantlar |

Örnekler sınıf başına ilk 2 training görüntüsüdür; rastgele performans kanıtı
değildir. Panel sırası `summary.example_columns` alanında da kayıtlıdır.
Başarısız çalışmada kısmi çıktılar bulunabilir; sadece `status=complete` olan
çalışmayı kullanın. `audit.csv` denetim sonrası, manifest ayrım sonrası,
artifacts ise tüm çıktı işlemleri bittikten sonra yazılır.

Etiketler: **0 Normal**, **1 Pneumonia**. Bir MAT dosyasını kullanma örneği:

```matlab
A = readtable('outputs/artifacts.csv', 'TextType', 'string');
d = load(fullfile('outputs', A.MatPath(1)));
imshow(d.image);  % single, 224x224, [0,1]
disp(d.label);
disp(d.metadata);
% CNN tek gözlem biçimi: reshape(d.image,224,224,1,1)
```

## 6. Doğrulama

```matlab
results = run_tests();
```

```powershell
matlab -batch "run_tests"
```

Testler geçici klasörde 26 sentetik görüntü oluşturur; üç varyantı, 80/20
ayrımı, testin korunması, deterministik tekrar, padding, normalizasyon,
16-bit okuma, SHA-256 bilinen örneği, kopya/çelişki/bozuk dosya durumlarını,
boş dataset ve üzerine yazma engelini denetler. Gerçek `dataset/` kullanılmaz.
Teslim sırasındaki sonuçlar `VALIDATION_TR.md` dosyasındadır.

## Sınırlar ve kaynaklar

Bu paket model eğitmez; veri artırma uygulamaz. Hasta kimliği bulunmadığından
hasta bazında bağımsızlık doğrulanamaz. V6 sayfası train/test arasında benzer
görüntüler kaldığını belirtir; adayları incelemeden sızıntısızlık iddia etmeyin.
Araştırma/eğitim amaçlıdır, klinik tanı aracı değildir.

- V6 veri ve yöntem açıklaması: https://data.mendeley.com/datasets/wndbd5r26y/6
- MATLAB CLAHE: https://www.mathworks.com/help/images/ref/adapthisteq.html
- MATLAB resize: https://www.mathworks.com/help/matlab/ref/imresize.html
- Gaussian: https://www.mathworks.com/help/images/ref/imgaussfilt.html

Önceki sohbetin gereksinimleri temel alınarak yeniden yazılmıştır. Eski Python
ZIP dosyasının kendisi çalışma alanında mevcut olmadığından birebir kaynak kod
dönüşümü/karşılaştırması yapılmamıştır.
