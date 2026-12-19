# V2.1 teknik raporu — 11 Aralık 2026

## Sürümlerin görevi

| Sürüm | Yaptığımız iş | Sonuç |
|---|---|---|
| V1 | Veri okunabilirliği, dosya adından üç etiket, exact-pixel SHA-256, sabit grup kısıtlı bölünme | 5.856 ham, 5.377 kabul, 479 dışlama; 3.805 train / 948 validation / 624 test |
| V1.1 | Kalite ölçümleri, pHash adayları, sınırlı SSIM/NCC, ek test listesi | 2.802 kalite bayrağı; 3.754 kısa liste çiftinin ilk 400'ü skorlandı; 618 tekilleştirilmiş test |
| V2 | Gri ton, oran korunarak resize/pad, baseline/CLAHE/CLAHE+Gaussian, normalizasyon, geri okuma | 224x224 uint16 biçiminde 16.131 PNG; 5.377 kaynak ve aynı bölünme |
| V2.1 | Disk koruması, sabit girdilerin yeniden denetimi, tüm kısa listenin skorlanması, ortam kontrolü | Bu raporun gerçek çalışma sonuçları bölümünde belirtilir |
| V3–V5 | Model eğitimi, karşılaştırma, son kullanıcı masaüstü uygulaması | Henüz uygulanmadı; V3 planı ayrı dosyada |

V2.1, V1 ve V1.1 çıktılarının üzerine kurulmuş mevcut V2'yi kullanır. Sürümler birbirini tamamlar. Üç ön işleme yolu üç sınıf anlamına gelmez: sınıflar Normal, Bacterial, Viral'dir. Bu Kaggle serisinde eğitilmiş model yoktur.

## Teknik değişiklikler

1. `run_v2.m`: başlangıçta ve her 100 kaynakta kalan çıktı için disk tahmini. Ham piksel boyutu üzerine PNG başına ek pay, 64 MiB kayıt payı ve 2 GiB rezerv. `cxr:LowDisk` açıklayıcı hatası. Başlangıç kontrolü çıktı klasörü oluşturmadan yapılır; ara kontrolde oluşmuş kısmi çıktı korunur. Eski V2 kod kopyasına yama yapılmadı.
2. `run_v21.m`: V1/V1.1/V2 tamamlanma durumu, manifest kimliği, test listeleri, kabul edilen grupların/hashlerin split örtüşmesi ve mevcut PNG yolları kontrol edilir. 5.377 kabul edilen kaynak piksel SHA-256 ve dHash yeniden hesaplanır. Hariç tutulmuş/bozuk 479 satırın yeniden kabulüne karar verilmez.
3. `+cxr/review_config.m`, `+cxr/image_hashes.m`: dHash eşiği hesaplamada gerçekten kullanılır. Varsayılan 5, pHash 8. Kaynak aday kapsamının üzerindeki dHash değeri sessiz eksik tarama yerine reddedilir. V1 dHash ve V1.1 pHash tanımları/interpolasyonları korunur.
4. `+cxr/similarity.m`: her tam-kopya olmayan kısa liste çiftinde SSIM ve NCC. 224x224 bilinear/antialias karşılaştırma görüntüsü, kayıtlanma yok. NCC sıfır varyansta NaN ve açık bayrak. Bu skor görüntüsü, oran koruyan V2 model girdisi yerine geçirilmez. Eski V1.1 bicubic skorlarıyla tam sayısal eşitlik beklenmez.
5. Eski V1.1 test CSV'lerindeki dHash bilimsel gösterim hassasiyet kaybı testte ortaya çıktı. V1.1'in hasarlı yardımcı alanı eşleştirmede kullanılmadı; Path/Class/Group/PixelHash/Status/Split/OriginalSplit ile kimlik korundu. V1/V2 ana manifest dHash denetimi kaldırılmadı. Yeni V2.1 test CSV'leri doğru 64 bit metni taşır.
6. `+cxr/environment_info.m`: kurulu MATLAB/toolbox/eklenti, lisans durumu ve erişilebildiğinde RAM/GPU envanteri. Ağırlık indirme/yükleme ve eğitim yapılmaz. Lisans testinin olumlu olması gerçek eğitim çalıştırılmış olduğu anlamına gelmez.
7. HTML raporu, ayrıntılı çift CSV'si, en yüksek SSIM'li 10 örnek çift ve insan inceleme listesi. Skor, insan kararı ve otomatik dışlama ayrı tutulur. `HumanReviewed=false` ve `AutomaticExclusions=0`.

## MATLAB testleri ve statik kontrol

MATLAB R2025b `run_v21_tests` ikinci çalıştırmada exit 0 ile geçti. İlk hata ve günlük korundu; sebep yukarıdaki eski CSV dHash kaybıdır. Son kontrol 14 MATLAB dosyasında mlint exit 0, uyarı yok.

Sentetik entegrasyon 50 kabul edilen kaynak / 150 V2 PNG ile V1/V2/V2.1 çalışmasını, bozuk/çelişkili/tam-kopya dosya kurallarını, sabit test üyeliğini, padding/geri okumayı, değiştirilmiş kaynağın reddini ve güvenli yeni çıktı zorunluluğunu kontrol etti. Ayrı V2.1 testleri düşük disk, eşik kapsamı ve 8 dönüşüm/negatif kontrolü kapsadı. Sentetik entegrasyonun kısa listesi boştu; dolu kısa liste ve örnek üretimi gerçek veri çalışmasında ayrıca doğrulanır.

| Sentetik kontrol | dHash / pHash uzaklığı | SSIM | NCC | Birleşik keşif kuralı |
|---|---:|---:|---:|---|
| Aynı görüntü | 0 / 0 | 1 | 1 | Geçti |
| JPEG kalite 55 | 0 / 0 | 0,9895 | 0,9977 | Geçti |
| Boyut %70 | 0 / 0 | 0,9985 | 0,9997 | Geçti |
| 3° rotasyon | 7 / 14 | 0,4940 | 0,4427 | Kaçırıldı |
| Kontrast | 0 / 0 | 0,9832 | 1,0000 | Geçti |
| Bağımsız rastgele görüntü | 30 / 32 | 0,0281 | -0,0035 | Geçmedi |
| Sabit yoğunluk kontrolü | 0 / 0 | 1 | Tanımsız | İnceleme gerekir |
| Farklı iki gradyanda dHash çakışması | 0 / 0 | 0,4854 | 0,9161 | Geçmedi |

Bu tablo fonksiyonel regresyon kanıtıdır; klinik başarı, veri seti üzerindeki duyarlılık veya yanlış pozitif oranı değildir. Özellikle rotasyon örneği eksik yakalama riskini gösterir. Aynı dHash tek başına kopya kanıtı değildir.

## Gerçek çalışma sonuçları

MATLAB R2025b gerçek `run_v21` çalışması exit 0 ile tamamlandı. Ardından ayrı Python CSV/manifest denetimi geçti. Gerçek çıktı: `C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v2_1_20261211`.

| Kontrol | Gerçek sonuç |
|---|---:|
| Manifest satırı / kabul edilen kaynak | 5.856 / 5.377 |
| Yeniden piksel SHA-256 ve dHash doğrulanan kabul edilen kaynak | 5.377 |
| Var olduğu kontrol edilen V2 PNG yolu | 16.131 |
| Yeni üretilen veri PNG'si / otomatik dışlama | 0 / 0 |
| Korunan orijinal test / ek tekilleştirilmiş test | 624 / 618 |
| dHash aday çifti / ayrıntılı yakınlık skorundan ayrılan exact çift | 653.522 / 6 |
| pHash kısa liste / ayrıntılı skorlanan çift | 3.754 / 3.754 |
| SSIM >= 0,90 ve NCC >= 0,90 olan çift | 0 |
| Tanımsız NCC çifti | 0 |
| İnsan tarafından incelendi olarak kaydedilen çift | 0 |
| Önceki kalite inceleme bayrakları | 2.802 |
| Görsel örnek çift | 10 |

Bağımsız kontrol, eski V1.1 kısa listesiyle aynı 3.754 çiftin aynı dHash/pHash uzaklıklarına sahip olduğunu, tüm çiftlerin skorlandığını, CSV eşik bayraklarını, kaynak/test kimliklerini, 624 düzeltilmiş test dHash alanını ve HTML içindeki 10 görüntü bağlantısını doğruladı. Bölünme değiştirilmedi. Kısa liste dışındaki çiftler için SSIM/NCC hesaplandığı veya kopya bulunmadığı iddia edilmiyor.

`summary.json`, `detailed_pair_review.csv`, `manual_review_candidates.csv`, `preview_index.csv`, `V21_GORSEL_RAPOR.html` ve ortam dosyaları paket içindeki `GERCEK_V21_SONUCLARI` klasöründe de bulunur. `manual_review_candidates.csv` bu eşiklerde yalnız başlıktan oluşur; bu hata değildir. En yüksek SSIM'li 10 örnek yine raporda gösterilir. Görsel HTML bağlantıları statik olarak kontrol edildi; masaüstü/tarayıcı kontrolü kullanılmadı.

### Gerçek ortam envanteri

- MATLAB R2025b Update 4; Deep Learning Toolbox ve Image Processing Toolbox kurulu, lisans testleri olumlu.
- Parallel Computing Toolbox lisans testi olumlu, fakat kurulu ürün listesinde yok. MATLAB GPU sayısı bu nedenle ölçülmedi (`null`, `unavailable_parallel_toolbox`); bu değer sıfır GPU demek değildir.
- Windows donanım sorgusu: NVIDIA GeForce RTX 4060 Laptop GPU ve Intel UHD Graphics. Bu sorgu MATLAB GPU uyumluluğu veya GPU üzerinde eğitim testi değildir. WMI AdapterRAM alanı gerçek kullanılabilir VRAM ölçümü olarak yorumlanmamalı.
- Fiziksel RAM yaklaşık 15,6 GiB. Kullanılabilir RAM anlık değerdir; eğitim kapasitesi ölçülmedi.
- `resnet18` ve `imagePretrainedNetwork` fonksiyonları bulundu. Kayıtlı ResNet eklenti listesi boş; hazır ağırlıklar yüklenmedi/indirilmedi. Fonksiyon dosyası tek başına hazır ağırlıkların kurulu olduğunu kanıtlamaz.
- Son ortam envanteri ayrı MATLAB batch kontrolünde exit 0 ile doğrulandı. Herhangi bir kurulum, abonelik veya eğitim yapılmadı.

V3 öncesindeki somut ortam işi: Parallel Computing Toolbox kurulumunu mevcut lisans kapsamında değerlendirmek, ardından ResNet-18 ağırlıklarının yerel yüklenmesini ve küçük train/validation pilotunu kontrol etmek. Bu adımlar V2.1 teslimine eğitim eklemek anlamına gelmez.

### Dosya ve kanıt kapsamı

Yeni kaynak klasörü `Kaggle_UcSinif/v2_1_hazirlik`. Yeni ana dosyalar `run_v21.m`, `run_v21_tests.m`; yeni yardımcılar `+cxr/check_disk.m`, `environment_info.m`, `image_hashes.m`, `review_config.m`, `similarity.m`. Yeni sürümün `run_v2.m` ve `run_tests.m` kopyaları güncellendi. Diğer `+cxr` dosyaları mevcut V2 test/ön işleme bağımlılıklarıdır. Eski V1, V1.1 ve V2 kod/veri klasörleri değiştirilmedi.

Kalıcı kanıtlar `DOGRULAMA_KANITLARI` altında; paket bütünlük listesi `SHA256SUMS.json` içindedir. Proje genelinde `AGENTS.md`, `DEVAM_NOKTASI_TR.md`, temel/süreç/son işlem raporları ve tarihli işlem geçmişi güncellenir. Kullanıcının gelecekte elle yaptığı MATLAB çalışmaları otomatik merkezi geçmiş kaydı oluşturmaz; kendi çıktı raporlarını üretir.

## Devam eden sınırlar

- Dosya grupları doğrulanmış hasta kimliği değildir. Kaynak etiketlerin klinik doğruluğu bu çalışmada bağımsız doğrulanmadı.
- 2.802 kalite bayrağı ve sınıfa göre farklı dışlama oranları insan değerlendirmesi gerektirir; otomatik silme yapılmadı.
- Kısa liste dışı çiftler ayrıntılı SSIM/NCC almaz. Dönüşüm ve açı farkları kopyaların kaçmasına yol açabilir. Eşikler keşif amaçlıdır.
- V2.1 mevcut PNG yollarını doğrular; bütün PNG piksel geri okumasını tekrar etmez. Önceki V2 ve 5 Aralık bağımsız piksel karşılaştırması ayrı kanıttır.
- Hiçbir sınıflandırma doğruluğu, confusion matrix veya klinik karar üretilmedi. Bunlar V3 ve sonrasının işidir. Dersin veri seti kısıtlama belgesi bu sürümde tekrar incelenmedi.

## Bir sonraki adım

Kullanıcı HTML raporu ve `manual_review_candidates.csv` dosyasını inceler; gerekirse kararlar ayrı kayıtla belgelenir. Sonra ortam envanterine göre V3 pilotu başlatılması kararlaştırılır. Aynı bölünmede aynı CNN ile üç ön işleme kolu validation üzerinden seçilir; test ayar seçmek için kullanılmaz. Ayrıntılar: `V3_DENEY_PLANI_TR.md`.
