# PneumoAI — V6.1 FINAL proje raporu

## Amaç ve kapsam

PneumoAI, göğüs röntgenini veri setindeki Normal, Bakteriyel ve Viral sınıflarına ayıran MATLAB masaüstü prototipidir. V5'in veri hazırlığı ve tam görüntü karşılaştırmaları, V6'nın öğrenilmiş segmentasyon ve ROI deneyleriyle bu raporda birleştirildi. V6.1 yeni eğitim yapmaz; uygulama modeli test sonrası kararla E olarak değiştirilmiştir. Önceden belirlenmiş doğrulama seçimi D olarak korunur.



## Veri ve etiketler

Kaynak: Paul Mooney, Chest X-Ray Images (Pneumonia), Kaggle [1]; özgün araştırma Kermany ve arkadaşları [2]. Yerel seçilmiş kökte 5216 train +16 val +624 test =5856 görüntü bulunur. İç içe arşiv kopyaları veri sayısına katılmadı. Normal klasörü doğrudan Normal; pneumonia dosya adındaki bacteria/virus alt etiketi belirler.

|Bölme|Normal|Bakteriyel|Viral|Toplam|
|---|---|---|---|---|
|train|1081|1735|989|3805|
|validation|267|433|248|948|
|test|234|242|148|624|


|Ham bölme|Normal|Bakteriyel|Viral|Toplam|
|---|---|---|---|---|
|train|1341|2530|1345|5216|
|val|8|8|0|16|
|test|234|242|148|624|



## Denetim ve bölme

5856 manifest satırından 5377 kabul edildi. 26 geliştirme görüntüsü tekrar,453 görüntü testle konservatif dosya adı grubu çakışması nedeniyle çıkarıldı; toplam 479. Aynı piksel özeti, yol, Group veya FilenameGroup için kabul edilen train/validation/test arasında çakışma bulunmadı. Bu ölçüm gerçek hasta kimliğini kanıtlamaz. Seed 42 ile geliştirme havuzundan grupları koruyan validation ayrıldı; sonuç 3805/948/624. Testteki 624 korunur;618 görüntülü ek tekrar azaltılmış alt küme ana testin yerine geçmez.

Piksel SHA-256 (Secure Hash Algorithm, güvenli özet algoritması) dosya uzantısından bağımsız çözümlenmiş piksellerin kimliğini izler. Yakın benzerlik adayları doğrulanmış tekrar sayısı değildir. FINAL hazırlığında tüm 624 test görüntüsünün piksel özetleri yeniden hesaplanıp dondurulmuş manifest ile eşleştirildi; 624/624 eşleşti. Bu işlem model testini tekrar çalıştırmadı.


## Ön işleme ve gerekçe

p31.input: gri görüntü, en uzun kenar 224 olacak şekilde oranı koruyan bilinear yeniden örnekleme (antialiasing açık), merkezde sıfır dolguyla 224×224. Boyutlar round ile yuvarlanır;1000×1500 →149×224, üst/alt 37/38. Baseline ek kontrast filtresi kullanmaz. Enhanced, dolgusuz küçük görüntüye 3×3 median (symmetric sınır) ve CLAHE uygular. CLAHE: Contrast-Limited Adaptive Histogram Equalization; kontrast sınırlı uyarlamalı histogram eşitleme. En çok 8×8 tile,256 bin, clip 0,01, uniform dağılım. Dolgulu gri giriş üç kanala çoğaltılır ve255 ile ölçeklenir. Ağın kendi normalizasyonu ile bu ölçek aynı eğitim sözleşmesidir.

Median yerel uç yoğunlukları bastırır; CLAHE yerel kontrastı artırır, gürültüyü de artırabilir. Sıfır padding geometriyi korur fakat kenar ipucu yaratabilir; median symmetric sınırı başka işlemdir. V2’de üretilmiş CLAHE+Gaussian dosyaları son V31 CNN enhanced yolu değildir. 16-bit PNG yeni kaynak bilgisi yaratmaz; dönüşümün sayısal değerlerini saklar. Her parametre optimal olduğu kanıtlanmış seçim değil, sabit karşılaştırma ayarıdır.




## Otsu'dan öğrenilmiş segmentasyona

Otsu histogramı iki yoğunluk grubuna ayırır; anlamsal akciğer sınırını öğrenmez. V5'te median 3×3, opening disk yarıçapı 2, closing yarıçapı 5, boşluk doldurma, sınırlı bileşen seçimi ve %5 kırpma payı uygulandı. Development üzerinde seçilen varyant 6, control medyan Dice 0,5988; koruma 10/20; sınıf fallback 0/4/6 ile kapıyı geçemedi.

V6, ImageNet başlangıçlı ResNet-18 omurgalı DeepLabv3+ kullanır: arka plan/akciğer, 256×256 oran korumalı gri görüntünün üç kanala çoğaltılması. Eğitim yalnız 20 development maskesiyle yapıldı; beş kat çapraz doğrulamada her katta 16 eğitim / 4 dışarıda tutulan örnek, ardından tüm 20 ile son eğitim. Adam 0,001; batch 4; 50 epoch; Dice ve çapraz entropi kaybı; seed 42. Döndürme ±10°, öteleme ±%10, ölçek 0,9–1,1, parlaklık/kontrast ±%15; yatay çevirme yoktur.

Eski control daha önce görüldüğü için V6 kapısında kullanılmadı. Yeni 20 control görüntüsü eğitim havuzundan ayrı listede kilitlendi. Final kontrolü, eski 40 ve yeni 20 segmentasyon kaynağının test görüntüleriyle yol veya piksel özeti çakışmasının sıfır olduğunu doğruladı.

| Ölçüt | Otsu V5 | DeepLabv3+ V6 |
|---|---:|---:|
| Control medyan Dice | 0,5988 | 0,8596 |
| Development beş kat medyan Dice | uygulanmadı | 0,8695 |
| En az %95 akciğer koruyan kırpma | 10/20 | 20/20 |
| Sınıf başına fallback | 0 / 4 / 6 | 0 / 0 / 0 |
| Kapı | kaldı | geçti |

Farklı control kümeleri nedeniyle iki Dice değeri eşleştirilmiş iyileşme kanıtı değildir. Dice, kesişim piksel sayısının iki katının iki maskenin piksel sayıları toplamına oranıdır. IoU, kesişim piksel sayısının birleşim piksel sayısına oranıdır; M algoritma, R öğrenci maskesidir. Sabit kapı: medyan Dice≥0,80, en az 18/20 kırpma akciğerin ≥%95'ini korumalı, sınıf başına en fazla bir fallback. Son işlem: eşik 0,5, en büyük en fazla iki bileşen, boşluk doldurma, iki tarafta bileşen/alan %10–70 şekil kontrolü, %5 kutu payı. Bu eşikler testten sonra değiştirilmedi.

## CNN ve ROI deneyleri

CNN (Convolutional Neural Network; evrişimli sinir ağı) adayları B: ResNet-18 enhanced, C: ResNet-50 enhanced, D: ResNet-50 baseline, E: ResNet-50 ROI'dir. Enhanced yöntemi median ve CLAHE içerir. ROI (Region of Interest; ilgi bölgesi), öğrenilmiş maskenin paylı kutusudur; kutu içindeki görüntü kullanılır, dış pikselleri siyaha boyayan ayrı bir giriş uygulanmaz. Geçersiz maskede tam görüntüye dönülür.

Ortak CNN ayarları seed 42, batch 16, 10 epoch, Adam öğrenme oranı 0,0001; dönüş ±5°, öteleme ±10 piksel, ölçek 0,95–1,05; yatay çevirme yok. Sınıf ağırlığı N/(3n_c), yalnız eğitim sayılarından hesaplanır. Her ağın en iyi doğrulama macro-F1 kaydı alınır. E'nin kaydı epoch 5, iterasyon 952'dir. E'ye ek düzenlileştirme uygulanmadı; karşılaştırma planını değiştirmek yerine gelecek çalışmaya bırakıldı.

A ve A-ROI, GLCM (Gray-Level Co-occurrence Matrix; gri seviye eş oluşum matrisi) öznitelikleriyle SVM (Support Vector Machine; destek vektör makinesi) referanslarıdır. Gaussian çekirdek, bire karşı bir ECOC (Error-Correcting Output Codes; hata düzeltici çıktı kodları), C seçenekleri 0,1; 1; 10; ölçek seçenekleri 1, √d ve 2√d. A-ROI seçimi C=10, ölçek=10,5830, doğrulama macro-F1=0,6837. C–E kırpmayı aynı filtreyle karşılaştırır; D–E filtre ve kırpmayı birlikte değiştirir.

## Önceden belirlenmiş seçim ve test protokolü

Seçim doğrulama macro-F1, eşitlikte dengeli doğruluk ve sonra tam görüntü sadeliğiyle yapılır. E doğrulamada D'den düşüktü: 0,7865 ve 0,8242. Bu nedenle D kilitlendi. SVM adayları karşılaştırma temelidir; masaüstü CNN seçim havuzuna dahil edilmez.

E ve A-ROI test çıkarımı bir kez yapıldı. FINAL aşamasında yalnız kayıtlı tahminler, kaynak kimlikleri ve metrik aritmetiği denetlendi. E'nin 624 tahmini tam olarak test-manifest yolları ve piksel SHA-256 (Secure Hash Algorithm; güvenli özet algoritması) değerleriyle eşleşti. Test ROI girdileri ham test görüntülerinden bellekte üretildi; eğitim/doğrulama önbelleği okunmadı. Sınıf sırası Normal/Bakteriyel/Viral, D ile aynı. E karışıklık matrisi CSV'den bağımsız yeniden hesaplandı.

Macro-F1 sınıf F1 değerlerinin, dengeli doğruluk sınıf duyarlılıklarının ortalamasıdır. %95 GA (Güven Aralığı) görüntü düzeyinde 1000 bootstrap tekrarı, seed 42, yüzdelik yöntemle hesaplandı. McNemar iki yönlü kesin binom testi; D–E, C–E, A–A-ROI için Bonferroni düzeltmesi. ROC (Receiver Operating Characteristic; alıcı işletim karakteristiği) ve AUC (Area Under the Curve; eğri altındaki alan) her sınıfı diğerlerine karşı değerlendirir. Hasta bağımsızlığı doğrulanmadığından bu aralıklar hasta düzeyindeki belirsizlik değildir.



## El yapımı öznitelikler

GLCM (Gray-Level Co-occurrence Matrix; gri düzey eş oluşum matrisi), komşu yoğunluk çiftlerinin sıklığını sayar. 16 düzey, mesafeler 1 ve2 piksel,0/45/90/135 derece yönler, symmetric=true, GrayLimits[0,1]. Tam görüntü/sol yarı/sağ yarı için kontrast, homojenlik, enerji, korelasyonun dört yön ortalamaları alınır:3×2×4=24. Yoğunluk ortalaması, standart sapması, %10 ve%90 yüzdelikleriyle 28’e tamamlanır. Kod: +p31/features.m:1–15.

|Öznitelik|Anlam|
|---|---|
|Kontrast|Komşu gri seviyelerin farkı büyüdükçe artar.|
|Homojenlik|Birbirine yakın gri seviyelerin birlikteliği.|
|Enerji|GLCM olasılıklarının kare toplamı; düzenlilik.|
|Korelasyon|Komşu yoğunlukların standartlaştırılmış ilişkisi.|
|Ortalama / standart sapma|Genel yoğunluk düzeyi / yayılım.|
|%10 / %90 yüzdelik|Yoğunluk dağılımının alt ve üst kısmı.|


A, enhanced tam görüntünün dolgu eklenmeden önceki çıktısını kullanır (`p31.input` ikinci çıktısı). Önceki V5 raporundaki “padding dahil” ifadesi kodla uyumlu değildi; burada düzeltildi. A-ROI yalnız maske içindeki pikselleri ve iki ucu maskede olan komşulukları sayar. Eğitimden öğrenilen standartlaştırma ve dokuz ayarlık SVM araması korunur.


## Test sonuçları
A: tam görüntü SVM; A-ROI: maskeli SVM; B: ResNet-18 enhanced; C: ResNet-50 enhanced; D: ResNet-50 baseline; E: ResNet-50 ROI.

| Model | Doğruluk | Macro-F1 | %95 GA | Dengeli doğruluk |
|---|---:|---:|---|---:|
| A | 0,7308 | 0,7201 | 0,6814–0,7574 | 0,7248 |
| A-ROI | 0,7115 | 0,7014 | 0,6633–0,7367 | 0,7064 |
| B | 0,7788 | 0,7722 | 0,7400–0,8034 | 0,7910 |
| C | 0,7548 | 0,7426 | 0,7067–0,7761 | 0,7642 |
| D | 0,7772 | 0,7684 | 0,7322–0,7984 | 0,7844 |
| E | 0,9054 | 0,8934 | 0,8643–0,9185 | 0,8918 |

GA (Güven Aralığı): 1000 görüntü düzeyinde bootstrap, seed 42, yüzdelik yöntem. Önceki A/B/C/D tahminleri yeniden çıkarılmadı; kayıtlı CSV dosyaları kullanıldı. E ve A-ROI test tahminleri bu çalışma için bir kez üretildi.


## Sınıf düzeyinde sonuçlar
P: precision (kesinlik), R: recall (duyarlılık), F1: harmonik ortalama, AUC: Area Under the ROC Curve (ROC eğrisi altındaki alan); her sınıf diğerlerine karşı değerlendirilir.

| Model | Sınıf | P | R | F1 | AUC |
|---|---|---:|---:|---:|---:|
| A | Normal | 0,7718 | 0,6795 | 0,7227 | 0,8469 |
| A | Bacterial | 0,7863 | 0,8058 | 0,7959 | 0,8895 |
| A | Viral | 0,6000 | 0,6892 | 0,6415 | 0,8096 |
| A-ROI | Normal | 0,7468 | 0,7436 | 0,7452 | 0,8873 |
| A-ROI | Bacterial | 0,8028 | 0,7066 | 0,7516 | 0,8785 |
| A-ROI | Viral | 0,5562 | 0,6689 | 0,6074 | 0,8415 |
| B | Normal | 0,9803 | 0,6368 | 0,7720 | 0,9692 |
| B | Bacterial | 0,8879 | 0,8512 | 0,8692 | 0,9608 |
| B | Viral | 0,5458 | 0,8851 | 0,6753 | 0,8865 |
| C | Normal | 0,9923 | 0,5513 | 0,7088 | 0,9640 |
| C | Bacterial | 0,8444 | 0,8967 | 0,8697 | 0,9553 |
| C | Viral | 0,5274 | 0,8446 | 0,6494 | 0,8686 |
| D | Normal | 1,0000 | 0,6325 | 0,7749 | 0,9526 |
| D | Bacterial | 0,8583 | 0,8760 | 0,8671 | 0,9599 |
| D | Viral | 0,5459 | 0,8446 | 0,6631 | 0,8757 |
| E | Normal | 0,9565 | 0,9402 | 0,9483 | 0,9925 |
| E | Bacterial | 0,9044 | 0,9380 | 0,9209 | 0,9779 |
| E | Viral | 0,8252 | 0,7973 | 0,8110 | 0,9523 |


## Eşleştirilmiş hata testi
McNemar: iki yönlü kesin binom testi; üç karşılaştırmada Bonferroni düzeltmesi. Test sonuçları ilk doğrulama seçimini değiştirmedi; V6.1 dağıtım kararı ise bu sonuçlar görüldükten sonra verildi.

| Çift | İlk yanlış / ikinci doğru | İlk doğru / ikinci yanlış | Ham p | Düzeltilmiş p |
|---|---:|---:|---:|---:|
| D_E | 104 | 24 | 4,57829e-13 | 1,37349e-12 |
| C_E | 117 | 23 | 2,33107e-16 | 6,9932e-16 |
| A_AROI | 62 | 74 | 0,345593 | 1 |


## Normal → Viral hataları
Doğrulama: D 9/267, E 6/267. Test: D 74/234, E 14/234.


## Grad-CAM dikkat oranı
Grad-CAM (Gradient-weighted Class Activation Mapping; gradyan ağırlıklı sınıf etkinlik haritası) iki modelde de aynı gerçek sınıf hedefiyle hesaplandı. Pozitif enerjinin DeepLabv3+ maskesi içinde kalan kısmı / girişteki tüm pozitif enerji. Paydada dolgu bulunur; sıfır enerjide oran tanımsızdır ve geçerli adet ayrıca verilir. Fallback örnekleri de dahildir; dikkat payı gerçek tahmin maskesiyle hesaplanır, tam görüntüye dönüş maskesiyle yapay olarak artırılmaz. ROI geometrisi paydayı değiştirdiği için daha yüksek oran tek başına daha doğru tanı veya nedensel açıklama değildir.

| Alt küme | Adet | D ort. / medyan | E ort. / medyan | D/E geçerli |
|---|---:|---|---|---|
| Normal | 234 | 0,2444 / 0,2417 | 0,3696 / 0,3542 | 230/234 |
| Bacterial | 242 | 0,3054 / 0,3066 | 0,3197 / 0,3221 | 242/242 |
| Viral | 148 | 0,2875 / 0,2878 | 0,3353 / 0,3368 | 148/148 |
| DErrorSubset | 74 | 0,2184 / 0,2195 | 0,3857 / 0,3700 | 70/74 |
| EErrorSubset | 14 | 0,1437 / 0,1459 | 0,5414 / 0,5330 | 11/14 |

Grad-CAM yürütme hatası yoktur. D için 4 sıfır-enerjili haritanın oranı tanımsızdır ve ortalamaya alınmaz. Ham röntgen içeren galeri bu GitHub paketine dahil edilmedi; yerel V6 kanıt klasöründe aynı 12 D hatasının D/E karşılaştırması korunur.


## Tam görüntüye dönüş kayıtları

| Sınıf | Eğitim | Doğrulama | Test |
|---|---:|---:|---:|
| Normal | 0/1081 | 0/267 | 0/234 |
| Bacterial | 8/1735 | 1/433 | 1/242 |
| Viral | 1/989 | 0/248 | 0/148 |


## Kanıt ile açıklama hipotezini ayırma

**Kanıt:** E doğrulamada daha düşükken (0,787 ve D 0,824), testte belirgin biçimde daha yüksek çıktı: macro-F1 0,893 ve 0,768; Normal→Viral 14 ve 74/234; Bonferroni düzeltilmiş McNemar p≈1,37 × 10^(-12). Bu sonuç, ROI'nin bu testte daha iyi olduğunu gösterir; bağımsız bir veri setinde üstünlük garantisi vermez. E eğitim F1 değerinin 1,0'a ulaşması ve en iyi kayıttan sonra doğrulama kaybının daha yüksek seyretmesi aşırı uyumla tutarlıdır; kayıp tekdüze artmamıştır.

**Hipotez:** Tam görüntü modelleri eğitim dağılımına özgü, akciğer dışı kısa yol ipuçlarını kullanmış olabilir. ROI bu ipuçlarının bir bölümünü azaltmış olabilir. Bu açıklama bu deneyde kanıtlanmadı; Grad-CAM nedensel açıklama veya anatomik doğruluk kanıtı değildir. Yeniden boyutlandırma/kırpma, görüntü dağılımı ve örneklem farkları da olası etkenlerdir.

## V6.1 dağıtım kararı — 26 Aralık 2026

Önceden belirlenmiş seçim doğrulamaya dayanıyordu: D macro-F1 0,8242; E 0,7865. D kilitlendi ve bu kayıt değiştirilmedi. Testten sonra E'nin macro-F1 0,8934 ve D'nin 0,7684; Normal→Viral hatalarının 14 ve 74/234; düzeltilmiş McNemar p=1,37e-12 olduğu görüldü. Kullanıcı bu sonuçlara dayanarak uygulamada E'nin varsayılan olmasını istedi. Karar results/deployment_decision.json içinde ayrıca kaydedildi.

Bu, test sonrası (post-hoc) bir dağıtım seçimidir. E'nin %90,54 doğruluğu ve diğer test ölçümleri bu seçimden sonra iyimser performans tahminleri olarak okunmalıdır; bağımsız doğrulama sonucu değildir. Bootstrap aralıkları da bu seçim yanlılığını düzeltmez. D'nin önceden belirlenmiş sonuçları tablolarda korunur; config.json içinde app_model=D ile kullanılabilir. Yeni eğitim, eşik değişikliği veya test çıkarımı yapılmadı.

D tam görüntüyü median/CLAHE filtresi olmadan kullanır. E kilitli DeepLabv3+ maskesinin %5 paylı kutusunu kırpar; oran koruyan 224 yeniden boyutlandırma, 3×3 median, CLAHE ve sıfır dolgu uygular. Maske geçersizse E'nin değerlendirmesindeki aynı tam görüntü enhanced yoluna döner. Kutu içinde akciğer dışı pikseller bulunabilir; giriş yalnız maske piksellerinden oluşmaz.

C aynı filtreleri kırpmasız kullanır: doğruluk C %75,48, E %90,54; filtresiz D %77,72. Bu karşılaştırma kazancı yalnız filtrelemeyle açıklamayı desteklemez ve kırpmanın katkısına işaret eder. Tek nedenin kırpma olduğunu kanıtlamaz. Yeni bağımsız dış veriyle E doğrulanmalıdır.

## Sınırlamalar ve gelecek çalışma

Referans maskeler öğrenci çizimleridir; bağımsız uzman/ikinci değerlendirme doğrulanmadı. Segmentasyon geliştirmesi yalnız 20 örneğe dayanır. Dosya grupları gerçek hasta kimliği değildir; testin tarihsel kullanımına erişim vardır. Dış merkez, farklı yaş ve cihazlarda doğrulama yapılmadı. Eğitim/uygulama ön işlemesi aynı olsa da veri dağılımı değişimi giderilmiş sayılmaz.

Gelecek çalışma: yeni bağımsız veriyle ROI doğrulaması; uzman maskeleri ve daha geniş geliştirme verisi; yeni protokol altında doğrulama üzerinden düzenlileştirme incelemesi. V6.1 tesliminde eğitim veya eşik değişikliği yapılmadı; test sonrası dağıtım seçimi yukarıda açıklandı.

## Uygulama ve teslim

V6.1 uygulaması varsayılan E'yi kullanır; D yapılandırmadan açılabilir. E'de DeepLab kutusu tahmin girdisini belirler; D'de maske yalnız gösterimdir. Türkçe/İngilizce açıklama kullanılan yolu ve tam görüntüye dönüşü belirtir. Grad-CAM kırpılmış girişte hesaplanır, dolgu çıkarılır ve kayıtlı kutuyla özgün görüntüye taşınır. Dışa aktarma model adını ve 1 tabanlı, uçları dahil [x1 y1 x2 y2] kırpma kutusunu içerir. Orijinal, model girdisi, Grad-CAM ve akciğer sekmeleri; üç model skoru; HTML/JSON dışa aktarma bulunur. Konumlar config.json üzerinden çözülür. Model dosyaları Git'e alınmaz, dosya özetleri models/manifest.json içindedir; GitHub Release varlıkları olarak ayrı tutulur.

V6.1 işlevsel kontrolleri geçti: E ve D için beşer doğrulama görüntüsünde uygulama/çevrimdışı CPU skor farkı sıfır; geçersiz maskede dönüş, Grad-CAM eşleme, TR/EN, dışa aktarma ve D yapılandırması doğrulandı. Ancak istenen sıkı eşleşme koşulu geçmedi: E'nin tek görüntülü CPU skoru ile eski GPU/batch-16 doğrulama skoru arasındaki en büyük fark 9,1851e-5; sınır 1e-6 idi. Aynı GPU/batch-16 yürütmesi yeniden üretildiğinde fark 4,44e-16 oldu. Tolerans gevşetilmedi; test sayıları değiştirilmedi. run_release_tests bu nedenle sonuçları kaydettikten sonra hata koduyla biter. Kayıt: results/release_checks/v61_tests.json.

47 eski sonuç dosyası ve dört dış modelin SHA-256 değerleri değişmedi. Test görüntüsü çıkarımı ve eğitim yapılmadı. Manuel tıklama ve farklı ekran çözünürlükleri kontrol edilmedi. Veri görüntüleri ve kaynak maskeler bu depoda dağıtılmaz.

Eğitim amaçlı prototiptir; tıbbi tanı yerine geçmez.

## Kaynaklar

[1] Kaggle, Paul Mooney, Chest X-Ray Images (Pneumonia). https://www.kaggle.com/datasets/paultimothymooney/chest-xray-pneumonia

[2] Kermany DS ve ark. Identifying Medical Diagnoses and Treatable Diseases by Image-Based Deep Learning. Cell, 172(5), 1122–1131.e9, 2018. https://doi.org/10.1016/j.cell.2018.02.010
