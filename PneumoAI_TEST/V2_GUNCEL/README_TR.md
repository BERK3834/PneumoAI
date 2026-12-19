# V1 + V1.1 → V2 geçişi

V1 bölünmeyi, V1.1 denetim bilgisini sağlar. V2 ikisini birlikte kullanır. `run_v2` bu iki çıktıdaki görüntü/sınıf/split/durum satırlarının ve orijinal test listesinin eşleşmesini kontrol eder. Kaynak pikselleri V1 hashleriyle yeniden doğrular. Etiket veya bölünme yeniden hesaplanmaz.

## Klasörler ne işe yarar?

| Klasör | Görev |
|---|---|
| Desktop/archive/chest_xray | Ham görüntüler |
| Desktop/PneumoAI_TEST | MATLAB kaynak kodları ve teslim ZIP'leri |
| Desktop/PneumoAI_Ciktilar/v1_kendim | Kullanıcının V1 manifesti ve sabit bölünmesi |
| Desktop/PneumoAI_Ciktilar/v1_1_kendim | Aynı manifest için kalite/benzerlik denetimi |
| Desktop/PneumoAI_Ciktilar/v2_20261205 | Yeni gerçek V2 görüntüleri ve doğrulama çıktıları |

Eski ZIP'leri veya sonuçları silmek gerekmiyor. V1 ve V1.1 alternatif veri setleri değildir. `dataset` yer tutucusuna ham veriyi tekrar kopyalamak gerekmiyor.

## Kendi çalıştırman

İçinde `run_v2.m` bulunan V2 kaynak klasöründe PowerShell aç:

```powershell
matlab -batch "run_tests" -logfile "v2_test_kendim.log"
matlab -batch "run_v2('C:/Users/ASUS/Desktop/archive/chest_xray','C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v1_kendim','C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v1_1_kendim','C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v2_kendim',224)" -logfile "v2_kendim.log"
```

İlk komut sentetik veriyi sınar. İkinci komut gerçek veri üretir; mevcut bir çıktı klasörünün üzerine yazmaz. `v2_kendim` varsa yeni bir ad seç. Son `224` hedef kare boyutudur; değiştirilirse yeni çıktı klasörü kullanılmalı. Üretimde başarısızlık olursa `STATUS.txt` FAILED olur; o klasör eğitim girdisi yapılmamalıdır. Gerekli araçlar MATLAB, Image Processing Toolbox ve Java; ilk iki sürüm için CNN/GPU/Deep Learning Toolbox gerekmez.

Bu sürümde önerilen giriş `run_v2`'dir. Eski `run_project` girişinin yeniden denetim/bölünme yapan davranışı uyumluluk için duruyor; mevcut kullanıcı çalıştırmasına devam ederken onu kullanma.

## V2 ne üretir?

- `images/baseline`, `images/clahe`, `images/clahe_gaussian`: aynı kabul edilmiş kaynaklar, aynı train/validation/test ve üç sınıf alt klasörleri.
- `manifest_processed.csv`: her kaynak ve üretilen üç dosyanın adresleri; dışlanan satırlar da kayıt için korunur.
- `resize_padding.csv`: kaynak/resize boyutları, dört kenardaki padding ve padding oranı.
- `padding_by_class.csv`: padding payının sınıf ortalamaları; farklılıkların olası model yanlılığı açısından incelenmesi gerekir.
- `example_Normal.png`, `example_Bacterial.png`, `example_Viral.png`: eğitim grubundan önce/sonra örnekleri.
- İki işlenmiş test manifesti: orijinal test ve ek tam piksel tekilleştirilmiş test.
- `summary.json`, `configuration.json`, `STATUS.txt`: gerçek ayarlar ve doğrulama sonucu.

Grayscale ve im2single normalizasyonu; en boy oranını koruyan bilinear/antialias resize; görüntü üzerinde CLAHE ve Gaussian; ardından merkez sıfır padding uygulanır. Dosyalar uint16 PNG'dir; yüklerken im2single kullanılır. Çok ince görüntüde CLAHE güvenle uygulanamıyorsa açık hata verilir; yöntem sessizce değiştirilmez. Her PNG yeniden okunarak kaydedilen piksellerle birebir eşitliği ve normalizasyon yuvarlama hatası denetlenir.

Önceki kalite/benzerlik uyarıları devam eder; V2 bunları klinik olarak çözmez. Görsel iyileşme model başarısının kanıtı değildir. Bu aşamada model eğitimi yoktur.
