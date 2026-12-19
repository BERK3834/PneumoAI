# PneumoAI — Teknik gerekçe ve savunma rehberi

Tarih: 11 Aralık 2026. Dayanak: V2.1 kaynak kodu ve kayıtlı sonuçlar. Amaç: Her tercihi mekanizma, gerekçe, alternatif, risk ve kanıtıyla açıklamak. Bu belge henüz yapılmamış deneyleri yapılmış gibi göstermez.

## 1. Savunmada kullanacağımız karar standardı

Her işlem için şu yedi soruyu cevaplarız: Ne yapıyor? Hangi sorunu hedefliyor? Mekanizması nedir? Hangi ayarla uygulandı? Alternatifi nedir? Ne kaybettirebilir? Etkisini nasıl doğrularız?

Durumları ayırırız: UYGULANDI = kodda var; DOĞRULANDI = belirtilen test gerçekten geçti; PLANLANDI = henüz yapılmadı; SINIR = mevcut kanıtın kapsamadığı nokta. Kod testi, klinik başarı testi değildir. Makul gerekçe, optimum ayarın deneysel kanıtı değildir.

Kısaltmaları ilk kullanımda İngilizce açık adı ve Türkçe anlamıyla veririz; bağımsız tablo/slaytta yeniden açıklarız. Sonrasında mümkünse Türkçe terimi kullanırız. Her teknik sayı bir kaynak, kod tercihi veya deney sonucu olarak işaretlenir. Hoca yeni bir soru sorarsa bilmediğimiz noktayı ölçülecek açık konu olarak kaydederiz; cevap uydurmayız.

## 2. Hedef ve gerçek durum

Hedef çalışan MATLAB masaüstü uygulaması: görüntü seç → aynı ön işleme → eğitilmiş model → Normal/Bacterial/Viral skorları → sonuç raporu. Bu, görüntü sınıflandırmasıdır; lezyon konum kutusu veya segmentasyon maskesi eğitimi değildir.

V1–V2.1 veri denetimi ve ön işleme tamamlandı. 5856 ham kayıt, 5377 kabul, 3805 eğitim, 948 doğrulama, 624 orijinal test. Ek tekilleştirilmiş test 618. Üç ön işleme için 16131 görüntü dosyası vardır; bunlar 16131 bağımsız çekim değildir. V3 eğitim/değerlendirme ve tek görüntü tahmin kodu hazır; küçük yapay ağlarla gerçek eğitim testi geçti. Gerçek pnömoni modeli henüz eğitilmedi; son kullanıcı arayüzü V4'tedir.

ResNet (Residual Network; artık bağlantılı ağ)-50 ana geliştirme adayı, ResNet-18 hafif referanstır. Sayılar yazılım sürümü değil mimari derinliğidir. Nihai model doğrulama verisiyle seçilir. Pediatrik görüntülerle geliştirilen sistemin yetişkin ve farklı merkez başarısı gösterilmedi.

## 3. Kodda gerçek işlem sırası

Kaynak: Kaggle_UcSinif/v2_1_hazirlik/+cxr/read_image.m ve preprocess.m.

1. Dosyayı aç; bit derinliği/kanal/tek kare koşullarını denetle.
2. Gri tona dönüştür; sabit bit derinliği ölçeğiyle [0,1] aralığına al.
3. En-boy oranını koruyan bilinear yeniden örnekleme ve antialiasing uygula.
4. Buradan üç kol üret: baseline; yerel kontrast eşitleme; yerel kontrast eşitleme ardından Gaussian yumuşatma.
5. Her kolu merkezlenmiş sıfır dolguyla 224×224'e tamamla.
6. 16 bit kayıpsız görüntü dosyasına nicemle, yaz ve geri oku.

Baseline bile yeniden boyutlandırma içerir; ham görüntüyle tamamen aynı değildir. Üç kol üç model girdi seçeneğidir; tanı sınıflarıyla karıştırılmaz.

## 4. Gri ton ve normalizasyon

RGB (Red, Green, Blue; kırmızı, yeşil, mavi) görüntü rgb2gray ile yoğunluk görüntüsüne dönüştürülür. Tek kanallı kaynak kodda üç kez kopyalanıp aynı dönüşümden geçirilir. Bu yol ortak okuma/hash arayüzü sağlar; yeni bilgi üretmez. Renkli işaret içeren bir dosyanın her renkli ayrıntısının korunacağı iddia edilmez.

uint8 (işaretsiz 8 bit tamsayı) için x/255; uint16 (işaretsiz 16 bit tamsayı) için x/65535 ölçeklemesi im2single ile yapılır. single, 32 bit kayan noktalı hesap türüdür. Görüntü başına min–max germe veya z-skor normalizasyonu bu aşamada yapılmaz. Böylece her görüntünün en koyu/en açık pikseli zorunlu olarak yeni uç değerlere taşınmaz. Koddaki [0,1] kırpması sınır korumasıdır; gürültü giderme işlemi değildir.

İleride modelin giriş aralığı/normalizasyonu ayrıca doğrulanır. Ön işleme [0,1] çıktısı ile hazır ağın beklediği ölçek aynı varsayılmaz. Eğitim ve tahmin tek bir dönüşüm kullanır. Modelin kendi normalizasyonu varken ikinci kez uygulama yapılmaz.

## 5. Yeniden boyutlandırma: neden 224, neden bilinear?

H = yükseklik, W = genişlik, S = hedef boyut. Ölçek s=S/max(H,W); yeni boyutlar round(sH), round(sW). Tamsayı yuvarlama nedeniyle en-boy oranında çok küçük fark olabilir; anatomiyi doğrudan kareye esnetme yoktur. 224 seçimi hazır ResNet girişine uyum ve hesap bütçesi içindir, tıbbi optimum çözünürlük olduğu için değil. Küçültme ayrıntı kaybettirebilir; yüksek çözünürlük karşılaştırması ancak ayrı deneyle savunulur.

Bilinear, üçgensel çekirdekli doğrusal yeniden örneklemedir. Basit bir ara nokta iki eksendeki yakın değerlerden ağırlıklı hesaplanır. Küçültmede antialiasing (örnekleme kaynaklı yalancı örüntüleri azaltma) nedeniyle etkin destek daha geniş olabilir; her durumda yalnız dört kaynak piksel kullanıldığını söylemeyiz. Antialiasing yüksek frekansların küçük görüntüde yanlış desenlere dönüşmesini azaltır; silinen bilgiyi geri getirmez.

Alternatifler: nearest-neighbor (en yakın komşu) hızlıdır ama yoğunluk görüntüsünde bloklaşma yapabilir; kategorik maskelerde etiket değerlerini korumak için uygundur. Bicubic (kübik enterpolasyon) daha yumuşak sonuç verebilir ancak ek hesap ve bazı koşullarda taşma/çınlama riski vardır. Bilinear burada basit, ortak ve sınırlı bir başlangıç tercihidir; bütün alternatiflerden üstünlüğü ölçülmedi. [S1]

## 6. İki farklı padding: birbirine karıştırılmamalı

Padding = görüntünün sınırını dolgu değerleriyle genişletmek. Bizde iki ayrı amaç vardır.

### 6.1. Kare giriş için merkezlenmiş zero padding (sıfır dolgu)

Filtreler bittikten sonra 224×224 sıfır matris oluşturulur; görüntü ortasına yerleştirilir. Üst/sol dolgu floor((S-yeniBoyut)/2), kalan alt/sağa gider. Tek sayıda fark varsa iki taraf bir piksel farklıdır; tam simetri iddia edilmez.

Örnek: 1000×1500 görüntü → 149×224; 75 eksik satırın 37'si üste, 38'i alta eklenir. Dolgu oranı 1-(149×224)/(224×224), yaklaşık %33,48'dir.

Gerekçe: Kırpma yapmadan bütün görüntü alanını korumak; kenar dokusunu dışarı kopyalamadan sabit girdi boyutu sağlamak. Sıfır burada [0,1] ölçeğinde siyahtır. Alternatif merkez kırpma periferik anatomiyi kaybettirebilir; doğrudan kareye esnetme oranları bozar. Yansıtma veya kenarı çoğaltmayla kareye tamamlama yapay doku uzantıları yaratabilir. Bu alternatiflerin bizim verimizde daha kötü olduğu deneysel olarak gösterilmedi.

Risk: Siyah bantlar ve dolgu oranı sınıfa ilişkin yan ipucu olabilir. Geçmiş V2 sınıf ortalamaları yaklaşık Normal %19,07, Bacterial %32,02, Viral %33,44 idi. Bu ilişki nedensel yanlılık kanıtı değildir ama incelenmelidir. Öğrenilecek modelin kenarlara duyarlılığı ve yalnız boyut/dolgu özelliklerinden oluşan eğitim/doğrulama kontrol modeli önerilen kontrollerdir.

### 6.2. Gaussian filtresinin sınır hesabında replicate padding (kenarı tekrarlama)

Filtre komşuluğu görüntü sınırını aştığında eksik komşu yerine en yakın sınır pikseli kullanılır. Çıktı boyutu büyümez. Amaç filtre hesabında dışarıya siyah eklenmesi nedeniyle kenarın yapay koyulaşmasını azaltmaktır. Kod bunu açıkça 'Padding','replicate' ile seçer.

Symmetric (yansıtmalı) sınır bir alternatiftir; circular (dairesel) karşı kenardan piksel taşır ve periyodik varsayım getirir. Göğüs röntgeninin karşı kenarları periyodik devam gibi kabul edilmediğinden dairesel seçenek seçilmedi. Kenarı tekrarlama da kusursuz değildir; sınır boyunca sabit devam varsayar. [S3]

Bu iki dolgu, evrişimli ağın kendi katmanlarındaki padding ile de aynı karar değildir; hazır ağın katman davranışı model aşamasında ayrıca incelenir. Yeniden örnekleme ve yerel kontrast fonksiyonlarının kendi sınır işlemleri bu iki açık kod seçimiyle eşanlamlı değildir.

## 7. Yerel kontrast işlemi: türü, mekaniği ve ayarları

CLAHE (Contrast-Limited Adaptive Histogram Equalization; kontrastı sınırlı uyarlamalı histogram eşitleme) doğrusal bir konvolüsyon filtresi değildir. Görüntü içeriğine bağlı, doğrusal olmayan yerel yoğunluk dönüşümüdür.

Mekanizma: Görüntü bölgelere ayrılır; her bölgenin yoğunluk histogramı üzerinden dönüşüm oluşturulur; yüksek histogram tepeleri kontrast sınırıyla kontrol edilir; bölgeler arası dönüşümler harmanlanır. Amaç yerel kontrastı değiştirmektir, kayıp anatomik bilgiyi üretmek değildir.

Kod: ClipLimit=0.01; Distribution='uniform'; NumTiles=min([8 8],max([2 2],floor(size(a)/2))). Buradaki 8×8, sekiz piksellik filtre değil bölge sayısıdır. Küçük görüntülerde bölge sayısı azaltılır. Yeniden boyutlandırılan kısa kenar 4 pikselin altına düşerse ortak üretim açık hatayla durur.

0.01 ve üst sınır 8×8 yaygın MATLAB başlangıç ayarlarıyla uyumludur. ClipLimit, normalize kontrast kontrol parametresidir; 'görüntünün yüzde biri kırpılıyor' veya 'pikseller 0.01'e sınırlandırılıyor' demek değildir. Uniform, hedef histogram dönüşüm dağılımıdır; görüntüye uniform gürültü eklemek değildir. Histogram bölmesi sayısı kodda ayrıca verilmediğinden fonksiyon varsayılanına bağlıdır. [S2]

Alternatif global histogram eşitleme tüm görüntüye tek dönüşüm uygular; farklı yerel aydınlık bölgelerine aynı şekilde uyarlanamaz. Sınırsız yerel eşitleme gürültüyü güçlendirebilir. Seçilen sınırlı yöntem de gürültü/yazı/kenarları büyütebilir. Yararı doğrulama performansıyla ölçülecek; görsel olarak daha belirgin görünmesi modelin daha doğru olacağını kanıtlamaz.

## 8. Gaussian filtresi: neyi yapar, neyi yapmaz?

Tür: Doğrusal, uzaysal, alçak geçiren yumuşatma filtresi. G(x,y) ∝ exp(-(x²+y²)/(2σ²)); sonlu çekirdek ağırlıkları toplamı 1 olacak şekilde normalize edilir. Yakın pikseller daha yüksek ağırlıkla ortalamaya katılır. σ (sigma; standart sapma) yayılımı kontrol eder.

Kodda sigma=0.5, iki eksende aynı; birimi yeniden boyutlandırılmış görüntünün pikselidir, milimetre değildir. FilterSize belirtilmedi; MATLAB'ın 2×ceil(2×sigma)+1 varsayılanıyla bu ayarda 3×3 çekirdek oluşur. Kenar hesabı en yakın sınır değerini tekrarlar. [S4]

Gerekçe: Yerel kontrast işleminin güçlendirebileceği küçük yoğunluk dalgalanmalarını hafifçe bastırmayı denemek. 0.5 düşük şiddetli bir başlangıç ayarıdır; veri üzerinde optimum olduğu ölçülmedi. Gürültünün gerçekten Gaussian dağıldığı iddia edilmiyor. Aynı mekanizma ince anatomik ayrıntıları da silebilir; filtre bir hastalık tespit aracı değildir.

Neden önce resize? Sabit hedef ölçekte öngörülebilir filtre genişliği ve düşük hesap maliyeti. Dezavantajı: kaynakta farklı çözünürlüklerde aynı anatomik ölçeğe karşılık gelmemesi. Neden kontrast işleminden sonra? Sonradan güçlenen dalgalanmaları yumuşatma hipotezi. Önce yumuşatma farklı bir deneydir, test edilmedi.

Median (ortanca) doğrusal olmayan ve dürtü gürültüsüne uygun bir alternatiftir; bu veride tuz-biber gürültüsü baskın diye kanıtımız yok. Bilateral filtre kenarları korumayı hedefler ama ek parametre ve maliyet getirir. Projeyi yapılabilir tutmak için zorunlu kapsam değiller.

Önemli deney sınırı: Baseline / yerel kontrast / yerel kontrast+Gaussian karşılaştırması, yumuşatmanın kontrast işlemine ek katkısını ölçer. Gaussian'ın tek başına katkısını ayıramaz; böyle bir iddia için Gaussian-only kolu gerekir. Şu anda bu dördüncü kol zorunlu değildir.

## 9. İşlem sırasının gerekçesi

Kare dolgu en son eklenir; böylece siyah bandın yerel histogramlara girmesi ve filtre sırasında anatomik kenarla karışması azaltılır. Bu karar bütün sınır etkilerini yok etmez. Üç kol aynı kaynak, geometri ve dolgu konumuna sahiptir; değişen ana faktör kontrast/yumuşatma işlemidir.

## 10. Saklama ve sayısal doğruluk

PNG (Portable Network Graphics; kayıpsız raster görüntü biçimi) kullanılır. Değerler q=round(65535×x) ile 16 bit tamsayıya çevrilir; geri okumada x'=q/65535. İdeal yuvarlama hatası en fazla 0.5/65535 ≈ 7.63×10^-6; kayan nokta hesabı küçük farklar ekler. Koddaki kabul sınırı 1/65535'tir. Önceki gerçek V2 maksimum hata yaklaşık 7.689×10^-6 idi.

16 bit çıktı, 8 bit kaynakta hiç olmayan anatomik ayrıntı üretmez; ara işlemlerin yeni yoğunluk değerlerini daha ince adımla saklar. Dosya yazıldıktan sonra tamsayı piksel eşitliği ve normalizasyon hatası kontrol edilmiştir. JPEG (Joint Photographic Experts Group; yaygın kayıplı görüntü sıkıştırma standardı) ile tekrar kaydetmek yeni sıkıştırma kaybı ekleyebilirdi.

Üç kolun ayrı saklanması tekrar üretim süresini azaltır ama disk harcar. V2.1 yeni büyük görüntü kopyası oluşturmaz. Yeni üretim fonksiyonunda kalan dosyalar için boyut tahmini ve 2 GiB (gibibyte; 2^30 bayt) rezerv kontrol edilir; bu, başka uygulamalar diski doldurursa yazmanın asla başarısız olmayacağı garantisi değildir.

## 11. Kopya/benzerlik denetiminin mekaniği

SHA-256 (Secure Hash Algorithm, 256 bit; kriptografik özet) açılmış piksel dizisinin kimliğini denetler. Bizim uygulama başlığı boyut/kanal/veri türünü de içerir. Böylece dosya metadatası değişmiş olsa bile aynı standart piksel temsili eşleştirilebilir. Bu, aynı hastanın farklı çekimlerini bulmaz; gri/RGB standartlaştırma ve bit derinliği kuralları sonucu etkiler.

dHash (difference hash; fark tabanlı algısal özet) görüntüyü 8×9'a indirir, yatay komşuların büyüklük karşılaştırmalarından 64 bit üretir. İki özetin farklı bit sayısı Hamming uzaklığıdır. V2.1 eşiği 5'tir. Küçük özet bilgi kaybettirir; aynı özet aynı görüntü demek değildir.

pHash (perceptual hash; algısal özet) 32×32 görüntünün DCT (Discrete Cosine Transform; ayrık kosinüs dönüşümü) katsayılarından düşük frekanslı 8×8 bloğu kullanır. Kod, ilk sabit bileşeni medyan hesabından çıkarır; 64 bit vektörde o bileşene ait bit yine vardır. Eşik uzaklık 8. Düşük frekans özeti ayrıntıları ve bazı dönüşümleri kaçırabilir.

SSIM (Structural Similarity Index; yapısal benzerlik indeksi) yerel parlaklık, kontrast ve yapı benzerliğini değerlendirir. NCC (Normalized Cross-Correlation; normalize çapraz korelasyon) ortalaması çıkarılmış yoğunluk dizilerinin normalize iç çarpımıdır. Sabit görüntülerde payda sıfır olur; kod tanımsız değer ve bayrak üretir. İki skor da 0.90 veya üzerindeyse yüksek benzerlik adayıdır; bunlar doğrulanmış klinik eşikler değildir.

Denetim skorları için görüntüler bilinear biçimde 224×224'e esnetilir; bu karşılaştırma temsili oran koruyan eğitim girdisi değildir. Kayıtlanma/hizalama yapılmaz. Sentetik 3 derece rotasyon testi eşikleri geçmedi; dönüşüme dayanıklılık garanti değildir. 3754/3754 kısa liste çifti skorlandı; bütün olası görüntü çiftlerine bu pahalı skorlar uygulanmadı. İnsan incelemesi 0 ve yüksek eşik adayı 0 olması, kopya yokluğu değildir.

## 12. Etiket, bölünme ve veri sızıntısı

Normal klasörden, Bacterial/Viral kaynak dosya adlarındaki bacteria/virus sözcüklerinden gelir. Etiket doğruluğu bağımsız klinik uzmanla yeniden doğrulanmadı. Dosya grupları gerçek hasta kimliği değildir; shared number kuralı farklı sınıflarda fazla dışlamaya yol açabilir. 479 dışlama, 479 bozuk veya doğrulanmış kopya görüntü demek değildir.

Eğitim ağırlıkları öğrenir; validation (doğrulama) hiperparametre/ön işleme/model seçer; test kilitlenmiş seçimi değerlendirir. Veri artırma yalnız eğitimde yapılır. Aynı kaynağın üç ön işlenmiş sürümü farklı splitlere dağıtılmaz. Öğrenilen ölçekleyici, sınıf ağırlığı ve varsa özellik seçimi yalnız eğitimden türetilir. Orijinal test 624 korunur; 618 exact-pixel tekilleştirilmiş alt küme ayrı dış veri değildir.

## 13. Derin öğrenme ve eğitim mekaniği — V3 kodu hazır, gerçek eğitim bekliyor

CNN (Convolutional Neural Network; evrişimli sinir ağı) öğrenilebilir çekirdeklerle yerel özellik haritaları üretir, doğrusal olmayan aktivasyonlar ve ardışık katmanlarla temsili geliştirir. Bu çekirdekler sabit Gaussian filtresiyle aynı şey değildir; eğitimle öğrenilir.

ResNet (Residual Network; artık bağlantılı ağ) bir blokta F(x) ile uyumlu giriş/izdüşümü toplar. Bu bağlantılar derin ağ optimizasyonuna yardımcı olur; ezberlemeyi veya veri yanlılığını kendiliğinden ortadan kaldırmaz. Transfer learning (aktarım öğrenmesi) önceden eğitilmiş ağı başlangıç alır. Feature extraction (özellik çıkarımı) için omurga dondurulabilir; fine-tuning (ince ayar) bazı katmanları düşük öğrenme oranıyla günceller.

Üç çıkış skoru softmax ile normalize edilebilir: p_k=exp(z_k)/sum_j exp(z_j), sayısal uygulamada taşmayı önleyen kararlı hesap kullanılır. Cross-entropy (çapraz entropi) doğru sınıfa verilen skoru yükseltmeyi hedefleyen kayıptır; sınıf ağırlıkları uygulanırsa katsayılar yalnız eğitim sayılarından hesaplanır. Toplamı 1 olan skorların klinik olasılık olarak kalibre olduğu sonucu çıkmaz.

Adam (Adaptive Moment Estimation; uyarlamalı moment kestirimi), gradyanların birinci/ikinci momentlerini kullanarak parametre günceller. Öğrenme oranı adım büyüklüğünü, mini-batch bir güncellemede kullanılan örnek sayısını, epoch eğitim verisi üzerinden bir geçişi ifade eder. Seed rastgelelik başlangıcını sabitler; farklı donanım/yazılımda bit düzeyinde aynı sonuç garantisi değildir.

Plan: iki mimari × üç ön işleme kolu; pilotta 1e-4 öğrenme oranı, 8/16 mini-batch, başlangıç için 10 epoch üst sınırı. Bunlar optimal değil adaydır. Eşit ayar arama bütçesi ve ortak artırma politikası gerekir. ResNet-50 daha derindir diye otomatik kazanmış sayılmaz. GPU (Graphics Processing Unit; grafik işlem birimi) belleği ve gerçek eğitim süresi pilotta ölçülür; ağırlık dosyası boyutu toplam eğitim belleği değildir.

## 14. Segmentasyon, artırma ve açıklama sınırları

Veri akciğer maskeleri sağlamadığı için denetimli segmentasyon temel kapsamda yok. ROI (Region of Interest; ilgi bölgesi) için hazır bir model kullanılacaksa lisans ve çocuk görüntülerindeki maskeler kontrol edilir. Referans maske yoksa Dice (iki maskenin örtüşme katsayısı) veya IoU (Intersection over Union; kesişim/birleşim oranı) başarı iddiası yoktur.

Küçük rotasyon/öteleme eğitim artırma adayıdır; şiddeti örneklerle kontrol edilir. Büyük rotasyon, dikey çevirme veya aşırı yoğunluk değişimleri anatomik/geometrik anlamı bozabilir. Artırılmış veri yeni bağımsız hasta değildir.

Grad-CAM (Gradient-weighted Class Activation Mapping; gradyan ağırlıklı sınıf etkinlik haritası) sınıf skorunun son evrişim özelliklerine gradyanlarını kullanarak kaba duyarlılık haritası üretir. Hastalık maskesi, neden-sonuç kanıtı veya doğru tahmin garantisi değildir. Eğitim ve test hata analiziyle birlikte yorumlanır.

## 15. Değerlendirme mekaniği ve uygulama kabulü

Her sınıf için diğerleri karşı sınıf kabul edilir. TP (True Positive; doğru pozitif), FP (False Positive; yanlış pozitif), FN (False Negative; yanlış negatif). Precision=TP/(TP+FP); recall=TP/(TP+FN); F1=2×precision×recall/(precision+recall). Payda sıfırsa kullanılan kural açıkça raporlanır; sınıf sessizce ortalamadan atılmaz.

Macro-F1, üç sınıfın F1 değerinin eşit ağırlıklı ortalamasıdır. Balanced accuracy (dengeli doğruluk), bu çok sınıflı düzende sınıf recall değerlerinin ortalamasıdır. Accuracy (doğruluk), bütün doğru tahminlerin oranıdır ve kalabalık sınıftan etkilenir. Confusion matrix (karışıklık matrisi) hangi sınıfların karıştığını gösterir; eksenlerde gerçek/tahmin açıkça yazılır.

Model doğrulama verisiyle seçilir; aynı testi tekrar tekrar izleyerek seçim yapılmaz. Örnek düzeyinde güven aralıkları hasta bağımsızlığı iddiası değildir. Bağımsız dış veri kullanılmadıkça başka merkez/yetişkin başarısı gösterilmiş sayılmaz.

Uygulama kabulü: Model ve sınıf sırası kaydedilir; yükleme sonrası aynı örneğin toplu kod ve arayüz skorları tanımlı sayısal toleransta eşleşir; bozuk dosyada anlaşılır hata; ön işleme sürümü kaydedilir; tahmin süresi ölçülür; rapor dışa aktarılır. Akciğer dışı geçerli görüntüyü güvenilir reddetmek ayrı veri ve deney gerektirir. Düşük skor eşiğiyle 'kararsız' çıktısı ancak doğrulama üzerinde tanımlanıp test edilirse eklenir.

## 16. Projeyi yapılabilir tutma

Zorunlu teslim: çalışan tek görüntü sınıflandırma uygulaması, seçilmiş bir eğitilmiş model, aynı ön işleme, test metrikleri ve kullanım raporu. İki mimari/üç ön işleme kontrollü deney hedefidir. İsteğe bağlı: segmentasyon, klasik özellik modeli, yüksek çözünürlük ve geniş hiperparametre araması. Temel uygulama yetişmeden opsiyonel işler genişletilmez.

Güncel ortam engelleri: Parallel Computing Toolbox (paralel hesaplama araç kutusu) lisans hakkı görülüyor ancak kurulu değil; MATLAB GPU kullanılabilirliği ölçülmedi. ResNet destek ağırlıklarının yüklenmesi doğrulanmalı. Bu rehber hazırlanırken kurulum veya eğitim yapılmadı.

V3 güncellemesi: Gerçek ağırlık yükleme denemeleri ResNet-18/50 destek paketlerinin eksik olduğunu doğruladı. Kodun pilot/tam eğitim, doğrulama seçimi, kayıt/yükleme ve tek görüntü tahmini küçük yapay ağlarla test edildi; bu pnömoni başarısı değildir. V3 bütün öğrenilebilir parametreleri 1e-4 oranıyla ince ayarlar, ayrı başlık dondurma evresi yoktur. Sınıf ağırlıkları N/(3×n_c) ile yalnız eğitimden hesaplanır. Kontrol noktası ve aday seçiminde doğrulama makro F1; eşitlikte dengeli doğruluk ve önceden belirlenmiş sıra kullanılır. Pilot test piksellerini okumaz. Kalan iki sürüm V3 eğitim/değerlendirme ve V4 arayüz/son teslimdir. Ayrıntı: Kaggle_UcSinif/v3_egitim/TEKNIK_GEREKCE_TR.md.

## 17. Hoca sorarsa — kısa savunma kartları

- Neden 224? Hazır ağ girişine uyum ve hesap bütçesi; tıbbi optimum olduğunu iddia etmiyoruz.
- Neden siyah dolgu? Oranı ve tüm görüntü alanını korumak için; çerçeve yan ipucunu ayrıca inceleyeceğiz.
- Neden filtrede de siyah dolgu yok? Filtre komşuluğuna siyah eklenmesi kenarı yapay koyulaştırabilir; sınır değeri tekrar ediliyor.
- Neden 8×8? Yerel histogram bölgeleri için başlangıç ızgarası; sekiz piksellik konvolüsyon çekirdeği değil.
- Neden 0.01? Standart başlangıç kontrast sınırı; bu veri için optimal olduğu ölçülmedi.
- Neden sigma 0.5? Hafif yumuşatma deneyi; ayrıntı kaybı riski var ve skorlarla değerlendirilecek.
- Gürültünün Gaussian olduğunu gösterdiniz mi? Hayır; filtre türü, veri gürültüsü dağılımı için kanıt değildir.
- Filtreli görüntü daha güzel, model daha iyi mi? Bu sonucu görsel görünüşten çıkaramayız; doğrulama ölçümleri gerekir.
- Baseline neden gerekli? Ek kontrast/yumuşatmanın katkısını karşılaştıracağımız referans.
- Neden median/bilateral yok? Belirli gürültü varsayımı ve ek ayar yükü kanıtlanmadı; zorunlu kapsamı sınırladık.
- Neden 16 bit? İşlenmiş yoğunlukları daha az nicemleme hatasıyla saklamak; yeni kaynak bilgisi yaratmak değil.
- Neden 16131 görüntü eğitim verisi sayılmıyor? 5377 kaynağın üç işlem kolu; bağımsız çekim sayısı artmadı.
- Benzerlik adayı yoksa veri temiz mi? Hayır; tarama kapsamı ve dönüşüm hassasiyeti sınırlı.
- Hastaya göre bölündü mü? Doğrulanmış hasta kimliği yok; konservatif dosya grupları kullanıldı.
- Neden tüm 479 kayıt bozuk değil? Kopya ve grup çakışması politikaları da dışlama üretir.
- ResNet-50 kesin daha iyi mi? Hayır; ana aday, küçük model referans; seçim doğrulama verisiyle.
- Hazır ağ neden yeniden eğitiliyor? Kaynak sınıflar bizim üç sınıfımız değil; son katman ve gerekirse özellikler uyarlanır.
- Neden üç kanal? Hazır ağ arayüzüne uyum için aynı gri kanal tekrarlanır; renk bilgisi eklenmez.
- Neden segmentasyon yok? Referans maskeler yok; doğrulanmamış maske bilgi kaybettirebilir.
- Yüzde skor tanı olasılığı mı? Kalibrasyon/klinik doğrulama yapılmadan öyle yorumlanmaz.
- Başarı kaç? Henüz model eğitilmedi; mevcut başarılar yazılım/veri kontrolleridir.
- Sunumda katkınız ne? Denetlenmiş veri, tekrarlanabilir karşılaştırma ve eğitilmiş modelin çalışan uygulamaya entegrasyonu hedefleniyor.

## 18. Karar değişikliği kayıt şablonu

Karar kimliği / tarih / durum / dosya-fonksiyon / mevcut ayar / hedef sorun / mekanizma / alternatif / risk / denenecek karşılaştırma / yalnız eğitim-doğrulamadan seçim yöntemi / gerçek sonuç / korunacak sınırlama.

Model, filtre, eşik veya bölünme değişirse bu kayıt ile teknik rehber, proje temeli, son işlem ve devam noktası birlikte güncellenir. Eski teslim paketleri geriye dönük değiştirilmez. Karşılaştırma yapılmadan 'iyileştirildi' değil 'aday değişiklik eklendi' denir.

## 19. Kaynak ve kod haritası

[S1] MathWorks, imresize: https://www.mathworks.com/help/matlab/ref/imresize.html
[S2] MathWorks, yerel kontrast eşitleme: https://www.mathworks.com/help/images/adaptive-histogram-equalization.html
[S3] MathWorks, filtre sınır dolguları: https://www.mathworks.com/help/images/imfilter-boundary-padding-options.html
[S4] MathWorks, imgaussfilt: https://www.mathworks.com/help/images/ref/imgaussfilt.html

Yerel uygulama gerçeği için esas dosyalar: Kaggle_UcSinif/v2_1_hazirlik/+cxr/preprocess.m, read_image.m, image_hashes.m, similarity.m, check_disk.m ve run_v2.m. Model/arayüz bölümleri güncel uygulama planıdır; henüz kodlanmış özellik diye sunulmaz. İnternet belgelerindeki davranış uygulama aşamasında kurulu MATLAB R2025b ile eşleştirilmelidir.
