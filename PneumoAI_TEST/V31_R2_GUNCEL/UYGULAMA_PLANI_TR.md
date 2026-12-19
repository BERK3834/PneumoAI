# PneumoAI V3.1 ve V4 — Uygulama Planı

Tarih: 14 Aralık 2026. Durum: plan; yeni algoritma, maske veya eğitim bu işlemde üretilmedi.

**Goal:** Öğretmenin ön işleme, segmentasyon, özellik çıkarımı ve model karşılaştırması başlıklarını küçük, ölçülebilir deneylerle karşılayan üç sınıflı MATLAB uygulaması.
**Architecture:** Mevcut V3 sonuçları sabit tarihsel referans olarak tutulur. V3.1 yöntem/deney paketini; V4 seçilen yöntemle görüntü yükleme ve açıklama arayüzünü içerir. Ham veri ve sabit bölünme paylaşılır.
**Tech Stack:** MATLAB R2025b; Image Processing ve Deep Learning Toolbox; GPU için Parallel Computing Toolbox. SVM için Statistics and Machine Learning Toolbox kurulum/lisansı önce kontrol edilir, ücretsiz erişim varsayılmaz.
**Spec:** Kullanıcının 14 Aralık geri bildirimi ve PneumoAI_Overleaf_Proposal_Rev3_20261214/main.tex.
Uygulayıcı her görevi test kanıtıyla tamamlar; bu plan kendi başına eğitim başlatma veya başarılı sonuç iddiası değildir.

## 1. Gerçek durum ve geri bildirime kararlar

- Mevcut V3 yalnız ResNet-50 içermiyor: ResNet-18 ve ResNet-50, üç yöntemle toplam altı aday olarak çalıştı. Rapordaki eksik anlatım düzeltilecek. Yeni DenseNet veya küçük CNN eklemek zorunlu değil.
- CNN (Convolutional Neural Network; evrişimli sinir ağı) zaten öğrenilmiş özellik çıkarır. Ek el yapımı özellikler öğretim ve karşılaştırma amacıyla eklenecek.
- Otsu eşikleme akciğeri güvenilir biçimde tanıdığı varsayılan bir yöntem değildir. Akciğer aday maskesi ve kırpma deneyidir; lezyon segmentasyonu değildir.
- Gaussian sigma=0.5 etkisiz diye silinmeyecek. Mevcut sonucu korunacak; yeni median→CLAHE zinciri geliştirme verisiyle sınanacak. Görüntü iyileştirme sıralaması tek başına başarı garantisi vermez.
- Batch 8 mevcut deneyi geçersiz yapmaz. Yeni ortak batch 16, bellek pilotuyla sınanacak; 32 zorunlu değil.
- 16-bit PNG yeni kaynak bilgisi yaratmaz, fakat ara işlem kesirlerini 8-bit kayıttan daha hassas saklar. Eski dosyalar dönüştürülmeyecek. Yeni sürüm öncelikle anlık float işleme kullanır; cache gerekirse ortak 8-bit quantization eğitim/tahminde eşit uygulanır.
- Veri uygunluğu kullanıcı kontrolü olarak kaydedilir. Raporda yasaklı listede olmadığı belirtilirken kaynak belge/sürüm arşivlenir; bu plan bağımsız belge kontrolü yapıldığı iddiası taşımaz.

## 2. Veri ve deney disiplini

Yerel ham sayım 5856: Normal 1583, Bacterial 2780, Viral 1493. Kaynak web sayısı ile yerel okunabilir görüntü sayısı ayrı kavramlardır; 5863 varsayılarak tabloya yazılmayacak.

| Bölüm | Normal | Bacterial | Viral | Toplam |
|---|---:|---:|---:|---:|
| Eğitim | 1081 | 1735 | 989 | 3805 |
| Doğrulama | 267 | 433 | 248 | 948 |
| Orijinal test | 234 | 242 | 148 | 624 |
| Kabul toplamı | 1582 | 2410 | 1385 | 5377 |

479 dışlanan kaydın mevcut audit gerekçeleri korunur. Ek tekilleştirilmiş test 618'dir. Grup adları gerçek hasta kimliği kanıtı değildir.

Test 13 Aralık'ta görüldü. Yeni protokol bu nedenle testten tamamen habersiz tasarlanmış olarak sunulamaz. Yeni seçimler yalnız geliştirme/doğrulama üzerinde yapılır; testteki viral hatalara göre parametre seçilmez. Sabit test, kilitlenen yeni model için bir kere betimsel değerlendirilir; yeni bağımsız dış test yoksa bu sınırlama bir paragrafta belirtilir.

## 3. Beş deney, iki kalan sürüm

GLCM: Gray-Level Co-occurrence Matrix, gri seviye eş oluşum matrisi. SVM: Support Vector Machine, destek vektör makinesi. ROI: Region of Interest, ilgi bölgesi. CLAHE: Contrast-Limited Adaptive Histogram Equalization, kontrastı sınırlı uyarlamalı histogram eşitleme.

| Kod | Model ve girdi | Soru |
|---|---|---|
| A | 28 GLCM/yoğunluk özelliği + SVM; median→CLAHE tam görüntü | Klasik referans nasıl çalışıyor? |
| B | ResNet-18; median→CLAHE tam görüntü | Daha hafif derin ağ yeterli mi? |
| C | ResNet-50; median→CLAHE tam görüntü | Ana derin adayın sonucu ne? |
| D | ResNet-50; yalnız geometrik/yoğunluk standardizasyonu | Ön işleme zincirinin toplam katkısı ne? |
| E | ResNet-50; denetlenmiş ROI, median→CLAHE | Kırpma yararlı mı? Yalnız segmentasyon kapısı geçerse. |

B/C aynı işlem zincirinde mimariyi; C/D bütün filtre zincirini; C/E kırpma politikasını karşılaştırır. C/D tek başına median etkisini izole etmez. Eski V3'le yeni sonuç farkı birden fazla ayar değiştiğinden tek filtreye bağlanmaz. LBP, Gabor ve DenseNet başlangıç kapsamına alınmaz. SVM daha iyi çıkarsa açıkça raporlanır; uygulamanın derin model seçimi B–E arasındadır, tüm modellerin en iyisi olduğu otomatik söylenmez.

## 4. Segmentasyon ve morfoloji — doğrulama önce

40 görüntü yalnız kabul edilmiş eğitim havuzundan, sınıflara yaklaşık eşit ve farklı dosya gruplarından seçilir. 20 yöntem geliştirme, 20 kilitli maske kontrolü; testten görüntü alınmaz. Kolay görüntüler seçilmez. Listeler seed=42 ile dondurulur. Referanslar orijinal görüntü koordinatlarında iki akciğer alanını kapsar. Öğrenci çizimi, uzman klinik maske diye adlandırılmaz; ikinci ekip üyesi kontrol eder, belirsiz sınırlar kaydedilir. Tahmin maskeleri kilitli referansları çizene gösterilmez.

Başlangıç algoritması (parametreler optimum iddiası taşımaz):
1. Gri görüntüyü oran korunarak uzun kenar 512'ye getir; 3×3 median filtre uygula.
2. Merkez arama alanı: genişliğin %10–90, yüksekliğin %5–95'i. Otsu eşiğini bu alanda hesapla; düşük yoğunlukları aday yap.
3. Görüntü dış kenarına bağlı arka planı gider; açıklık (opening) disk yarıçapı 2 px, kapanma (closing) 5 px, kapalı boşluk doldurma; toplam çalışma alanının %0.5'inden küçük bileşenleri çıkar. Piksel birimi 512 çalışma çözünürlüğüdür.
4. Sol/sağ merkezleri makul en fazla iki büyük bileşeni seç. Salt en büyük iki bileşenin akciğer olduğu varsayılmaz. Tek taraf, boş maske, toplam alanın %10–70 dışında olması başlangıç başarısızlık kurallarıdır; yalnız 20 geliştirme örneğinde revize edilip kilitlenir.
5. Maskenin birleşik kutusunu her yönde kutu boyutunun %5'i kadar genişlet ve görüntüye sınırla. Orijinalden kırp; maskeyle iç dokuyu siyaha boyama. Geçersiz maskede tam görüntüye dön ve gerekçeyi kaydet.

Dice=2|M∩G|/(|M|+|G|); IoU (Intersection over Union; kesişim/birleşim)=|M∩G|/|M∪G|. M otomatik, G referans maskedir. Boş tahmin başarısızlık ve Dice=0; boş referans etiketleme hatası olarak düzeltilir.

Önceden belirlenen proje kapısı: kilitli 20 örnekte medyan Dice≥0.80; en az18/20 örnekte kırpma referans akciğer piksellerinin ≥%95'ini tutmalı. Her sınıfta fallback en fazla1 örnek; başarısızlıklar ayrıca gösterilir. Bunlar klinik standart değildir. Kilitli örnek sonucu görüldükten sonra eşik ayarlanmaz. Başarısızsa segmentasyon ölçümleri ve başarısız örnekleri teslim edilir; E ve uygulama kırpması kapatılır. Öğretmenin zorunlu entegrasyon beklentisi varsa bu sonuçla yeniden kapsam konuşulur; başarı uydurulmaz.

## 5. Özellik çıkarımı ve SVM

224'e oranlı küçültülmüş ama henüz kare padding eklenmemiş tek kanal görüntü kullanılır. GLCM için [0,1] sabit aralık, 16 seviye, Symmetric=true; mesafeler1/2, yönler0/45/90/135 derece. Kontrast, homojenlik, enerji, korelasyon her mesafede yönler üzerinde ortalanır. Tam görüntü, sol yarı, sağ yarıda 4×2×3=24 değer; genel ortalama, standart sapma, %10 ve %90 yüzdelikleriyle 28 özellik. Yarılar anatomik akciğer maskesi değildir. Sabit bölgede tanımsız korelasyon=0 ve kalite bayrağı.

Standardizasyon ortalama/standart sapması ve sabit sütun çıkarımı yalnız eğitimden öğrenilir. SVM Gaussian RBF (Radial Basis Function; radyal taban fonksiyonu), fitcecoc ile bire karşı bir sınıflandırma. C={0.1,1,10}; kernel scale={1,sqrt(d),2sqrt(d)}; d kalan özellik sayısı. Dokuz seçenek doğrulama makro F1 ile seçilir; eşitlikte küçük C, sonra küçük scale. Eğitim sınıf ağırlıkları kullanılır. SVM skorları olasılık olarak sunulmaz; ROC için büyük skorun ilgili sınıfı desteklediği doğrulanır.

## 6. Ön işleme ve eğitim kararları

Yeni ortak işlem: grayscale→[0,1]→isteğe bağlı ROI→oran koruyan resize→3×3 median (symmetric sınır)→CLAHE (8×8 tile, 256 bin, ClipLimit=.01, uniform)→merkezî sıfır padding224→üç kanal. D'de median/CLAHE yoktur. Yeni zincire Gaussian eklenmez. Eski model kendi eski zinciriyle çalışmaya devam eder.

Adam öğrenme oranı1e-4, seed42, başlangıç10 epoch, sınıf ağırlıklı çapraz entropi. Tüm derin adaylar aynı başlangıç bütçesini kullanır. Rev3'teki en çok20 epoch seçeneği ancak test açılmadan ortak bir protokol değişikliği olarak kaydedilir; bir adaya özel test sonucuyla uzatma yok. En iyi doğrulama makro F1 ağırlıkları kaydedilir.

BN (Batch Normalization; mini grup normalizasyonu) için batch16 GPU (Graphics Processing Unit; grafik işlem birimi) pilotu hem ResNet-18 hem50'de yapılır. Belleğe sığmazsa bütün yeni derin adaylar için batch8 + dondurulmuş önceden öğrenilmiş BN istatistikleri seçeneği teknik olarak doğrulanır. Yalnız öğrenme katsayısını sıfırlamak BN ortalama/varyansını dondurmaz; uygulamanın önce/sonra State eşitliği test edilir. Bu alternatifin mevcut trainnet sürümünde uygulanışı başarısızsa deney başlamadan plan güncellenir.

Eğitim artırması: ±5 derece dönme, ±10px öteleme, izotropik ölçek0.95–1.05, flip yok. Aynı çekiliş iki eksende kullanılmalı. Önce eğitim örneklerinde aşırı doku kesilmesi denetlenir. Parlaklık değişimi ilk deney matrisine alınmaz; ayrıca sınanmadan yoğunluk ilişkileri bozulmaz. Validation/test/tahminde artırma yok.

## 7. Metrikler ve rapor

Birincil seçim makro F1; eşitlikte dengeli doğruluk, sonra önceden sabit aday sırası. ROC (Receiver Operating Characteristic; alıcı işletim karakteristiği) ve AUC (Area Under the Curve; eğri altındaki alan): her sınıf için bire karşı diğerleri ve üç alanın aritmetik ortalaması. Kayıtlı V3 skorlarından yeniden eğitim olmadan hesaplanabilir; bu ek analiz seçim ölçütünü geriye dönük değiştirmez. Sınıf sırası, eşit skorlar ve pozitif/negatif yokluğu test edilir; eksik sınıfta AUC tanımsız raporlanır.

Ek çıktılar: doğruluk, sınıf precision/recall/F1, karışıklık matrisi, eğitim/tahmin süresi, ROI fallback, maskenin Dice/IoU dağılımı. Yeni bağımsız test olmadığı açık tek paragraf yeterlidir. Sonuçlar beklenen değer diye uydurulmaz.

Proposal: veri tablosu ve üç gerçek eğitim örneği korunur; ana alan yöntem, akış ve deney matrisi olur. SHA-256 bir cümle; kopya benzerlik formülleri ve PNG hata hesabı teknik eke taşınır. Kaynak sayısı/yerel sayım ayrılır. Yasaklı liste uygunluğu dayanağı belirtilir. Rev3 ZIP korunur; uygulamayla uyuşan sonraki belge ayrı revizyondur.

## 8. Dosyalar, görevler ve kabul testleri

Yeni kök: PneumoAI_Surumler/v04_derin_ogrenme/Kaggle_UcSinif/v3_1_yontemler. Eski v3_egitim ve Desktop/V3_GUNCEL üzerine yazılmaz. Önerilen paket +p31; model sözleşmesi classes, preprocessing config/hash, ROI policy, feature scaler, architecture içerir.

- [ ] T1 — run_v31_preflight.m: sabit veri listesi, araç kutusu/lisans, disk ve iki ağ için bellek pilotu. Test: eksik araç kutusunda açık hata; test piksellerine erişim yok. Gerçek 10 epoch başlamaz.
- [ ] T2 — prepare_masks.m ve +p31/segment_lungs.m: [mask,cropBox,status]=segment_lungs(gray,cfg). mask_manifest.csv; manuel çizim ve evaluate_masks.m. Test: boş/tek taraflı/kenar arka plan, orijinal koordinata dönüş, fallback ve 40 referansla kapı. Maskeleri insan çizer.
- [ ] T3 — +p31/preprocess.m ve features.m: [image,meta]=preprocess(raw,cfg), vector=features(nonpadded,cfg). Test: portre/yatay/çok küçük görüntü, 28 sonlu değer, padding etkisizliği, deterministik tekrar, eğitim/tahmin eşitliği, bozuk dosyada açıklayıcı hata.
- [ ] T4 — train_svm.m: eğitimden ölçekleyici/sabit sütun seçimi; dokuz seçenek ve kayıt/yükleme. Test: validation değerini değiştirince scaler değişmez; sınıf skor sırası ve yeniden yüklenen tahmin aynı.
- [ ] T5 — run_v31.m ve train_deep.m: A–E matrisi, iki mimari kısa pilot, ortak protokol kilidi ve sonra tam eğitim. Test: aday seçimi test okumadan kaydedilir; eski manifest üyeliği aynı; varsa BN State sabitliği kanıtı.
- [ ] T6 — +p31/roc_report.m ve run_v31_tests.m: [curves,auc]=roc_report(labels,scores,classes). Test: kusursuz skor AUC1, eşit skor .5, eksik sınıf tanımsız; MATLAB referans fonksiyonuyla karşılaştırma. Gerçek raporda sayılar yalnız kayıtlı skorlardan üretilir.
- [ ] T7 — ayrı v4_uygulama/pneumo_app.m: görüntü yükleme, önce/sonra, varsa maske/kırpma ve fallback açıklaması, üç skor, dışa aktarım. Grad-CAM (Gradient-weighted Class Activation Mapping; gradyan ağırlıklı sınıf etkinlik haritası) modelin duyarlı olduğu bölgeleri gösterir; segmentasyon maskesinden ayrı çizilir. Test: kayıt/yükleme ve komut satırı tahmin eşitliği, model/ön işleme uyuşmazlığı, bozuk görüntü; kullanıcı manuel arayüz kontrolü.
- [ ] T8 — Türkçe README, yöntem gerekçeleri, süreç raporu ve ayrı ZIP; veri kopyalanmaz. Model dahilse boyut/hash bildirilir; dahil değilse kesin yol ve kurulum komutu yazılır. Statik MATLAB analizi ve ilgili testler çalıştırılıp gerçek sonuç kaydedilir.

## 9. İş paylaşımı ve takvim

İsim atamaları ekip onayına bağlı öneridir: üye A veri listesi/40 maskenin çizimi; üye B ikinci maske kontrolü/segmentasyon; üye C özellikler/modeller; uygulama ve sunum ortak gözden geçirme. Kesin atama yapılmış gibi rapora yazılmaz.

Bağımlı çalışma oturumları: 1 ortam/protokol ve örnekler; 2–3 referans maskeler ve segmentasyon; 4 özellik/SVM; 5 iki GPU pilotu ve tam deneyler; 6 metrik/rapor; 7–8 arayüz ve kabul. Bunlar süre tahmini, teslim tarihi taahhüdü değildir. Manuel maskeler ana bağımlılıktır; beklerken T3/T4/T6 ilerler. Kullanıcının hâlâ yalnız iki sürümü olur: V3.1 ve V4.

## 10. Kaynaklar ve uygulama kontrolü

- https://www.mathworks.com/help/images/ref/graycomatrix.html — sabit seviye, yön ve simetrik matris seçenekleri.
- https://www.mathworks.com/help/stats/perfcurve.html — sürekli sınıf skorlarından eğri/alan.
- https://www.mathworks.com/help/deeplearning/ug/update-batch-normalization-statistics-using-model-function.html — öğrenilebilir parametre ile istatistik durumunun ayrımı.
- Mevcut Rev3 main.tex ve 13 Aralık V3 sonuçları proje kanıtıdır; bu belge yeni deney sonuçlarını içermez.
