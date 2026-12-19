# PneumoAI
## Ayrıntılı proje önerisi ve teknik planlama raporu

**Göğüs röntgenlerinde normal, bakteriyel ve viral pnömoni etiketlerinin derin öğrenme ile sınıflandırılması**

13 Aralık 2026 · Türkçe proposal hazırlık raporu

**Grup üyeleri:** [Ad Soyad / Öğrenci numarası]

**Ders ve kurum:** [Doldurulacak]

Bu rapor, seçilen veri setinden başlayarak önerilen sistemin ne yapacağını, neden bu yöntemlerin düşünüldüğünü ve nasıl geliştirileceğini açıklayacaktır. Metin proje önerisi çerçevesindedir; deney sonucu, uygulama sürüm geçmişi veya gerçekleşmiş çalışma anlatımı içermez.

Temel hedef, kullanıcının bir göğüs röntgeni yükleyerek üç sınıflı model tahminini, sınıf skorlarını ve anlaşılabilir bir sonuç özetini görebileceği MATLAB masaüstü uygulamasıdır. Araştırma sorusu, görüntü ön işlemenin ve ağ derinliğinin bu sınıflandırma görevine etkisi olacaktır.

**Okuma anahtarı**

- **Ana kapsam:** Projenin teslim edilebilmesi için yapılması planlanan işler.
- **Koşullu ek deney:** Zaman, veri ve hesaplama bütçesi uygun olursa değerlendirilecek işler.
- **Başlangıç ayarı:** Önceden optimum olduğu iddia edilmeyen, kontrollü deney için seçilen parametre.
- **Kabul koşulu:** Bir aşamadan sonraki aşamaya geçmek için aranacak doğrulanabilir çıktı.

Bu belge uzun biçimli teknik planlama raporudur. Dersin istediği IEEE (Institute of Electrical and Electronics Engineers; Elektrik ve Elektronik Mühendisleri Enstitüsü) konferans şablonundaki proposal, buradaki içeriğin uygun bölümlerinden hazırlanacaktır. Uzun raporun kendisi resmî IEEE şablonu değildir. Grup üyeleri ve dersin sayfa sınırı nihai teslimde ayrıca tamamlanacaktır [8].

---
# 1. Problem, amaç ve beklenen katkı

## 1.1. Hangi problemi ele alacağız?

Seçilen göğüs röntgeninin veri setindeki **Normal, Bacterial ve Viral** etiketlerinden hangisine daha çok benzediğini tahmin eden bir model geliştireceğiz. Türkçe arayüz karşılıkları Normal, Bakteriyel pnömoni ve Viral pnömoni olacaktır. Bu görev görüntü düzeyinde sınıflandırmadır; hastalıklı bölgeyi piksel piksel belirlemek veya bir lezyona kutu çizmek temel görev olmayacaktır.

Bakteriyel ve viral örneklerin görüntü özellikleri örtüşebileceği için kusursuz ayrım varsayılmayacaktır. Araştırma, kaynak etiketlerin görüntülerden ne ölçüde öğrenilebildiğini ölçmeye odaklanacaktır. Sonuç metninde kesin etken tespiti, tedavi veya antibiyotik önerisi üretilmeyecektir.

## 1.2. Ölçülebilir hedefler

- Aynı veri bölünmesini kullanarak iki ağ mimarisi ve üç ön işleme yaklaşımını karşılaştıracağız.
- Üç sınıfın her biri için başarıyı ayrı ölçecek; yalnız genel doğruluğa dayanmayacağız.
- Eğitim ve tek görüntü tahmininde aynı dönüşümleri kullanacağız.
- Model, etiket sırası, ön işleme ayarları ve deney kayıtlarını birlikte saklayacağız.
- Görüntü yükleme, sonuç gösterimi ve rapor dışa aktarımını bir masaüstü uygulamasında birleştireceğiz.

## 1.3. Araştırma soruları ve hipotezler

**Soru A:** Yerel kontrast düzenleme, temel ön işlemeye göre doğrulama başarısını artıracak mı? Beklenti, düşük kontrastlı ayrıntıların görünürlüğünün değişmesi yönündedir; başarı artışı deneyle sınanacaktır.

**Soru B:** Kontrast düzenlemeden sonra hafif yumuşatma yararlı olacak mı? Gürültü azalması ile ince ayrıntı kaybı arasında bir denge aranacaktır.

**Soru C:** Daha derin ağın ek kapasitesi, daha küçük ağın hesap maliyetine göre anlamlı katkı sağlayacak mı? Büyük ağın daha iyi sonuç vermesi zorunlu kabul edilmeyecektir.

Katkı iddiamız yeni bir tıbbi tanı yöntemi icat etmek olmayacaktır. Aynı veri protokolünde gerekçeli karşılaştırma, izlenebilir deney tasarımı ve çalışan uygulama birleştirilecektir. Başarı yüzdesi ölçüm yapılmadan taahhüt edilmeyecektir.

---
# 2. Veri seti seçimi ve etiketlerin oluşturulması

## 2.1. Kaynak ve kullanım alanı

Kaggle üzerindeki **Chest X-Ray Images (Pneumonia)** veri seti seçilmiştir [1]. Kaynak bağlantısı raporda, uygulama bilgi ekranında ve deney kayıtlarında yer alacaktır. Veri kökenini açıklamak için ilgili Mendeley veri kaydı da kaynak olarak gösterilecektir [2]. Pediatrik görüntülerle geliştirilecek sistemin yetişkinler ve başka merkezler için geçerli olduğu varsayılmayacaktır.

İndirilen arşivin sürümü, indirme tarihi, klasör yapısı ve kullanım koşulları kaydedilecektir. Kaynakta yazan görüntü sayısı ile yerelde bulunan okunabilir görüntü sayısı ayrı tutulacaktır. Kullanılacak kesin sınıf sayıları veri denetiminden sonra belirlenecektir; proposal içinde işlenmiş veri sayısı uydurulmayacaktır.

## 2.2. İki klasörden üç sınıf nasıl elde edilecek?

| Kaynak bilgi | Hedef etiket | Kontrol |
| --- | --- | --- |
| NORMAL klasöründeki görüntü | Normal | Dosya okunabilirliği ve klasör üyeliği |
| PNEUMONIA içinde bakteriyel alt türü belirten dosya adı | Bacterial | Özgün adın tutarlı ayrıştırılması |
| PNEUMONIA içinde viral alt türü belirten dosya adı | Viral | Özgün adın tutarlı ayrıştırılması |
| Alt türü eksik, çelişkili veya belirsiz kayıt | İnceleme / dışlama adayı | Yeni etiket uydurulmaması |

Etiket çıkarımı görsel yoruma dayanmayacaktır. Dosya adlarını değiştirmeden önce özgün adlar ve etiket kaynağı korunacaktır. Bir röntgeni yalnız görünümüne bakarak yeniden bakteriyel veya viral etiketlemeyeceğiz. Kaynak etiketlerini bağımsız uzman değerlendirmesi yapmışız gibi sunmayacağız.

## 2.3. Uygunluk ve erişim kontrolü

Kaggle’ın önerilen kaynaklar arasında bulunması, her Kaggle veri setinin ders için izinli olduğu anlamına gelmeyecektir. Seçilen veri setinin adı ve eşdeğer kaynak sürümleri öğretim elemanının yasaklı listesiyle karşılaştırılacak; bu uygunluk ayrıca belgelenecektir. Erişim veya kullanım hakkı belirsizliği çözülmeden nihai veri seçimi onaylanmış sayılmayacaktır.

**Çıktı:** Kaynak kartı, veri sözlüğü, etiket eşleme tablosu ve ham dosya envanteri. **Kabul koşulu:** Her kabul edilen kaydın tek bir geçerli etiketi ve izlenebilir kaynak yolu bulunacaktır.

---
# 3. Veri denetimi, tekrarlar ve kalite kontrolü

## 3.1. Neyi denetleyeceğiz, neden?

Modelin aynı görüntüyü farklı adlarla eğitim ve testte görmesi başarıyı yapay biçimde yükseltebilir. Bozuk veya yanlış etiketli kayıtlar da sonuçların yorumunu zorlaştırabilir. Bu nedenle modelden önce kayıt düzeyinde denetim yapılacaktır.

| Denetim | Nasıl uygulanacak? | Karar |
| --- | --- | --- |
| Okunabilirlik | Dosya açma, kanal ve boyut kontrolü | Bozuk kayıt gerekçesiyle işaretlenecek |
| Piksel kopyası | Açılmış görüntünün boyutu, veri türü ve piksel içeriğinden özet | Aynı içerik grupları belirlenecek |
| Etiket çatışması | Aynı içerikte farklı etiket arama | Çatışma açık incelemeye ayrılacak |
| Yakın benzerlik | Algısal benzerlik taraması ve seçilmiş çiftlerde ayrıntılı kontrol | Otomatik kesin kopya sayılmayacak |
| Kalite | Boyut, dinamik aralık, karanlık/parlak alan ve bulanıklık göstergeleri | Önce uyarı üretilecek |

SHA-256 (Secure Hash Algorithm 256-bit; 256 bit güvenli özet algoritması), piksel içeriği kimliği için kullanılabilecek araçtır. Dosyanın sıkıştırma veya tarih bilgisinin değişmesi ile görüntü piksellerinin değişmesi ayrı ele alınacaktır. Aynı özetin klinik hasta kimliğini gösterdiği iddia edilmeyecektir.

## 3.2. Yakın benzerlik neden farklı bir problemdir?

Yeniden sıkıştırılmış, döndürülmüş veya kırpılmış aynı görüntü birebir piksel eşitliğini kaybedebilir. dHash (difference hash; komşu yoğunluk farklarına dayanan algısal özet) ve pHash (perceptual hash; algısal özet) gibi yöntemler aday taramasında değerlendirilecektir. SSIM (Structural Similarity Index; yapısal benzerlik indeksi) veya NCC (Normalized Cross-Correlation; normalize çapraz korelasyon) ile adaylar daha ayrıntılı incelenebilecektir.

Benzer görünüm aynı hastayı veya aynı çekimi kanıtlamayacaktır. Farklı hastaların röntgenleri de benzer olabilir. Eşikler doğrulanmış klinik eşikler gibi sunulmayacak; otomatik dışlama yalnız güvenilir kurallara dayanacaktır. Küçük dönüşümlerle duyarlılık kontrolü yapılacaktır.

**Kalite bayrağı hastalık etiketi değildir.** Düşük kontrastlı her görüntünün silinmesi belirli hasta gruplarını azaltabilir. Dışlama kuralları model başarısına bakılarak test kümesine göre ayarlanmayacaktır.

**Çıktı:** Kabul/dışlama gerekçeleri, tekrar grupları, kalite bayrakları ve inceleme listesi. Ham dosyalar korunacaktır; denetim fiziksel silme anlamına gelmeyecektir.

---
# 4. Eğitim, doğrulama ve test ayrımı

## 4.1. Üç kümenin görevleri

**Eğitim**, ağ ağırlıklarının öğrenileceği veridir. **Doğrulama**, adayların ve eğitim sırasında saklanacak modelin seçileceği veridir. **Test**, seçimi sabitlenmiş modelin son değerlendirmesi için kullanılacaktır. Test sonucuna bakarak ön işleme veya mimari seçimini değiştirmeyeceğiz.

Orijinal test üyeliği korunacaktır. Kaynağın eğitim ve küçük doğrulama klasörleri geliştirme havuzu olarak ele alınacak; bu havuzun yaklaşık %20’si doğrulama için ayrılacaktır. Kalan yaklaşık %80’i eğitimde kullanılacaktır. Bu oran bütün veri setinin %80/%20 eğitim/test olarak yeniden bölüneceği anlamına gelmeyecektir.

## 4.2. Stratified ve grouped ayrım birlikte nasıl uygulanacak?

Stratified (sınıf oranlarını koruyan) ayrım üç sınıfın her kümede temsilini hedefleyecektir. Grouped (grupları ayırmayan) ayrım ise aynı dosya/hasta adayı grubunun eğitim ile doğrulama arasında dağılmasını önlemeye çalışacaktır. Önce gruplar oluşturulacak, sonra sınıf dağılımı hedeflenerek gruplar atanacaktır. Gruplar bölünmeyeceği için doğrulama oranı tam %20 olmayabilir; gerçek oran raporlanacaktır.

Hasta kimlikleri doğrulanamıyorsa dosya adından çıkarılan sayılar yalnız ihtiyatlı grup anahtarı olarak kullanılacaktır. Tesadüfen aynı sayıdaki farklı hastalar birleştirilebilir; bunun veri kaybı ve yanlılık riski açıklanacaktır. “Hasta bağımsızlığı kanıtlandı” ifadesi kullanılmayacaktır.

## 4.3. Tekrarlar ve test üyeliği

Eğitim–test arasında kesin piksel kopyası görülürse test üyeliği korunarak geliştirme tarafındaki karşılıkların dışlanması değerlendirilecektir. Test içindeki kesin kopyalar özgün test raporunda görünür kalacak; ek olarak tekilleştirilmiş alt küme sonucu verilebilecektir. Çatışmalı etiketler sessizce düzeltilmeyecektir.

Rastgelelik için seed (rastgele sayı başlangıç değeri) 42 başlangıç tercihi olacaktır. Bölünme listesi dosyaya kaydedilip bütün deneylerde aynı liste kullanılacaktır. Seed tek başına farklı cihazlarda bit düzeyinde aynı eğitim sonucu garantilemeyecektir.

**Kabul koşulu:** Geçerli üç sınıf her gerekli kümede bulunacak; ayrılması gereken gruplar çakışmayacak; eğitimde test örneği bulunmayacak; adaylar aynı kabul listelerini kullanacaktır.

---
# 5. Görüntü işleme zinciri ve veri türleri

## 5.1. Önerilen işlem sırası

Dosyayı oku → geçerlilik kontrolü → gri ton → yoğunluk ölçekleme → oran koruyan yeniden boyutlandırma → seçilen kontrast/yumuşatma kolu → kareye tamamlama → kayıpsız çıktı → ağın beklediği giriş ölçeği.

Bu sıra tek görüntü tahmininde de aynen kullanılacaktır. Uygulama ile eğitim için farklı ön işleme kodları yazmak yerine ortak bir fonksiyon kullanılacaktır. Aksi hâlde eğitimde gördüğü dağılımdan farklı bir görüntüyle karşılaşan modelin sonucu değişebilir.

## 5.2. Gri ton neden kullanılacak?

Göğüs röntgenindeki temel bilgi yoğunluk farklarıdır. RGB (Red, Green, Blue; kırmızı, yeşil, mavi) olarak saklanan bir görüntü gri tona dönüştürülecektir. Zaten tek kanallı görüntüde yeni renk bilgisi üretilmeyecektir. Renkli işaret veya yazıların anatomik bilgi olduğu varsayılmayacaktır.

Ağ üç kanallı giriş beklerse aynı gri görüntü üç kanala kopyalanacaktır. Bu işlem gerçek renk üretmeyecek; hazır ağ arayüzüne uyum sağlayacaktır. Tek kanallı ilk katman dönüşümü bir alternatiftir, ancak karşılaştırmanın kapsamını büyütmemek için başlangıçta kullanılmayacaktır.

## 5.3. Normalizasyon hangi anlama gelecek?

8 bit işaretsiz tamsayı görüntüde I_norm = I / 255; 16 bitte I_norm = I / 65535 kullanılacaktır. I piksel yoğunluğunu, I_norm ölçeklenmiş değeri gösterecektir. Hesaplar 32 bit kayan noktalı single veri türünde yürütülebilecektir. Görüntü başına en küçük değeri 0, en büyüğü 1 yapacak ayrı min–max germe başlangıç akışına eklenmeyecektir; bu işlem düşük kontrastlı görüntünün görünümünü ayrıca değiştirebilir.

Ön işleme aralığı ile hazır ağın beklediği giriş aralığı karıştırılmayacaktır. Seçilen ağın giriş normalizasyonu incelenecek; gerekiyorsa [0,1] görüntü 255 ile çarpılıp [0,255] aralığına taşınacaktır. Ağın kendi ortalama çıkarma işlemi ikinci kez uygulanmayacaktır [6].

**Kontrol:** Aynı kaynak, toplu üretim ve uygulamadaki ortak fonksiyondan geçirildiğinde eşdeğer ağ girdisi üretmelidir. NaN (Not a Number; geçersiz sayısal değer), sonsuz değer, beklenmeyen kanal ve aralık açık hatayla yakalanacaktır.

---
# 6. Boyutlandırma ve üç ayrı padding kavramı

## 6.1. Neden 224×224 piksel?

Bu hedef, seçilecek ResNet ağlarıyla ortak girdi oluşturmak ve hesaplama maliyetini sınırlamak için başlangıç tercihi olacaktır. 224 piksel tıbbi olarak optimum çözünürlük kabul edilmeyecektir. Küçültme ince ayrıntıyı kaybettirebilir; daha yüksek çözünürlük ancak ayrı ve kaynak gerektiren bir deney olarak değerlendirilecektir.

H görüntü yüksekliği, W genişliği ve S=224 hedef olmak üzere s=S/max(H,W) ölçeği kullanılacaktır. Yeni boyutlar round(sH) ve round(sW) olacaktır. Yuvarlama nedeniyle çok küçük oran farkları mümkün olacaktır. Bilinear (iki eksende doğrusal) enterpolasyon ve küçültmede antialiasing (örnekleme kaynaklı yalancı örüntüleri azaltma) kullanılacaktır.

Örneğin 1000×1500 piksellik bir görüntü yaklaşık 149×224 olacaktır. Kareye tamamlamak için 75 satır gerekecek; 37 satır üste, 38 satır alta eklenecektir. Bu sayı yalnız yöntemi anlatan örnektir, deney sonucu değildir.

## 6.2. Kareye zero padding

Zero padding (sıfır dolgu), filtrelenmiş görüntünün 224×224 siyah bir zeminin ortasına yerleştirilmesi olacaktır. Amaç kırpma yapmadan alanı ve en-boy oranını korumaktır. Doğrudan kareye esnetme anatomi oranlarını değiştirir; merkez kırpma çevredeki anatomiyi dışarı atabilir. Yansıtmalı dolgu ise kenar dokusunu yapay olarak çoğaltabilir.

Siyah bantlar da yan ipucu oluşturabilir. Dolgu oranı = 1 − (yeni yükseklik × yeni genişlik) / S² olarak kaydedilecektir. Sınıflar arasında sistematik boyut/dolgu farkları aranacak; modelin anatomiden ziyade sınırları kullanma riski tartışılacaktır.

## 6.3. Filtre sınırı ve ağ katmanı dolgusu

Gauss filtresinin replicate padding (kenar pikselini tekrarlama) seçeneği, filtre komşuluğu görüntü dışına taştığında kullanılacaktır. Görüntüye kare bant eklemek değildir. Sıfır komşu varsayımının oluşturabileceği koyu sınırı azaltmak için seçilecektir; yansıtmalı sınır da bir alternatiftir.

Ağın kendi evrişim katmanlarındaki padding ise özellik haritalarının boyutu ve sınır hesabıyla ilgilidir. Bu katman ayarları hazır mimarinin parçası olarak incelenecek, görüntüyü kareye tamamlama seçimiyle aynı işlem sayılmayacaktır.

**Kabul koşulu:** Çıktı boyutu ve dolgu konumu doğru olacak, kaynak içerik kırpılmayacak, dönüşüm kaydı yeniden üretilebilir olacaktır.

---
# 7. Üç ön işleme kolunun mekanizması

## 7.1. Baseline: temel karşılaştırma

Baseline (temel referans), gri ton, ölçekleme, yeniden boyutlandırma ve kareye tamamlama içerecektir. Ek kontrast veya yumuşatma uygulanmayacaktır. “Hiç işlenmemiş ham görüntü” anlamına gelmeyecektir. Diğer kolların ek katkısı bu referans üzerinden ölçülecektir.

## 7.2. CLAHE: yerel kontrast düzenleme

CLAHE (Contrast-Limited Adaptive Histogram Equalization; kontrastı sınırlı uyarlamalı histogram eşitleme), yerel yoğunluk dağılımlarına göre dönüşüm üreten doğrusal olmayan bir yöntemdir. Başlangıçta 8×8 bölge, ClipLimit=0.01 ve uniform hedef dağılımı planlanacaktır [4]. Bölge sayısı 8 piksellik filtre anlamına gelmeyecektir.

Amaç, yerel kontrastın sınıflandırmaya katkısını sınamak olacaktır. Bu işlem kayıp anatomik bilgi üretmeyecek; gürültü, kenar ve yazıları da güçlendirebilecektir. Global histogram eşitleme daha basit bir alternatiftir ancak tüm görüntüye tek dönüşüm uygular. Seçilen ayarlar üstünlüğü kanıtlanmış değerler olarak sunulmayacaktır. Aşırı küçük geçersiz görüntüler sessizce zorlanmak yerine denetimde ele alınacaktır.

## 7.3. CLAHE ardından Gaussian

Gaussian (Gauss) yumuşatma, yakın pikselleri ağırlıklı ortalamayla birleştiren doğrusal alçak geçiren filtredir. G(x,y) ∝ exp[−(x²+y²)/(2σ²)] çekirdeği kullanılacaktır; x ve y merkezden piksel uzaklığı, σ yayılım parametresidir. Çekirdek ağırlıkları toplamı 1 olacak şekilde ölçeklenecektir.

σ=0.5 yeniden boyutlandırılmış görüntü pikseli ve 3×3 çekirdek başlangıç tercihidir. MATLAB varsayılan boyut bağıntısı 2×ceil(2σ)+1 bu değerde 3 verir [5]. Gürültünün gerçekten Gauss dağılımına sahip olduğu ileri sürülmeyecektir. Amaç kontrast düzenlemenin güçlendirebileceği küçük dalgalanmaları hafifçe bastırmayı denemektir; ince ayrıntı kaybı risk olacaktır.

Median (ortanca) filtre dürtü gürültüsü için, bilateral (iki taraflı) filtre ise kenar koruyan yumuşatma için alternatiftir. Başlangıç kapsamını sınırlamak için ana karşılaştırmaya eklenmeyecektir. Bu üç kol, Gauss filtresinin tek başına katkısını ölçmeyecektir; böyle bir iddia için ayrıca Gaussian-only deneyi gerekir.

**Sıra gerekçesi:** Filtreler kare dolgu öncesinde uygulanacak; siyah bantların yerel yoğunluk hesabını etkilemesi azaltılacaktır. Görsel olarak daha güzel sonuç, daha iyi model başarısı sayılmayacaktır.

---
# 8. Dosya üretimi, kalite ve veri bütünlüğü

## 8.1. Ön işlenmiş çıktılar nasıl saklanacak?

PNG (Portable Network Graphics; kayıpsız sıkıştırmalı görüntü biçimi) içinde 16 bit yoğunluk değerleri kullanılacaktır. Amaç, ön işlemde oluşan ara yoğunlukları 8 bite göre daha ince bir adımla saklamak olacaktır. Başlangıç kaynağı düşük bit derinlikliyse 16 bit saklama yeni tıbbi ayrıntı kazandırmayacaktır.

I_norm ∈ [0,1] için q=round(65535×I_norm) ve geri okumada I_hat=q/65535 kullanılacaktır. İdeal yuvarlama hatasının üst sınırı yaklaşık 0.5/65535 olacaktır; kayan nokta etkisi için test toleransı açıkça belirtilecektir. Yazılan dosya geri okunup değer, boyut ve veri türü kontrol edilecektir. Kayıpsız PNG, önceki yeniden boyutlandırmanın kayıplarını geri getirmez.

## 8.2. Neden tek veri havuzu?

Üç yöntem için üç görüntü dosyası üretilmesi bağımsız hasta veya çekim sayısını üç katına çıkarmayacaktır. Aynı kaynağın bütün sürümleri aynı bölünmede kalacaktır. Her yazılım paketine büyük veri kopyaları koymak yerine ortak veri kökü ve manifest (satır bazlı veri kayıt listesi) kullanılacaktır.

Önerilen alanlar: özgün yol, kaynak etiketi, hedef sınıf, grup anahtarı, piksel özeti, kabul durumu, dışlama nedeni, bölünme, kaynak boyutu, ölçek, dolgu miktarı ve yöntem çıktısının yolu olacaktır. Bu kayıt her sonucun hangi kaynaktan üretildiğini izlemeyi sağlayacaktır.

## 8.3. Disk ve hata yönetimi

Üretimden önce örnek dosyalardan yaklaşık alan ihtiyacı hesaplanacak; mevcut boş alanla karşılaştırılacaktır. Sıkıştırma oranı görüntüye göre değişeceği için sabit bir toplam boyut garantisi verilmeyecektir. Yazma hatasında işlem başarılı olarak işaretlenmeyecek; tamamlanmış ve eksik kayıtlar ayrılacaktır. Kaynak dosyaların üzerine yazılmayacaktır.

**Kabul koşulu:** Kabul edilen her kaynak için beklenen yöntem çıktıları mevcut ve okunabilir olacak; dosya yolları doğrulanacak; giriş–çıkış eşlemesi ve bölünme korunacaktır. Bozuk üretim, model eğitimine taşınmayacaktır.

---
# 9. Segmentasyon ve özellik çıkarımı kararı

## 9.1. Segmentasyon neden zorunlu olmayacak?

Segmentasyon, görüntünün her pikseline bölge etiketi atama problemidir. Veri setinin üç sınıflı görüntü etiketleri, akciğer sınırlarını veya hastalıklı alan maskelerini sağlamayacaktır. Güvenilir hedef maskeler olmadan bir segmentasyon modelini doğru eğittiğimizi veya sınırlarını doğruladığımızı söylemek mümkün olmayacaktır.

Ana akış, tüm görüntüyü kullanacaktır. Böylece ayrı maske verisi, farklı merkez uyumu ve hatalı maskenin anatomiyi kesmesi gibi ek problemler temel teslimi engellemeyecektir. Bunun bedeli, ağın akciğer dışındaki yazı ve kenarlardan etkilenme riskidir. Bu risk açıklama haritaları ve yanlış sınıflandırma incelemesiyle araştırılacaktır.

## 9.2. Hangi koşulda segmentasyon eklenebilir?

Uygun lisanslı, güvenilir akciğer maskeleri ve yeterli zaman bulunursa akciğer bölgesiyle ayrı bir deney düşünülebilecektir. Maskeli ve maskesiz girişler aynı bölünmede karşılaştırılacaktır. Maske başarısı için Dice benzerliği veya IoU (Intersection over Union; kesişimin birleşime oranı) ancak gerçek hedef maskeler varsa raporlanacaktır. Segmentasyon opsiyonu ana deneyden önce zorunlu koşul hâline getirilmeyecektir.

## 9.3. Özellikleri kim çıkaracak?

CNN (Convolutional Neural Network; evrişimli sinir ağı), katmanlar boyunca kenar, doku ve daha bileşik örüntüleri görev kaybına göre öğrenecektir. Öğrenilen her özelliğin belirli bir radyolojik bulguya denk geldiği varsayılmayacaktır. Global pooling (uzaysal toplulaştırma) ile üretilen özellikler sınıf skorlarına dönüştürülecektir.

HOG (Histogram of Oriented Gradients; yönlü gradyan histogramı) veya LBP (Local Binary Patterns; yerel ikili örüntüler) ile SVM (Support Vector Machine; destek vektör makinesi) bir klasik karşılaştırma olabilir. Ancak ayrı özellik tasarımı ve parametre araması gerektireceği için ana teslimin zorunlu parçası olmayacaktır. Başlangıç çalışması iki derin öğrenme mimarisine odaklanacaktır.

**Savunulabilir ifade:** “Özellik çıkarımını atlamayacağız; özellikleri evrişimli ağ içinde öğreneceğiz. Segmentasyonu ise maske gereksinimi nedeniyle koşullu ek çalışma olarak tutacağız.”

---
# 10. Derin öğrenme ve ResNet seçimi

## 10.1. ResNet mekanizması

ResNet (Residual Network; artık bağlantılı ağ), bir blokta öğrenilen F(x) dönüşümünü giriş x ile birleştiren bağlantılar kullanır. Basit gösterim y=F(x)+x olacaktır; boyutlar değişirse uygun izdüşüm gerekebilir. Artık bağlantılar derin ağların optimizasyonunu desteklemek için tasarlanmıştır [3]. Bu mekanizma küçük veri setinde aşırı öğrenmeyi kendiliğinden engellemeyecektir.

## 10.2. Neden hem ResNet-18 hem ResNet-50?

| Aday | Projedeki rol | Beklenen avantaj | İncelenecek risk |
| --- | --- | --- | --- |
| ResNet-18 | Daha hafif referans | Daha düşük hesaplama yüküyle uygulanabilir başlangıç | Bazı örüntülerde kapasite sınırlılığı |
| ResNet-50 | Ana geliştirme adayı | Daha yüksek temsil kapasitesi | Daha fazla kaynak ihtiyacı ve aşırı öğrenme |

18 ve 50 yazılım sürüm numarası değil ağ derinliğine ilişkin mimari adlandırmadır. Daha büyük ağın mutlaka daha başarılı olacağı söylenmeyecektir. Bu iki aday aynı veri listesi, ön işleme kolu ve eğitim bütçesiyle karşılaştırılacaktır. ResNet-50 öncelikli aday olsa da nihai kazanan önceden belirlenmeyecektir.

## 10.3. Transfer öğrenme nasıl uygulanacak?

ImageNet üzerinde önceden eğitilmiş ağırlıklar başlangıç noktası olacaktır. Son sınıflandırma bölümü üç sınıf üretecek şekilde uyarlanacak; sınıf sırası Normal, Bacterial, Viral olarak sabit tutulacaktır. MATLAB imagePretrainedNetwork arayüzü hazır ağırlıkları yüklemek ve sınıf sayısını uyarlamak için değerlendirilecektir [6]. Eksik ağırlık durumunda sessizce rastgele başlangıç yapılmayacaktır.

Önce küçük bir eğitim/doğrulama denemesiyle giriş boyutu, kayıp fonksiyonu, cihaz ve model kaydı denetlenecektir. Bu deneme başarı iddiası üretmek için kullanılmayacaktır. Ana protokolde tüm öğrenilebilir ağırlıklar düşük öğrenme oranıyla ince ayarlanacaktır. Yalnız son katmanı eğitmek daha ucuz bir alternatiftir; ayrı bir deney olarak gerekirse değerlendirilecek, gerçekleşmeden raporlanmayacaktır.

**Sınır:** Doğal görüntülerden öğrenilen özelliklerin röntgene aktarımı yararlı olabilir; veri kaynağı değişimi nedeniyle katkısı bu görevde ölçülmelidir. Hazır ağ zaten pnömoni tanıyormuş gibi sunulmayacaktır.

---
# 11. Eğitim protokolü ve ayarların gerekçesi

| Ayar | Başlangıç seçimi | Gerekçe ve doğrulama |
| --- | --- | --- |
| Eğitim bütçesi | Aday başına 10 epoch | Epoch verinin bir geçişidir; öğrenme eğrileriyle yetersizlik araştırılacak |
| Mini-batch | 8 görüntü | Bellek yükünü sınırlama; cihazda uygunluk ölçülecek |
| Öğrenme oranı | 0.0001 | Önceden öğrenilmiş ağırlıkları aşırı değiştirmeden ince ayarlama başlangıcı |
| İyileştirici | Adam | Uyarlamalı adımlarla başlangıç optimizasyonu; üstünlük iddiası yok |
| Kayıp | Sınıf ağırlıklı çapraz entropi | Az örnekli sınıfların kayba katkısını artırma |
| Doğrulama | Yaklaşık her epoch sonunda | Model seçimi ve aşırı öğrenme izlemesi |
| Saklanacak model | En iyi doğrulama makro F1 | Son epoch otomatik kazanan sayılmayacak |
| Rastgelelik | Başlangıç seed değeri 42 | Bölünme ve deney tekrarı kaydı |

Adam (Adaptive Moment Estimation; uyarlamalı moment kestirimi), gradyanların birinci ve ikinci moment tahminlerini kullanarak güncelleme adımlarını düzenleyecektir. Varsayılan ek ayarlar ve MATLAB sürümü kayıt altına alınacaktır; belgelenmemiş bir parametre en iyi ayar gibi sunulmayacaktır.

## 11.1. Sınıf ağırlığı ve kayıp

K=3 sınıf, N eğitim örneği ve n_c ilgili sınıfın eğitim örneği sayısı olmak üzere w_c=N/(K×n_c) kullanılacaktır. Doğru sınıf c için örnek kaybı −w_c×log(p_c) biçiminde olacaktır. p_c modelin ilgili sınıfa verdiği skordur. Az örnekli sınıf daha büyük ağırlık alacaktır. Ağırlıklar doğrulama veya test sayılarından hesaplanmayacaktır.

Bu yöntem dengesizliği tamamen çözmez; gürültülü azınlık etiketlerini de daha etkili hâle getirebilir. Başlangıçta ayrıca aşırı örnekleme eklenmeyecek; birden fazla dengeleme müdahalesiyle etki karıştırılmayacaktır.

## 11.2. Eğitim eğrileri ne gösterecek?

Eğitim kaybının azalması ve doğrulama başarısının kötüleşmesi aşırı öğrenme şüphesi oluşturacaktır. İki tarafta da zayıf sonuç yetersiz öğrenme, girdi hatası veya zor görevle ilişkili olabilir; tek başına nedeni kanıtlamayacaktır. Test açılmadan önce gerekirse eğitim bütçesi için sınırlı revizyon yapılacak ve karşılaştırılabilir adaylara eşit uygulanacaktır. Her değişiklik yeni deney olarak kaydedilecektir.

---
# 12. Veri artırma ve altı adaylı deney tasarımı

## 12.1. Veri artırma ne sağlayacak?

Augmentation (veri artırma), eğitim sırasında mevcut görüntüye küçük rastgele geometrik değişimler uygulamak olacaktır. Yeni hasta üretmeyecek; modelin küçük konum değişimlerine duyarlılığını azaltmayı hedefleyecektir. Başlangıçta ±5 derece döndürme ile yatay ve dikey ±4 piksel kaydırma planlanacaktır.

Dikey çevirme veya büyük döndürmeler anatomik yönü bozabileceği için kullanılmayacaktır. Yatay çevirme de anatomik taraf ve işaretler nedeniyle temel akışa alınmayacaktır. Dönüşümlerin kenar kırpması veya dolgu üretmesi incelenecektir. Etiketin küçük dönüşüm altında korunacağı varsayımı örnek görüntüler üzerinden kontrol edilecektir.

Doğrulama, test ve kullanıcı tahmininde rastgele artırma kullanılmayacaktır. Artırılmış görüntüler önceden bütün veri üzerinde üretilip sonradan bölünmeyecektir; böyle bir sıra aynı kaynağın benzer sürümlerini farklı kümelere taşıyabilir.

## 12.2. Deney matrisi

| Aday | Mimari | Ön işleme |
| --- | --- | --- |
| A1 | ResNet-18 | Temel işlem |
| A2 | ResNet-18 | Yerel kontrast düzenleme |
| A3 | ResNet-18 | Yerel kontrast + Gauss yumuşatma |
| A4 | ResNet-50 | Temel işlem |
| A5 | ResNet-50 | Yerel kontrast düzenleme |
| A6 | ResNet-50 | Yerel kontrast + Gauss yumuşatma |

Kontrol edilen değişkenler veri listeleri, sınıf sırası, giriş boyutu, eğitim bütçesi, sınıf ağırlığı kuralı ve değerlendirme kodu olacaktır. Aynı epoch sayısı iki mimarinin aynı sürede eğitileceği anlamına gelmeyecektir; süre ayrı kaydedilecektir.

İlk karşılaştırma tek sabit rastgele başlangıçla yürütülebilecektir. Sonuçlar yakınsa ve kaynak uygunsa yalnız doğrulama üzerinde birden fazla seed ile tekrarlı karşılaştırma yapılması koşullu ek deney olacaktır. Yapılmadığı durumda rastgeleliğe duyarlılık sınırlaması belirtilecektir. En iyi çıkan tek tekrar seçilip diğerleri gizlenmeyecektir.

**Kabul koşulu:** Altı adayın her biri için yapılandırma, eğitim günlüğü, doğrulama ölçümleri ve model dosyası bulunacak; başarısız aday varsa gerekçesi tabloda açıkça yer alacaktır.

---
# 13. Model seçimi ve nihai test protokolü

## 13.1. Seçim kuralı önceden tanımlanacak

Her adayda en iyi doğrulama makro F1 değerine sahip ağ saklanacaktır. Adaylar arasında en yüksek doğrulama makro F1 seçilecektir. Eşitlikte dengeli doğruluk, yine eşitlikte önceden kaydedilmiş aday sırası kullanılacaktır. Süre ve model boyutu raporlanacak; sonradan kazananı değiştiren gizli ölçüt olmayacaktır.

Seçilen modelin kimliği, ön işleme yöntemi ve seçim ölçümleri bir kilit kaydına yazılacaktır. Bundan sonra nihai test tahminleri üretilecektir. Kaynak dosya adları, klasör isimleri ve gerçek etiketler ağın piksel girdisine eklenmeyecektir.

## 13.2. Testi ne zaman kullanacağız?

Model ve seçim kuralı sabitlenince, yalnız seçilen model için özgün test raporu oluşturulacaktır. Testte başarısız sınıflar görüldüğünde bunlar analiz edilecek; aynı testten geri bildirimle ayarlar değiştirilip aynı sonuç bağımsız test başarısı diye sunulmayacaktır.

Test daha önce araştırmacılar veya grup tarafından kullanılmışsa bu kullanım raporda açıklanacaktır. “Hiç görülmemiş test” ifadesi ancak gerçekten doğruysa kullanılacaktır. Böyle bir kullanım varsa dış bağımsız veriyle doğrulama ihtiyacı ayrıca belirtilecektir.

## 13.3. Hata analizi

Karışıklık matrisi üzerinden hangi sınıfların karıştığı incelenecektir. Yanlış tahmin örnekleri seçim kuralı açıklanarak gösterilecek; yalnız başarılı örnekler seçilmeyecektir. Karanlık, bulanık, büyük dolgu oranlı veya yazı içeren görüntülerde hata dağılımı araştırılacaktır. Böyle bir ilişki nedensel açıklama olarak sunulmayacaktır.

Kesin kopyalar için ek tekilleştirilmiş test sonucu aynı tahminlerden türetilebilecektir. Bu alt küme yeni bağımsız veri değildir. Hasta kimliği bilinmediği için örnekler arası bağımsızlık varsayımının sınırlı olduğu açıkça yazılacaktır.

**Başarısız sonuç da raporlanacaktır.** Modelin üç sınıfta yeterli ayrım yapamaması durumunda veri ve yöntem sınırlamaları açıklanacak; sonucu iyi göstermek için sınıf silinmeyecek veya görev sessizce ikili sınıflandırmaya çevrilmeyecektir.

---
# 14. Başarı ölçütleri: neyi nasıl okuyacağız?

Bir sınıf c için TP (True Positive; doğru pozitif), FP (False Positive; yanlış pozitif) ve FN (False Negative; yanlış negatif), o sınıfı diğer iki sınıfa karşı ele alarak hesaplanacaktır.

| Ölçüt | Tanım | Projede anlamı |
| --- | --- | --- |
| Kesinlik | TP / (TP + FP) | Bu sınıf denilenlerin ne kadarı doğru? |
| Duyarlılık | TP / (TP + FN) | Gerçekte bu sınıftakilerin ne kadarı bulundu? |
| F1 | 2×kesinlik×duyarlılık / (kesinlik+duyarlılık) | İki ölçütün dengesi |
| Makro F1 | Üç sınıfın F1 ortalaması | Sınıfları eşit ağırlıkla değerlendirme |
| Dengeli doğruluk | Üç sınıfın duyarlılık ortalaması | Sınıf boyutundan daha az etkilenme |
| Genel doğruluk | Doğru tahmin / toplam örnek | Toplam başarının tamamlayıcı özeti |

Karışıklık matrisinin satırları gerçek, sütunları tahmin edilen sınıf olacaktır. Sıra her raporda Normal, Bacterial, Viral olarak sabit tutulacaktır. Örnek sayıları da gösterilecek; yüzde tek başına bırakılmayacaktır. Sıfıra bölme durumunda ölçütün nasıl ele alındığı belirtilecek, sınıf rapordan çıkarılmayacaktır.

**Neden yalnız doğruluk değil?** Büyük sınıfta iyi olan model, küçük sınıfta başarısız olsa da yüksek toplam doğruluk gösterebilir. Makro ortalama bu nedenle temel ölçüt olacaktır. Yüksek makro F1 de farklı hastanelere genelleme veya klinik kullanılabilirlik kanıtı olmayacaktır.

Koşullu ek analiz olarak yeniden örnekleme ile belirsizlik aralığı hesaplanabilir. Hasta grupları biliniyorsa grup düzeyinde, bilinmiyorsa görüntü düzeyindeki yaklaşımın bağımsızlık sınırlamasıyla raporlanacaktır. Aynı veriye ait dar aralık tek başına dış geçerlilik göstermeyecektir.

**Raporlanacak ek ölçüler:** Eğitim süresi, model dosyası boyutu ve tek görüntü işlem süresi. Süre ölçümünde cihaz, ilk çalıştırma maliyeti ve tekrar sayısı açıklanacaktır. Önceden kesin saniye veya başarı hedefi vaat edilmeyecektir.

---
# 15. MATLAB masaüstü uygulamasının planı

## 15.1. Kullanıcı akışı

Uygulama aç → kayıtlı model paketini seç/yükle → görüntü seç → dosyayı ve biçimi doğrula → aynı ön işlemeyi uygula → üç sınıf skorunu hesapla → sonucu ve açıklamayı göster → kullanıcı isterse raporu dışa aktar.

Model eğitimi uygulamanın her açılışında yapılmayacaktır. Eğitilmiş modelin ağırlıkları, sınıf sırası ve ön işleme ayarları birlikte yüklenecektir. Farklı model için yanlış filtrenin uygulanmasını önlemek amacıyla yöntem kullanıcı tarafından gelişigüzel değiştirilmeyecektir.

## 15.2. Ekranlar ve zorunlu özellikler

| Bileşen | Kullanıcıya sağlayacağı işlev | Kabul koşulu |
| --- | --- | --- |
| Görüntü seçimi | Desteklenen dosyayı yükleme | Bozuk/desteklenmeyen dosyada açık mesaj |
| Öncesi–sonrası görünümü | Yapılan dönüşümü anlaşılır kılma | Aynı kaynağın doğru eşleşmesi |
| Tahmin paneli | Üç sınıf ve model skorları | Etiket–skor sırasının korunması |
| Model bilgisi | Mimari ve ön işleme yöntemini görme | Gerçek yüklenen paketle eşleşme |
| Sonuç özeti | Tahmin, yöntem ve sınırlamaları dışa aktarma | Dosyanın açılabilir ve doğru olması |
| Hata durumu | Eksik model, geçersiz görüntü veya işlem hatası açıklaması | Yanlış başarı mesajı verilmemesi |

## 15.3. Skorların anlamı

Softmax çıktısı üç sınıf için toplamı yaklaşık 1 olan skorlar sağlayacaktır. En büyük skor tahmin etiketini belirleyecektir. Bu sayıların örneğin “%90 gerçek bakteriyel hastalık olasılığı” olduğu söylenmeyecektir; kalibrasyon ve klinik doğrulama ayrı konulardır.

Düşük skor veya yakın ilk iki skor için belirsizlik bildirimi koşullu özellik olabilir. Eşik rastgele seçilmeyecek; kullanılacaksa yalnız doğrulama verisiyle gerekçelendirilecektir. Belirsizlik uyarısı dördüncü hastalık sınıfı olmayacaktır. Yüksek skor, görüntünün gerçekten göğüs röntgeni olduğunu da kanıtlamayacaktır; otomatik geçersiz içerik tespiti ayrı bir doğrulama gerektirecektir.

**Kapsam:** İlk sürüm araştırma prototipi olarak dosya tabanlı görüntülerle çalışacaktır. Hastane sistemi bağlantısı ve klinik kullanım ana teslim kapsamında olmayacaktır.

---
# 16. Açıklanabilirlik ve yaratıcı ek özellikler

## 16.1. Grad-CAM ne gösterebilir?

Grad-CAM (Gradient-weighted Class Activation Mapping; gradyan ağırlıklı sınıf etkinleştirme haritası), hedef sınıf skorunun son evrişim özelliklerine duyarlılığını kullanarak kaba bir önem haritası üretir [7]. Uygun ağ katmanı üzerinden hesaplanıp görüntü üstünde yarı saydam gösterim planlanacaktır.

Bu harita akciğer segmentasyonu, kesin lezyon sınırı veya kararın nedensel kanıtı sayılmayacaktır. Haritanın köşelerde veya yazılarda yoğunlaşması yan ipucu şüphesini incelemeye yardımcı olabilir. Anatomik alanda görünmesi de kararın doğru olduğunu kanıtlamayacaktır. Hesap başarısızsa tahmin ekranı yanlış bir harita üretmek yerine açıklamayı kullanılamıyor olarak gösterecektir.

## 16.2. Ön işleme karşılaştırma görünümü

Ham görüntü ile seçilen yöntemin çıktısı yan yana gösterilecektir. Eğitimden bağımsız bir açıklama ekranında üç yöntemin görsel farkı sunulabilir. Ancak kullanıcı en güzel görünen filtreyi seçtiğinde farklı eğitim dağılımıyla tahmin üretmeyeceğiz; gerçek tahmin seçilen modelin kayıtlı yöntemini kullanacaktır.

## 16.3. Kalite kartı ve işlem günlüğü

Boyut, dolgu oranı ve yoğunluk aralığı gibi teknik bilgiler anlaşılır bir kalite kartında gösterilebilecektir. “Düşük kontrast” uyarısı “hastalık var” anlamına gelmeyecektir. Her sonuç için model kimliği, yöntem, işlem zamanı ve hata durumu kaydedilebilecektir. Kullanıcının kişisel görüntüsü varsayılan olarak başka bir servise gönderilmeyecektir.

## 16.4. Kapsam önceliği

Zorunlu teslim, çalışan görüntü yükleme ve üç sınıflı tahmin akışı olacaktır. Öncesi–sonrası ve sonuç özeti bunu destekleyecektir. Açıklama haritası ve gelişmiş belirsizlik/kalite ekranları zaman ve doğrulama bütçesine göre eklenecektir. Ek özellik, yanlış bir klinik güven algısı üretirse tasarım sadeleştirilecektir.

**Doğrulama:** Aynı görüntünün komut satırı tahmini ile arayüz tahmini aynı model ve yöntem altında uyumlu olmalıdır. Gösterilen harita, skor ve dosya adı farklı görüntülerden karışmamalıdır.

---
# 17. Yazılım, donanım ve yeniden üretilebilirlik

## 17.1. MATLAB araçları

Image Processing Toolbox (görüntü işleme araç kutusu), okuma, yeniden boyutlandırma, kontrast ve filtreleme işlevlerinde kullanılacaktır. Deep Learning Toolbox (derin öğrenme araç kutusu), hazır ağ uyarlama, eğitim ve tahmin için kullanılacaktır. GPU (Graphics Processing Unit; grafik işlem birimi) eğitimi için Parallel Computing Toolbox (paralel hesaplama araç kutusu) ve uyumlu cihaz/sürücü koşulları kontrol edilecektir.

CPU (Central Processing Unit; merkezi işlem birimi) daha yavaş bir alternatif olacaktır. GPU bellek gereksinimi yalnız model dosyası boyutundan hesaplanmayacaktır; ara özellikler, gradyanlar ve iyileştirici durumları da bellek tüketir. Ön kontrolün başarılı olması uzun eğitimin kararlı biteceğini tek başına garanti etmeyecektir.

## 17.2. Model paketi ve deney klasörü

- Model ağırlıkları ve üç sınıfın sırası.
- Ön işleme yöntemi, boyut, normalizasyon ve yazılım kimliği.
- Eğitim yapılandırması, seed ve sınıf ağırlıkları.
- Kullanılan veri listesinin kimliği ve bölünme kaydı.
- Doğrulama ölçümleri, seçilme gerekçesi ve varsa test raporu.
- Günlükler, hata durumu ve çalışma ortamı bilgisi.

Önerilen klasörler ham veri, denetim çıktıları, ön işlenmiş veri, deneyler, modeller, uygulama ve raporlar şeklinde olacaktır. Ham veriler yazılım ZIP paketlerine tekrar tekrar kopyalanmayacaktır. Paket bir yer tutucu veri klasörü ve kaynağa erişim yönergesi içerebilecektir.

## 17.3. Hata ve kesinti yönetimi

Eksik model ağırlığı, yetersiz disk, bozuk görüntü veya uyumsuz cihaz eğitimden önce mümkün olduğunca yakalanacaktır. Aday tamamlandığında model ve günlük saklanacaktır. İşlem kesilirse tamamlanan aday kayıtları korunacak; otomatik devam yeteneği geliştirilip test edilmedikçe varmış gibi sunulmayacaktır. Bellek nedeniyle mini-batch değiştirilirse deney protokolü ve karşılaştırılabilirlik yeniden değerlendirilecektir.

**Kabul koşulu:** Başka bir grup üyesi aynı kayıtlı veri ve ayarlarla süreci çalıştırabilmeli; tek görüntü fonksiyonu modeli yeniden yükleyip tahmin verebilmelidir. Bit düzeyinde aynı sonucu garanti etmek yerine ortam ve rastgelelik sınırlamaları açıklanacaktır.

---
# 18. Test planı ve aşama kabul koşulları

| Test grubu | Örnek kontrol | Ne kanıtlayacak? |
| --- | --- | --- |
| Veri denetimi | Bozuk dosya, tekrar, etiket çatışması | Kuralların beklenen kararı verdiği |
| Bölünme | Grup çakışması ve test üyeliği | Liste düzeyinde sızıntı kontrolü |
| Ön işleme | Boyut, aralık, dolgu, geri okuma | Sayısal dönüşümün tutarlılığı |
| Metrikler | Elle hesaplanabilir karışıklık matrisi | Ölçüm kodunun doğru sonucu verdiği |
| Küçük eğitim | Az sayıda eğitim/doğrulama örneği | Ağ, cihaz ve kayıp akışının çalıştığı |
| Kayıt/yükleme | Aynı örnekte önce/sonra tahmin | Model paketinin taşınabilirliği |
| Arayüz | Yükleme, iptal, hata ve yeni görüntü | Kullanıcı akışının güvenilirliği |
| Nihai deney | Sabit modelde ayrılmış test | Veri kapsamındaki ölçülmüş başarı |

Yapay test görüntüleri yalnız yazılımın belirli davranışlarını denetlemek için kullanılabilecektir. Bu testlerdeki yüksek skor gerçek röntgen başarısı olarak raporlanmayacaktır. Gerçek model başarısı yalnız gerçek veri değerlendirmesinden çıkarılacaktır.

## 18.1. Kritik eşdeğerlik kontrolü

Aynı görüntünün önceden saklanan işlenmiş dosyasıyla, uygulamada ham kaynaktan üretilen girdisi karşılaştırılacaktır. Sayısal nicemleme toleransı açıkça tanımlanacaktır. Farklı filtre sırası, kanal ölçeği veya ağ normalizasyonu varsa arayüz teslimi durdurulup düzeltilecektir.

## 18.2. Hangi durumda ilerlemeyeceğiz?

Etiketi belirsiz örnekler sessizce eğitimde tutulmayacaktır. Eğitim ve doğrulama listeleri hatalıysa model karşılaştırması başlamayacaktır. Model kayıt/yükleme kontrolü başarısızsa arayüze aktarılmayacaktır. Test protokolü bozulduysa bağımsız test başarısı iddia edilmeyecektir.

Başarı kabulü yalnız belirli bir yüzdeye bağlanmayacaktır. Tekrarlanabilir deney, dürüst hata analizi ve çalışan uygulama temel teslim koşulları olacaktır. Akademik veya klinik eşik gerektiğinde bu eşik deney sonucu görüldükten sonra keyfî seçilmeyecek; değerlendirme öncesinde gerekçelendirilecektir.

---
# 19. Riskler, alternatifler ve sınırların yönetimi

| Risk | Belirti / neden | Planlanan yaklaşım |
| --- | --- | --- |
| Veri sızıntısı | Aynı içerik veya grup farklı kümelerde | Kimlik/grup denetimi, sabit listeler |
| Etiket belirsizliği | Eksik alt tür veya çatışma | İnceleme, gerekçeli dışlama; etiket uydurmama |
| Aşırı öğrenme | Eğitim iyileşirken doğrulama kötüleşmesi | En iyi doğrulama ağı, sınırlı ayar revizyonu |
| Azınlık sınıf başarısızlığı | Düşük sınıf duyarlılığı | Eğitim ağırlıkları, sınıf bazlı rapor |
| Dolgu/yazı yan ipucu | Tahminin sınıra duyarlılığı | Görsel hata analizi, koşullu yan ipucu kontrolü |
| Cihaz veya bellek sorunu | Eğitim kesilmesi | Küçük cihaz denemesi, kayıtlı adaylar, açık kaynak planı |
| Süre yetersizliği | Ek özelliklerin ana işi geciktirmesi | Önce temel deney ve tahmin arayüzü |
| Alan değişimi | Farklı yaş/merkez görüntüleri | Dış geçerlilik iddiasını sınırlama |

## 19.1. Bilimsel sınırların anlatımı

Normal sınıfı, klinik olarak bütün hastalıkların dışlandığı anlamına gelmeyecektir; kaynak etiketidir. Bakteriyel ve viral sınıflar görüntü etiketi olarak ele alınacak, laboratuvar doğrulaması yapmışız gibi anlatılmayacaktır. Sistemin bilinmeyen başka hastalıkları üç sınıftan birine zorlayabileceği açıklanacaktır.

Model testte iyi sonuç verse de tek veri kaynağına dayalı sonuçla klinik kullanıma geçilmeyecektir. Farklı kurum, cihaz ve yaş dağılımı için ayrı veri ve değerlendirme gerekecektir. İnsan denetimi veya uzman değerlendirmesi yapılırsa kapsamı açıkça belirtilip yapılmadığı durumda varmış gibi gösterilmeyecektir.

## 19.2. Başarısız hipotez nasıl raporlanacak?

Kontrast düzenleme veya daha derin ağ iyileştirme sağlamazsa temel yöntem korunabilecektir. Böyle bir sonuç projenin başarısız yazılım olduğu anlamına gelmeyecektir; önerilen müdahalenin bu protokolde yarar göstermediği bulgusu olacaktır. Teste göre deneme seçmek yerine bütün adayların doğrulama sonuçları tabloyla sunulacaktır.

---
# 20. Grup iş planı, zamanlama ve teslimler

Kesin takvim ders teslim tarihi ve grup üye sayısı netleşince oluşturulacaktır. Aşağıdaki dört çalışma haftası göreli bir plan önerisidir; gerçek süre donanım ve veri inceleme yüküne göre güncellenecektir. Grup içinde görev paylaşımı yapılacak, kritik çıktılar başka bir üye tarafından kontrol edilecektir.

| Dönem | İş paketi | Çıktı / geçiş koşulu |
| --- | --- | --- |
| 1. hafta | Kaynak uygunluğu, dosya/etiket denetimi, bölünme | Onaylı veri kartı ve sabit listeler |
| 2. hafta | Ortak ön işleme, üç kol, küçük teknik deneme | Doğru boyut/aralık, girdi eşdeğerliği |
| 3. hafta | Altı aday eğitimi, doğrulama seçimi, son test | Kilitli model, ölçümler ve hata analizi |
| 4. hafta | Arayüz, rapor dışa aktarım, entegrasyon ve teslim | Çalışan uygulama ve kullanım kılavuzu |

**Görev A – Veri ve görüntü işleme:** Kaynak/lisans kaydı, etiket eşlemesi, kopya denetimi, bölünme ve filtre parametreleri.

**Görev B – Model ve değerlendirme:** Eğitim ayarları, sınıf ağırlıkları, kayıt/yükleme, ölçüm fonksiyonları, seçim ve test raporu.

**Görev C – Uygulama ve dokümantasyon:** Görüntü seçimi, tahmin görünümü, hata mesajları, dışa aktarım, kullanım ve kurulum yönergesi.

Üye sayısı üçten farklıysa bu roller paylaşılabilecek veya birleştirilebilecektir. Her üye genel iş akışını açıklayabilecek; rapor ve sunum yalnız tek kişinin bilgisine bağlı olmayacaktır.

## Teslim paketi

- Kaynağı ve parametreleri açıklanmış MATLAB kodu.
- Veri yerleştirme yönergesi ve ortak veri listeleri.
- Eğitim/ön işleme yapılandırmaları ve deney sonuç raporları.
- Seçilmiş model paketi ve tek görüntü tahmin işlevi.
- MATLAB masaüstü uygulaması ve örnek kullanım açıklaması.
- Teknik gerekçe, sınırlar, kaynakça ve grup görev paylaşımı.
- Resmî IEEE konferans şablonunda proposal ve daha sonra deney raporu.

Uygulama, deney sonucu ve dokümantasyon tutarlılığı son kontrolde birlikte incelenecektir. Ana teslim hazır olmadan koşullu ek özellikler zorunlu kapsam gibi sunulmayacaktır.

---
# 21. Proposal’a aktarım ve savunma hazırlığı

## 21.1. Önerilen akademik bölüm düzeni

**Başlık ve yazarlar:** Üç sınıflı amaç ve MATLAB uygulaması açıkça belirtilecek; bütün grup üyeleri eklenecektir.

**Özet:** Problem, seçilen veri, iki mimari/üç yöntem karşılaştırması, doğrulamayla seçim ve beklenen uygulama çıktısı tek bir bütün hâlinde anlatılacaktır. Henüz ölçülmeyen başarı yüzdesi yazılmayacaktır.

**Giriş ve problem:** Sınıflandırma hedefi, motivasyon ve araştırma soruları bu raporun 1. bölümünden alınacaktır.

**Veri seti:** Kaynak, etiketlerin anlamı, planlanan denetim ve bölünme 2–4. bölümlerden özetlenecektir.

**Önerilen metodoloji:** Görüntü zinciri, segmentasyon kararı, öğrenilen özellikler ve ağ karşılaştırması 5–12. bölümlerden alınacaktır. İş akışında testin seçimden sonra geldiği görünür olacaktır.

**Değerlendirme ve beklenen çıktı:** 13–18. bölümlerdeki protokol ve uygulama hedefi kullanılacaktır. Risk, görev paylaşımı ve kaynakça eklenecektir. Resmî Word veya LaTeX konferans şablonu [8] esas alınacaktır.

## 21.2. “Neden?” sorularına kısa yanıtlar

**Neden üç sınıf?** Kaynak pnömoni alt etiketlerini içerdiği için bu ayrım araştırılacaktır; görüntüden kesin ayrılabildiği önceden kabul edilmeyecektir.

**Neden filtre kullanıyoruz?** Hastalığı filtreyle teşhis etmek için değil, modelin kullandığı yoğunluk örüntülerinin temsilini değiştirmenin etkisini ölçmek için.

**Neden ResNet-50 kesin kazanan değil?** Daha fazla kapasite daha fazla kaynak ve aşırı öğrenme riski getirir; nihai seçim aynı doğrulama ölçütüne bağlı olacaktır.

**Neden segmentasyon yok?** Güvenilir maskeler ve sınır değerlendirmesi olmadan ek hata kaynağı oluşturabileceği için ana akışta zorunlu tutulmayacaktır.

**Neden testle ayar seçilmiyor?** Ayarlar test sonuçlarına göre değişirse test bağımsız son değerlendirme rolünü kaybeder.

**Başarı düşük çıkarsa?** Sonuçlar sınıf bazında ve sınırlamalarıyla raporlanacak; veri veya etiketler başarıyı artırmak için keyfî değiştirilmeyecektir.

---
# 22. Kaynakça ve parametrelerin dayanağı

**[1] Veri setinin seçilen erişim noktası**

P. Mooney, Chest X-Ray Images (Pneumonia), Kaggle.

https://www.kaggle.com/datasets/paultimothymooney/chest-xray-pneumonia

**[2] İlgili özgün veri kaydı**

D. Kermany, K. Zhang ve M. Goldbaum, Labeled Optical Coherence Tomography (OCT) and Chest X-Ray Images for Classification, Mendeley Data, v2, 2018. OCT: Optical Coherence Tomography; optik koherens tomografi. Bu projenin kapsamı kaydın göğüs röntgeni bölümüdür.

https://doi.org/10.17632/rscbjbr9sj.2

**[3] Ağ mimarisinin temel çalışması**

K. He, X. Zhang, S. Ren ve J. Sun, Deep Residual Learning for Image Recognition, IEEE Conference on Computer Vision and Pattern Recognition, 2016, ss. 770–778.

https://doi.org/10.1109/CVPR.2016.90

**[4] Yerel kontrast işlevi ve parametreleri**

MathWorks, adapthisteq documentation.

https://www.mathworks.com/help/images/ref/adapthisteq.html

**[5] Gauss filtresi ve sınır davranışı**

MathWorks, imgaussfilt documentation.

https://www.mathworks.com/help/images/ref/imgaussfilt.html

**[6] Hazır ağ yükleme ve sınıf sayısı uyarlama**

MathWorks, imagePretrainedNetwork documentation.

https://www.mathworks.com/help/deeplearning/ref/imagepretrainednetwork.html

**[7] Açıklama haritasının temel çalışması**

R. R. Selvaraju ve diğerleri, Grad-CAM: Visual Explanations from Deep Networks via Gradient-Based Localization, IEEE International Conference on Computer Vision, 2017, ss. 618–626.

https://openaccess.thecvf.com/content_ICCV_2017/papers/Selvaraju_Grad-CAM_Visual_Explanations_ICCV_2017_paper.pdf

**[8] Nihai proposal biçimi**

IEEE Author Center, Authoring Tools and Templates.

https://conferences.ieeeauthorcenter.ieee.org/write-your-paper/authoring-tools-and-templates/

**Dayanak ayrımı:** Makaleler yöntemlerin kökenini, üretici belgeleri işlevlerin davranışını destekleyecektir. Bu kaynaklar seçilen öğrenme oranı, epoch sayısı, veri bölünmesi veya filtre ayarlarının bu proje için en iyi olduğunu kanıtlamayacaktır. Bunlar önerilen deney tasarımının başlangıç seçimleridir. Kullanılan MATLAB sürümüne ait işlev davranışı uygulama öncesinde ayrıca kontrol edilecektir.
