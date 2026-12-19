# PneumoAI
## Üç sınıflı MATLAB uygulaması için ayrıntılı teknik tasarım ve proposal raporu

**Göğüs röntgenini yükle → Normal / Bakteriyel / Viral sınıf tahminini al**

13 Aralık 2026 · Uygulama odaklı proje önerisi

**Grup üyeleri:** [Ad Soyad / Öğrenci numarası]

**Ders ve kurum:** [Doldurulacak]

Projenin amacı, kullanıcının yüklediği göğüs röntgenini Normal, Bakteriyel pnömoni veya Viral pnömoni olarak sınıflandıran bir algoritma ve bu algoritmayı kullanan MATLAB masaüstü uygulaması tasarlamak olacaktır. Teknik çalışmalar bu tek hedefi destekleyecektir.

Önerilen ana çözüm, ortak bir görüntü hazırlama zinciri ve önceden eğitilmiş ResNet-50 ağının üç sınıfa uyarlanması olacaktır. Bu rapor, her işlemin neden gerekli olduğunu, nasıl çalışacağını, hangi başlangıç ayarlarıyla uygulanacağını, ne beklendiğini ve hangi sınırlamalarla değerlendirileceğini açıklayacaktır.

**Her teknik karar için okuma düzeni:** ihtiyaç → mekanizma → başlangıç ayarı → beklenen katkı → risk → doğrulama.

Veri seti seçimi dışındaki çalışmalar öneri ve gelecek zaman diliyle anlatılacaktır. Deney sonuçları, geçmiş çalışmalar ve tamamlanmış iş anlatımı yer almayacaktır. Sayısal ayarlar gerekçeli başlangıç tercihleridir; ölçülmeden optimum oldukları ileri sürülmeyecektir.

Bu uzun rapor, proposal içeriğinin teknik dayanağı olacaktır. Ders için hazırlanacak nihai metin IEEE (Institute of Electrical and Electronics Engineers; Elektrik ve Elektronik Mühendisleri Enstitüsü) konferans şablonuna aktarılacaktır [8]. Bu raporun biçimi resmî IEEE şablonu değildir.

---

# 1. Projenin amacı ve kullanıcıya sağlayacağı işlev

## 1.1. Geliştirilecek sistem

Kullanıcı bir göğüs röntgeni dosyası seçecek; uygulama dosyayı okuyacak, eğitimle aynı görüntü hazırlığını uygulayacak ve modelin üç sınıf için ürettiği skorları gösterecektir. En yüksek skora sahip sınıf, tahmin olarak sunulacaktır. Kullanıcı ayrıca özgün ve işlenmiş görüntüyü, model bilgisini ve sonuç özetini görebilecektir.

Temel çıktı üç sınıflı görüntü sınıflandırması olacaktır: Normal, Bacterial ve Viral. Türkçe karşılıkları Normal, Bakteriyel pnömoni ve Viral pnömonidir. Görüntüde mikroorganizmayı doğrudan görmek veya tıbbi etkeni kesin kanıtlamak iddia edilmeyecektir; model kaynak veri etiketleriyle ilişkili görüntü örüntülerini öğrenmeye çalışacaktır.

## 1.2. Teknik bileşenlerin ortak amacı

| Bileşen | Uygulamaya hizmet eden amacı |
| --- | --- |
| Veri ve etiket kontrolü | Algoritmanın yanlış veya tekrarlanmış örneklerden etkilenmesini azaltmak |
| Ortak görüntü hazırlığı | Farklı boyuttaki görüntüleri aynı ağ girdisine dönüştürmek |
| Kontrast düzenleme ve hafif yumuşatma | Yoğunluk örüntülerini öğrenmeye uygun şekilde hazırlamak |
| ResNet-50 ve transfer öğrenme | Üç sınıfla ilişkili görüntü özelliklerini öğrenmek |
| Doğrulama ve test | Geliştirilen algoritmanın başarısını dürüstçe ölçmek |
| MATLAB arayüzü | Kullanıcının dosya yükleyip anlaşılır sonuç almasını sağlamak |

## 1.3. Başarı ne anlama gelecek?

Başarı; doğru çalışan görüntü yükleme, tutarlı ön işleme, yeniden yüklenebilir model, üç doğru etiketle skor gösterimi ve veri kapsamındaki ölçülmüş sınıflandırma performansı birlikte değerlendirilerek tanımlanacaktır. Yalnız yüksek eğitim başarısı yeterli olmayacaktır.

Değerlendirme sistem geliştirmeye hizmet edecektir; projenin ana ürünü algoritma ve uygulama olacaktır. Çalışma farklı mimariler veya filtre yolları arasında yarışma şeklinde kurgulanmayacaktır. Gerekli ayar düzeltmeleri doğrulama verisiyle yapılacak ve test nihai değerlendirme için ayrılacaktır.

Bir röntgen için yüksek model skoru, klinik olarak kesin bakteriyel veya viral hastalık olasılığı anlamına gelmeyecektir. Tedavi ve ilaç önerisi üretilmeyecektir. Normal etiketi de bütün olası hastalıkların dışlandığı anlamına gelmeyecektir.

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

# 3. Veri temizliği ve benzerlik incelemesinin gerekçesi

## 3.1. Algoritmadan önce neden veri kontrolü?

Bozuk dosya eğitimi durdurabilir; yanlış etiket öğrenmeyi bozabilir; aynı görüntünün eğitim ve testte bulunması başarıyı olduğundan yüksek gösterebilir. Bu nedenle kayıtların okunabilirliği, etiketi, boyutu, kanalı ve tekrar durumu kontrol edilecektir. Kaynaklar silinmeyecek; kararlar bir kayıt listesinde tutulacaktır.

Kesin kopyalarda SHA-256 (Secure Hash Algorithm 256-bit; 256 bit güvenli özet algoritması) ile açılmış piksel verisi ve boyut kimliği kullanılacaktır. Aynı dosya adı aynı görüntü demek olmadığı gibi, farklı ad aynı içeriğin kopyası olabilir. Aynı piksel içeriğinde farklı etiket varsa kayıt incelemeye ayrılacaktır.

## 3.2. Korelasyonu neden kullanacağız?

Korelasyonun görevi veri hazırlığında iki görüntünün yoğunluk örüntülerinin benzerliğini incelemek olacaktır. Hastalık türünü belirleyen ana sınıflandırıcı olmayacaktır. Kullanıcının röntgeni veri tabanındaki en benzer röntgenin etiketi alınarak sınıflandırılmayacak; bu kararı eğitilmiş ResNet-50 verecektir.

NCC (Normalized Cross-Correlation; normalize çapraz korelasyon) için, aynı boyutta A ve B görüntülerindeki ortalamalar çıkarılarak r = Σ[(A−ortalama(A))×(B−ortalama(B))] / √[Σ(A−ortalama(A))² × Σ(B−ortalama(B))²] hesaplanacaktır [9]. Toplam bütün piksel konumları üzerindedir. r yaklaşık +1 ise benzer yönde yoğunluk örüntüsü, 0 ise zayıf doğrusal ilişki, −1 ise ters ilişki gösterecektir.

Ortalamanın çıkarılması ve ölçekleme, genel parlaklık/kontrast farklarına duyarlılığı azaltabilir. Ancak yüksek korelasyon aynı hasta veya aynı çekim kanıtı değildir; farklı röntgenler de benzer olabilir. Görüntü sabitse payda sıfır olabileceği için sonuç tanımsız olarak işaretlenecek, benzerlik var/yok diye zorlanmayacaktır. Döndürme, kaydırma ve kırpma benzerliği düşürebilecektir.

## 3.3. Neden birden fazla benzerlik göstergesi?

dHash (difference hash; komşu yoğunluk farkı özeti) ve pHash (perceptual hash; algısal özet), çok sayıda görüntü çiftini hızlıca daraltmak için kullanılacaktır. 64 bit özetlerde farklı bit sayısına Hamming uzaklığı denir. Başlangıç tarama sınırları sırasıyla 5 ve 8 bit olacaktır. Bunlar hastalık eşiği değil inceleme yükünü sınırlayan keşifsel başlangıç değerleridir.

SSIM (Structural Similarity Index; yapısal benzerlik indeksi), yerel parlaklık, kontrast ve yapı benzerliğine ilişkin tamamlayıcı bir ölçü sağlayacaktır [10]. Başlangıçta hem SSIM hem korelasyon en az 0.90 olduğunda insan incelemesi işaretlenecektir. 0.90 yüzde 90 kopya olasılığı değildir. Eşiklerin işe yararlılığı bilinen aynı/farklı görüntüler ve küçük dönüşümlerle sınanacaktır; hiçbir aday bulunmaması kopya yokluğunu kanıtlamayacaktır.

Benzerlik hesabına özel ortak 224×224 gri ton görünümü kullanılabilecektir. Bu tarama görünümü kareye esnetilebileceğinden modelin oran koruyan girdisiyle karıştırılmayacaktır. Benzerlik skoru nedeniyle tek başına otomatik silme yapılmayacaktır.

**Beklenti:** Yanıltıcı tekrarları görünür kılmak ve veri sızıntısı riskini azaltmak. **Kontrol:** İncelenen çift, skor, karar ve gerekçe birlikte kaydedilecektir.

---

# 4. Eğitim, doğrulama ve test ayrımı

## 4.1. Üç kümenin görevleri

**Eğitim**, ağ ağırlıklarının öğrenileceği veridir. **Doğrulama**, eğitim sırasında saklanacak ağ kaydının ve gerekli ayarların belirleneceği veridir. **Test**, seçimi sabitlenmiş modelin son değerlendirmesi için kullanılacaktır. Test sonucuna bakarak ön işleme veya mimari seçimini değiştirmeyeceğiz.

Orijinal test üyeliği korunacaktır. Kaynağın eğitim ve küçük doğrulama klasörleri geliştirme havuzu olarak ele alınacak; bu havuzun yaklaşık %20’si doğrulama için ayrılacaktır. Kalan yaklaşık %80’i eğitimde kullanılacaktır. Bu oran bütün veri setinin %80/%20 eğitim/test olarak yeniden bölüneceği anlamına gelmeyecektir.

## 4.2. Stratified ve grouped ayrım birlikte nasıl uygulanacak?

Stratified (sınıf oranlarını koruyan) ayrım üç sınıfın her kümede temsilini hedefleyecektir. Grouped (grupları ayırmayan) ayrım ise aynı dosya/hasta adayı grubunun eğitim ile doğrulama arasında dağılmasını önlemeye çalışacaktır. Önce gruplar oluşturulacak, sonra sınıf dağılımı hedeflenerek gruplar atanacaktır. Gruplar bölünmeyeceği için doğrulama oranı tam %20 olmayabilir; gerçek oran raporlanacaktır.

Hasta kimlikleri doğrulanamıyorsa dosya adından çıkarılan sayılar yalnız ihtiyatlı grup anahtarı olarak kullanılacaktır. Tesadüfen aynı sayıdaki farklı hastalar birleştirilebilir; bunun veri kaybı ve yanlılık riski açıklanacaktır. “Hasta bağımsızlığı kanıtlandı” ifadesi kullanılmayacaktır.

## 4.3. Tekrarlar ve test üyeliği

Eğitim–test arasında kesin piksel kopyası görülürse test üyeliği korunarak geliştirme tarafındaki karşılıkların dışlanması değerlendirilecektir. Test içindeki kesin kopyalar özgün test raporunda görünür kalacak; ek olarak tekilleştirilmiş alt küme sonucu verilebilecektir. Çatışmalı etiketler sessizce düzeltilmeyecektir.

Rastgelelik için seed (rastgele sayı başlangıç değeri) 42 kullanılacaktır; bu sayının diğer sayılara göre başarı üstünlüğü yoktur. Bölünme listesi dosyaya kaydedilip model geliştirme boyunca aynı liste kullanılacaktır. Seed tek başına farklı cihazlarda bit düzeyinde aynı eğitim sonucu garantilemeyecektir.

**Kabul koşulu:** Geçerli üç sınıf her gerekli kümede bulunacak; ayrılması gereken gruplar çakışmayacak; eğitimde test örneği bulunmayacak; veri hazırlığı ile eğitim aynı kabul listelerini kullanacaktır.

---

# 5. Görüntü işleme zinciri ve veri türleri

## 5.1. Önerilen işlem sırası

Dosyayı oku → geçerlilik kontrolü → gri ton → yoğunluk ölçekleme → oran koruyan yeniden boyutlandırma → yerel kontrast düzenleme ve hafif yumuşatma → kareye tamamlama → kayıpsız çıktı → ağın beklediği giriş ölçeği.

Bu sıra tek görüntü tahmininde de aynen kullanılacaktır. Uygulama ile eğitim için farklı ön işleme kodları yazmak yerine ortak bir fonksiyon kullanılacaktır. Aksi hâlde eğitimde gördüğü dağılımdan farklı bir görüntüyle karşılaşan modelin sonucu değişebilir.

## 5.2. Gri ton neden kullanılacak?

Göğüs röntgenindeki temel bilgi yoğunluk farklarıdır. RGB (Red, Green, Blue; kırmızı, yeşil, mavi) olarak saklanan bir görüntü gri tona dönüştürülecektir. Zaten tek kanallı görüntüde yeni renk bilgisi üretilmeyecektir. Renkli işaret veya yazıların anatomik bilgi olduğu varsayılmayacaktır.

Ağ üç kanallı giriş beklerse aynı gri görüntü üç kanala kopyalanacaktır. Bu işlem gerçek renk üretmeyecek; hazır ağ arayüzüne uyum sağlayacaktır. Tek kanallı ilk katman dönüşümü bir alternatiftir, ancak hazır ağın girişini gereksiz değiştirmemek için başlangıçta kullanılmayacaktır.

## 5.3. Normalizasyon hangi anlama gelecek?

8 bit işaretsiz tamsayı görüntüde I_norm = I / 255; 16 bitte I_norm = I / 65535 kullanılacaktır. I piksel yoğunluğunu, I_norm ölçeklenmiş değeri gösterecektir. Hesaplar 32 bit kayan noktalı single veri türünde yürütülebilecektir. Görüntü başına en küçük değeri 0, en büyüğü 1 yapacak ayrı min–max germe başlangıç akışına eklenmeyecektir; bu işlem düşük kontrastlı görüntünün görünümünü ayrıca değiştirebilir.

Ön işleme aralığı ile hazır ağın beklediği giriş aralığı karıştırılmayacaktır. Seçilen ağın giriş normalizasyonu incelenecek; gerekiyorsa [0,1] görüntü 255 ile çarpılıp [0,255] aralığına taşınacaktır. Ağın kendi ortalama çıkarma işlemi ikinci kez uygulanmayacaktır [6].

**Kontrol:** Aynı kaynak, toplu üretim ve uygulamadaki ortak fonksiyondan geçirildiğinde eşdeğer ağ girdisi üretmelidir. NaN (Not a Number; geçersiz sayısal değer), sonsuz değer, beklenmeyen kanal ve aralık açık hatayla yakalanacaktır.

---

# 6. Boyutlandırma ve üç ayrı padding kavramı

## 6.1. Neden 224×224 piksel?

Bu hedef, ResNet-50 için uygun sabit girdi oluşturmak ve hesaplama maliyetini sınırlamak için başlangıç tercihi olacaktır. 224 piksel tıbbi olarak optimum çözünürlük kabul edilmeyecektir. Küçültme ince ayrıntıyı kaybettirebilir; daha yüksek çözünürlük ancak ayrı ve kaynak gerektiren bir deney olarak değerlendirilecektir.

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

# 7. Tek ön işleme zinciri: filtrelerin rolü ve ayarları

## 7.1. Önerilen akış

Gri ton ve ölçekleme → oranı koruyarak boyutlandırma → CLAHE (Contrast-Limited Adaptive Histogram Equalization; kontrastı sınırlı uyarlamalı histogram eşitleme) → hafif Gauss yumuşatma → merkezlenmiş sıfır dolgu. Bu tek zincir eğitim ve uygulamada ortak kullanılacaktır. Her basamağın sınıflandırmaya yararlı olduğu peşinen kabul edilmeyecek; uygunsuz görülen bir ayar test açılmadan önce doğrulama üzerinden düzeltilecektir.

## 7.2. CLAHE neden kullanılacak, nasıl çalışacak?

Göğüs röntgenlerinin yerel yoğunluk görünümü farklı olabileceğinden, komşuluk içindeki kontrastın düzenlenmesi amaçlanacaktır. Yöntem görüntüyü bölgelere ayırır; yoğunluk histogramlarını kullanarak yerel dönüşümler oluşturur ve komşu dönüşümleri harmanlar. Bu doğrusal bir yumuşatma filtresi değildir; görüntü içeriğine bağlı yoğunluk dönüşümüdür.

Başlangıçta NumTiles=[8 8], ClipLimit=0.01 ve Distribution='uniform' planlanacaktır [4]. 8×8, bölge sayısıdır; 8 piksellik çekirdek değildir. 0.01 normalize kontrast kontrolüdür; piksellerin yüzde birini silmek anlamına gelmeyecektir. Küçük boyutlarda bölge sayısı görüntüye uygun azaltılacak, aşırı dar görüntü açık hatayla incelemeye ayrılacaktır.

**Beklenti:** Yerel yoğunluk farklarının daha düzenli temsil edilmesi. **Sınır:** Kayıp anatomik bilgi geri getirilmeyecek; gürültü ve yazılar da güçlenebilecektir. Görüntünün daha belirgin olması otomatik olarak daha doğru sınıflandırma demek olmayacaktır. Ayarlar yaygın ve düşük şiddetli bir başlangıç sunacaktır; veri seti için en iyi değerler oldukları iddia edilmeyecektir.

## 7.3. Gauss filtresi neden sonra gelecek?

Gauss filtresi, pikselleri yakınlığa bağlı ağırlıklı ortalamayla birleştiren doğrusal alçak geçiren filtredir. G(x,y) ∝ exp[−(x²+y²)/(2σ²)] çekirdeğinde x ve y merkezden uzaklık, σ yayılım ölçüsüdür. Ağırlıklar toplamı 1 olacak şekilde normalize edilir. CLAHE sonrası güçlenebilecek küçük yoğunluk dalgalanmalarını hafifçe bastırmak amaçlanacaktır.

σ=0.5 yeniden boyutlandırılmış görüntü pikseli ve 3×3 çekirdek seçilecektir. Bu bir milimetre ölçüsü değildir. MATLAB varsayılan boyut kuralı 2×ceil(2σ)+1 bu seçimde 3 üretir [5]. Düşük sigma, ağır bulanıklaştırmadan kaçınan başlangıçtır; gürültünün Gauss dağılımında olduğu varsayılmayacaktır. İnce ayrıntıların kaybolması riski örnek görüntülerde ve doğrulamada incelenecektir.

## 7.4. Sıra neden böyle?

Önce boyutlandırma sabit piksel ölçeğinde filtrelemeyi sağlayacaktır. Kontrast işleminden sonra yumuşatma, bu işlemle güçlenen küçük dalgalanmaları hedefleyecektir. Kareye sıfır dolgu en son yapılacak; siyah bantların yerel histogram ve filtre hesabına katılması azaltılacaktır. Filtrenin kendi replicate (kenar pikselini tekrarlama) sınır koşulu, kare dolgudan ayrı olacaktır.

**Uygulanabilirlik koşulu:** Her görüntüde aynı parametreler ve sıra kaydedilecek; kullanıcı uygulamada filtreden filtreye geçerek eğitimden farklı girdi oluşturamayacaktır. Fayda ölçülmezse filtreyi zorunlu olarak savunmak yerine nedenini açıklayıp plan güncellenecektir.

---

# 8. Dosya üretimi, kalite ve veri bütünlüğü

## 8.1. Ön işlenmiş çıktılar nasıl saklanacak?

PNG (Portable Network Graphics; kayıpsız sıkıştırmalı görüntü biçimi) içinde 16 bit yoğunluk değerleri kullanılacaktır. Amaç, ön işlemde oluşan ara yoğunlukları 8 bite göre daha ince bir adımla saklamak olacaktır. Başlangıç kaynağı düşük bit derinlikliyse 16 bit saklama yeni tıbbi ayrıntı kazandırmayacaktır.

I_norm ∈ [0,1] için q=round(65535×I_norm) ve geri okumada I_hat=q/65535 kullanılacaktır. İdeal yuvarlama hatasının üst sınırı yaklaşık 0.5/65535 olacaktır; kayan nokta etkisi için test toleransı açıkça belirtilecektir. Yazılan dosya geri okunup değer, boyut ve veri türü kontrol edilecektir. Kayıpsız PNG, önceki yeniden boyutlandırmanın kayıplarını geri getirmez.

## 8.2. Neden tek veri havuzu?

Bir kaynağın işlenmiş görüntüsü yeni hasta veya bağımsız çekim sayılmayacaktır. Özgün ve işlenmiş görüntü aynı kayıtla ilişkilendirilecektir. Her yazılım paketine büyük veri kopyaları koymak yerine ortak veri kökü ve manifest (satır bazlı veri kayıt listesi) kullanılacaktır.

Önerilen alanlar: özgün yol, kaynak etiketi, hedef sınıf, grup anahtarı, piksel özeti, kabul durumu, dışlama nedeni, bölünme, kaynak boyutu, ölçek, dolgu miktarı ve işlenmiş çıktının yolu olacaktır. Bu kayıt her sonucun hangi kaynaktan üretildiğini izlemeyi sağlayacaktır.

## 8.3. Disk ve hata yönetimi

Üretimden önce örnek dosyalardan yaklaşık alan ihtiyacı hesaplanacak; mevcut boş alanla karşılaştırılacaktır. Sıkıştırma oranı görüntüye göre değişeceği için sabit bir toplam boyut garantisi verilmeyecektir. Yazma hatasında işlem başarılı olarak işaretlenmeyecek; tamamlanmış ve eksik kayıtlar ayrılacaktır. Kaynak dosyaların üzerine yazılmayacaktır.

**Kabul koşulu:** Kabul edilen her kaynak için beklenen işlenmiş görüntüler mevcut ve okunabilir olacak; dosya yolları doğrulanacak; giriş–çıkış eşlemesi ve bölünme korunacaktır. Bozuk üretim, model eğitimine taşınmayacaktır.

---

# 9. Segmentasyon ve özellik çıkarımı kararı

## 9.1. Segmentasyon neden zorunlu olmayacak?

Segmentasyon, görüntünün her pikseline bölge etiketi atama problemidir. Veri setinin üç sınıflı görüntü etiketleri, akciğer sınırlarını veya hastalıklı alan maskelerini sağlamayacaktır. Güvenilir hedef maskeler olmadan bir segmentasyon modelini doğru eğittiğimizi veya sınırlarını doğruladığımızı söylemek mümkün olmayacaktır.

Ana akış, tüm görüntüyü kullanacaktır. Böylece ayrı maske verisi, farklı merkez uyumu ve hatalı maskenin anatomiyi kesmesi gibi ek problemler temel teslimi engellemeyecektir. Bunun bedeli, ağın akciğer dışındaki yazı ve kenarlardan etkilenme riskidir. Bu risk açıklama haritaları ve yanlış sınıflandırma incelemesiyle araştırılacaktır.

## 9.2. Hangi koşulda segmentasyon eklenebilir?

Uygun lisanslı, güvenilir akciğer maskeleri ve yeterli zaman bulunursa akciğer bölgesiyle ayrı bir deney düşünülebilecektir. Maske nedeniyle gerekli anatominin kesilmediği ve sınıflandırma akışının bozulmadığı ayrıca doğrulanacaktır. Maske başarısı için Dice benzerliği veya IoU (Intersection over Union; kesişimin birleşime oranı) ancak gerçek hedef maskeler varsa raporlanacaktır. Segmentasyon opsiyonu ana deneyden önce zorunlu koşul hâline getirilmeyecektir.

## 9.3. Özellikleri kim çıkaracak?

CNN (Convolutional Neural Network; evrişimli sinir ağı), katmanlar boyunca kenar, doku ve daha bileşik örüntüleri görev kaybına göre öğrenecektir. Öğrenilen her özelliğin belirli bir radyolojik bulguya denk geldiği varsayılmayacaktır. Global pooling (uzaysal toplulaştırma) ile üretilen özellikler sınıf skorlarına dönüştürülecektir.

Elle doku veya kenar özellikleri çıkarıp ayrı bir sınıflandırıcıya vermek mümkün olsa da bu ek özellik tasarımı ve parametre seçimi gerektirecektir. Ana tasarımda özellikler ve sınıflandırma aynı ResNet-50 ağı içinde öğrenilecektir. Böylece uygulamanın ortak girdi ve model paketi daha kolay izlenebilecektir.

**Savunulabilir ifade:** “Özellik çıkarımını atlamayacağız; özellikleri evrişimli ağ içinde öğreneceğiz. Segmentasyonu ise maske gereksinimi nedeniyle koşullu ek çalışma olarak tutacağız.”

---

# 10. Neden ResNet-50 ve transfer öğrenme?

## 10.1. Seçilen ana ağ

ResNet (Residual Network; artık bağlantılı ağ)-50, görüntüden özellik öğrenip üç sınıf skoru üretecek ana model olarak planlanacaktır. Hazır ağırlık ve MATLAB desteğinin bulunması geliştirme yükünü azaltacak; görüntüye özgü özelliklerin elle tasarlanması gerekmeyecektir. Bu seçim uygulanabilir bir başlangıçtır; en iyi mimari olduğu ileri sürülmeyecektir.

ResNet-50 adı mimari derinliğini belirtir; 50 tanı sınıfı veya yazılım sürümü anlamına gelmez. Görsel örüntüleri birden çok temsil düzeyinde işlemesi görev için gerekçe olacaktır. Daha büyük kapasite aynı zamanda kaynak ve aşırı öğrenme riski getireceği için düşük öğrenme oranı ve doğrulama izlemesi kullanılacaktır.

## 10.2. Artık bağlantı ne işe yarayacak?

Bir blok için y=F(x)+x düşünülür: x giriş, F(x) öğrenilen dönüşüm, y çıkıştır. Boyutlar farklıysa uygun izdüşüm kullanılır. Girişin ileriye taşınması ve gradyan için bağlantı yolu, derin ağın optimizasyonunu destekler [3]. Bu yapı ağı kendiliğinden doğru veya aşırı öğrenmeye dayanıklı yapmaz.

Evrişimler komşu piksellerdeki örüntülerden özellik haritaları çıkaracaktır. Katmanlar boyunca temsil değişecek; uzaysal toplulaştırma ve sınıflandırma bölümü üç çıktı üretecektir. Her özellik haritasının belirli bir hastalık bulgusuna karşılık geldiği varsayılmayacaktır.

## 10.3. Hazır ağırlıklar neden kullanılacak?

Transfer learning (transfer öğrenme), başka bir görüntü görevinde öğrenilmiş ağırlıkları başlangıç olarak kullanmak olacaktır. ImageNet ağırlıkları kenar/doku gibi genel temsiller sağlayabilir; ancak hazır model pnömoni tanısı öğrenmiş kabul edilmeyecektir. Son sınıflandırma bölümü Normal, Bacterial ve Viral sırasıyla üç çıktıya uyarlanacaktır [6].

Ağın tüm öğrenilebilir parametreleri başlangıçta 0.0001 öğrenme oranıyla ince ayarlanacaktır. Sadece son katmanı eğitmek kaynak maliyetini azaltan bir seçenek olsa da ana plan bu olmayacaktır. Yeni görev için yeterli uyarlama ile hazır temsilleri aşırı değiştirmeme dengesi doğrulama eğrileriyle izlenecektir.

## 10.4. Cihazda çalışmazsa?

Önce küçük bir teknik çalıştırmayla bellek, giriş ölçeği ve model kayıt/yükleme kontrol edilecektir. Bellek sorunu olursa mini-batch küçültme veya işlemci üzerinde daha yavaş çalıştırma değerlendirilecektir. ResNet-50 yerine başka ağa geçmek gerekirse bu açık bir tasarım değişikliği olarak kaydedilecektir; proposal’da yapılmamış bir seçim çalışması anlatılmayacaktır.

**Beklenen çıktı:** Görüntü örüntülerinden üç sınıf skoruna giden, kaydedilip uygulamada tekrar yüklenebilen tek model paketi.

---

# 11. Eğitim ayarları: neden bu değerler?

## 11.1. Epoch, iteration ve mini-batch ayrımı

Epoch, eğitim verisinin bir kez işlenmesi; iteration, bir küçük grup üzerinden bir ağırlık güncellemesi; mini-batch ise o güncellemede birlikte kullanılan görüntü grubudur. N eğitim görüntüsü ve B grup boyutu için bir epoch yaklaşık ceil(N/B) güncelleme içerecektir; son eksik grubun davranışı kullanılan veri akışına göre kaydedilecektir.

Örneğin yalnız açıklama amacıyla N=3200 ve B=8 düşünülürse bir epoch 400 güncelleme, 10 epoch yaklaşık 4000 güncelleme olur. Bu sayılar gerçek veri sonucu değildir. Model her geçişte örüntüleri yeniden görerek ağırlıklarını değiştirir; daha fazla geçiş her zaman daha iyi genelleme sağlamaz.

## 11.2. On epoch neden başlangıç bütçesi?

Transfer öğrenme kullanacağımız ve cihaz süresini sınırlamak istediğimiz için ilk eğitim bütçesi 10 epoch olacaktır. Bu sayı veri setinden matematiksel olarak türetilmiş optimum değildir; öğrenme eğrisini gözlemlemeye yetecek yönetilebilir bir başlangıçtır. Her epoch sonunda doğrulama ölçülecek ve en iyi doğrulama makro F1 ağı saklanacaktır [11]. Son epoch otomatik seçilmeyecektir.

10. epoch sonunda doğrulama hâlâ iyileşiyorsa, test açılmadan önce bütçe örneğin beşer epoch artırılarak yeniden değerlendirilebilecektir. Eğitim iyileşirken doğrulama kötüleşiyorsa yalnız epoch artırılmayacaktır. Girdi, öğrenme oranı ve aşırı öğrenme incelenecektir. Her bütçe değişikliği kaydedilecek; erken durdurma geliştirilip doğrulanmadan varmış gibi sunulmayacaktır.

## 11.3. Diğer başlangıç ayarları

| Ayar | Plan | Gerekçe / beklenen katkı |
| --- | --- | --- |
| Mini-batch | 8 görüntü | Derin ağın bellek yükünü sınırlama; cihazda ölçülecek |
| Öğrenme oranı | 0.0001 | Hazır ağırlıkları daha kontrollü güncelleme |
| İyileştirici | Adam | Gradyan ölçeğine uyarlanan güncellemeler |
| Shuffle | Her epoch yeniden karıştırma | Sabit dosya sırasının ardışık grup etkisini azaltma |
| Doğrulama | Yaklaşık her epoch | Öğrenme ve genelleme davranışını izleme |
| Model kaydı | En iyi doğrulama makro F1 | Son ağırlığı zorunlu seçmeme |
| Seed | 42 | Rastgeleliğin kaydını tutma; özel üstünlüğü yok |

Adam (Adaptive Moment Estimation; uyarlamalı moment kestirimi), gradyanların ortalaması ve karesinin hareketli tahminlerine göre adımı ölçekleyecektir. Kullanılan sürümün ek varsayılanları kaydedilecektir. 0.0001 çok büyükse kayıp dalgalanabilir; çok küçükse öğrenme yavaş kalabilir. Bu belirtiler aynı zamanda veri/girdi hatasıyla ilişkili olabileceğinden yalnız bir eğriye bakarak neden kesinleştirilmeyecektir.

---

# 12. Kayıp fonksiyonu, sınıf dengesi ve veri artırma

## 12.1. Üç sınıf nasıl öğrenilecek?

Gerçek etiket üç elemanlı one-hot (tek etkin bileşenli) hedefle temsil edilecektir. Ağın son skorları için softmax, p_c=exp(z_c)/Σexp(z_k) dönüşümünü uygulayacaktır. z_c sınıfın ham çıktısı, p_c normalize skorudur. Eğitimde doğru sınıfa düşük skor verilmesi çapraz entropi kaybını büyütecektir; geri yayılım bu kaybın ağırlıklara göre gradyanını hesaplayacaktır.

Güncellemeler örnekleri ezberlemek yerine yeni örneklere genellenen örüntüler öğrenmeyi hedefleyecektir. Bunun gerçekleştiği eğitim kaybından değil ayrılmış veriden değerlendirilecektir. Sınıf sırası hedef, skor ve arayüz arasında aynı tutulacaktır.

## 12.2. Sınıf ağırlığı neden kullanılacak?

Sınıfların örnek sayıları farklıysa çok örnekli sınıf toplam kayba daha fazla hâkim olabilir. K=3, N toplam eğitim sayısı ve n_c ilgili sınıfın eğitim sayısı olmak üzere w_c=N/(K×n_c) planlanacaktır. Bir örnek için kayıp −w_c×log(p_c) olacaktır. Ağırlıklar yalnız eğitim listesinden hesaplanacaktır.

**Beklenti:** Az örnekli sınıfların hatalarına daha fazla önem vermek. **Risk:** Bu sınıflardaki yanlış etiketlerin etkisini de artırmak. Bu nedenle sınıf ağırlığı veri temizliğinin yerine geçmeyecektir. Başlangıçta aynı anda aşırı örnekleme eklenmeyecek; gereksiz müdahale birikimi önlenecektir.

## 12.3. Küçük geometrik değişimler neden kullanılacak?

Augmentation (veri artırma) yalnız eğitim sırasında ±5 derece döndürme ve iki eksende ±4 piksel kaydırma içerecektir. Amaç küçük çekim/konum farklarına toleransı desteklemektir. 224 piksel üzerinde 4 piksel yaklaşık %1.8’dir; bu hafif bir değişimdir, anatomik doğruluğu garanti eden eşik değildir.

Görüntülerin üst-alt yönünü bozacak dikey çevirme, büyük döndürme ve anatomi tarafını değiştirebilecek yatay çevirme ana akışa alınmayacaktır. Dönüşümlerin kenarları kesmesi ve dolgu oluşturması örneklerle kontrol edilecektir. Artırma yeni hasta sayısı olarak raporlanmayacaktır.

Doğrulama, test ve kullanıcı görüntüsüne rastgele artırma uygulanmayacaktır. Böylece sonuç görüntünün rastgele döndürülmesine bağlı değişmeyecektir. Bütün artırmalar bölünmeden sonra eğitim verisine uygulanacaktır; aynı kaynağın yakın kopyaları farklı kümelere dağıtılmayacaktır.

**Kabul koşulu:** Üç sınıf için geçerli hedef ve skor sırası, sonlu kayıp, kayıtlı sınıf ağırlıkları ve etiketle uyumlu dönüşüm örnekleri bulunacaktır.

---

# 13. Eğitilmiş ağı seçme ve test etme

## 13.1. Neden modelin son hâlini doğrudan almıyoruz?

Aynı ağın farklı epoch sonlarındaki ağırlıkları farklı doğrulama başarısı verebilir. Eğitim sürdükçe veri ezberleme artabileceği için en iyi doğrulama makro F1 değerine sahip ağ kaydı tutulacaktır. Burada seçilen şey farklı mimariler değil, tek ResNet-50 eğitiminin uygun ağırlık kaydı olacaktır.

Giriş yöntemi, eğitim ayarları ve ağ kaydı testten önce sabitlenecektir. Model paketi üç sınıf sırasını, ön işlemeyi, ağ ağırlıklarını ve doğrulama ölçümlerini içerecektir. Test sonucuna göre ağın hangi epoch kaydını kullandığımız değiştirilmeyecektir.

## 13.2. Test nasıl uygulanacak?

Eğitim ve doğrulamada ağırlık güncellemesi için kullanılmamış test görüntülerine aynı ön işleme uygulanacak, model tahminleri gerçek etiketlerle karşılaştırılacaktır. Genel doğruluk yanında her sınıfın hataları ayrı verilecektir. Önce bütün tahminler kaydedilecek, sonra metrikler hesaplanacaktır.

Test veya aynı veri seti geçmişte başka çalışmalarda ya da grup tarafından kullanıldıysa bu durum nihai deney raporunda açıklanacaktır. Bağımsızlık kapsamı olduğundan geniş gösterilmeyecektir. Test sonuçlarıyla yöntem değiştirilirse aynı test artık yeni tasarım için bağımsız değerlendirme sayılmayacaktır.

## 13.3. Hataları nasıl okuyacağız?

Normal görüntüler yanlış pnömoni olarak mı işaretleniyor, bakteriyel ile viral mi karışıyor, yoksa düşük kaliteli görüntülerde hata mı artıyor soruları incelenecektir. Bu analiz uygulamanın sınırlarını anlatmaya hizmet edecektir. Yalnız başarılı görüntüler gösterilmeyecek; örnek seçme kuralı belirtilecektir.

Test içinde kesin kopya varsa ek tekilleştirilmiş alt küme raporu üretilebilecektir. Bu ek rapor yeni hasta veya bağımsız veri anlamına gelmeyecektir. Korelasyon ve benzerlik kayıtları burada veri bütünlüğü açıklaması olarak yer alacak, hastalık tahmininin güven oranı gibi gösterilmeyecektir.

**Beklenti:** Uygulamanın üç sınıfta hangi hataları yaptığını ölçmek ve kullanıcıya dürüst bir kapsam sunmak. **Kabul koşulu:** Sabit model kimliği, test tahminleri, metrikler ve örnek sayıları aynı raporda izlenebilir olacaktır. Sonuç düşükse etiketler veya test listesi başarıyı yükseltmek için keyfî değiştirilmez.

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

**Raporlanacak ek ölçüler:** Eğitim süresi, model dosyası boyutu ve tek görüntü işlem süresi. Süre ölçümünde cihaz, ilk çalıştırma maliyeti ve ölçüm tekrar sayısı açıklanacaktır. Önceden kesin saniye veya başarı hedefi vaat edilmeyecektir.

---

# 15. MATLAB masaüstü uygulamasının planı

## 15.1. Kullanıcı akışı

Uygulama aç → kayıtlı model paketini seç/yükle → görüntü seç → dosyayı ve biçimi doğrula → aynı ön işlemeyi uygula → üç sınıf skorunu hesapla → sonucu ve açıklamayı göster → kullanıcı isterse raporu dışa aktar.

Model eğitimi uygulamanın her açılışında yapılmayacaktır. Eğitilmiş modelin ağırlıkları, sınıf sırası ve ön işleme ayarları birlikte yüklenecektir. Eğitimden farklı filtre uygulanmasını önlemek amacıyla yöntem kullanıcı tarafından gelişigüzel değiştirilmeyecektir.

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

## 16.2. Ön işleme açıklama görünümü

Ham görüntü ile seçilen yöntemin çıktısı yan yana gösterilecektir. İşlem basamakları açıklama ekranında gösterilebilecektir. Kullanıcı görsel olarak beğendiği farklı bir filtreyle tahmin yapmayacak; gerçek tahmin modelin kayıtlı ortak zincirini kullanacaktır.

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

Eksik model ağırlığı, yetersiz disk, bozuk görüntü veya uyumsuz cihaz eğitimden önce mümkün olduğunca yakalanacaktır. Eğitim tamamlandığında model ve günlük saklanacaktır. İşlem kesilirse mevcut günlükler ve varsa model kayıtları korunacak; otomatik devam yeteneği geliştirilip test edilmedikçe varmış gibi sunulmayacaktır. Bellek nedeniyle mini-batch değiştirilirse eğitim protokolü ve kaynak ihtiyacı yeniden değerlendirilecektir.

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

Etiketi belirsiz örnekler sessizce eğitimde tutulmayacaktır. Eğitim ve doğrulama listeleri hatalıysa model eğitimi başlamayacaktır. Model kayıt/yükleme kontrolü başarısızsa arayüze aktarılmayacaktır. Test protokolü bozulduysa bağımsız test başarısı iddia edilmeyecektir.

Başarı kabulü yalnız belirli bir yüzdeye bağlanmayacaktır. Tekrarlanabilir deney, dürüst hata analizi ve çalışan uygulama temel teslim koşulları olacaktır. Akademik veya klinik eşik gerektiğinde bu eşik deney sonucu görüldükten sonra keyfî seçilmeyecek; değerlendirme öncesinde gerekçelendirilecektir.

---

# 19. Teknik riskler ve uygulanabilirlik sınırları

| Risk | Neden ortaya çıkabilir? | Nasıl ele alınacak? |
| --- | --- | --- |
| Yanıltıcı yüksek başarı | Aynı görüntü/grup farklı kümelerde | Kesin kopya, benzerlik ve bölünme denetimi |
| Filtreyle bilgi kaybı | Yumuşatmanın ince ayrıntıları bastırması | Hafif başlangıç ayarı, örnek ve doğrulama kontrolü |
| Dolgu veya yazıya bağımlılık | Görüntü dışı işaretlerin sınıfla ilişkisi | Hata örnekleri ve açıklama haritası incelemesi |
| Aşırı öğrenme | Derin ağın sınırlı veriyi ezberlemesi | Küçük dönüşümler, düşük öğrenme oranı, doğrulama kaydı |
| Az örnekli sınıfta hata | Sınıf dengesizliği veya etiket gürültüsü | Eğitim ağırlıkları ve sınıf bazlı metrikler |
| Cihazın çalışmayı kesmesi | Bellek, sürücü veya yazılım uyumsuzluğu | Ön kontrol, küçük teknik deneme, kayıtlı çıktılar |
| Başka kaynakta başarısızlık | Yaş, kurum, çekim ve cihaz farkı | Geçerlilik kapsamını açıkça sınırlama |

## 19.1. Her işlem gerçekten gerekli mi?

Önce veri okunabilirliği, sabit boyut ve ortak giriş ölçeği gibi zorunlu teknik ihtiyaçlar karşılanacaktır. Yerel kontrast ve hafif yumuşatma, tasarlanmış görüntü hazırlığının parçalarıdır; yararları henüz ölçülmediği için vazgeçilmez tıbbi işlemler olarak anlatılmayacaktır. Sorun gözlenirse doğrulama aşamasında gerekçeli revizyon yapılacaktır.

Gereksiz özellik eklemek ana hedefi geciktirmeyecektir. Öncelik üç sınıflı algoritmanın güvenilir şekilde çalışması, ardından görüntü yükleme ve sonuç ekranı olacaktır. Açıklama haritası, kalite kartı ve rapor dışa aktarımı çekirdek işlevin doğruluğunu gölgelemeyecektir.

## 19.2. Hangi iddiaları yapmayacağız?

Görüntüden bakteriyi veya virüsü doğrudan gördüğümüzü, tek veri kaynağıyla klinik tanıyı doğruladığımızı veya normal çıktısıyla tüm hastalıkları dışladığımızı söylemeyeceğiz. Dosya adından türetilen grupları doğrulanmış hasta kimliği olarak sunmayacağız. Sıfır benzerlik işaretiyle kopya yokluğunu, yüksek softmax skoruyla klinik güveni kanıtlamayacağız.

**Sonuç yaklaşımı:** Ölçülen performans uygulamanın kapsadığı veri koşullarıyla birlikte verilecektir. Yetersiz başarı, dürüstçe açıklanacak geliştirme ihtiyacı olacaktır. Ana görev veya etiketler sonuçları iyi göstermek için sessizce değiştirilmeyecektir.

---

# 20. Grup iş planı, zamanlama ve teslimler

Kesin takvim ders teslim tarihi ve grup üye sayısı netleşince oluşturulacaktır. Aşağıdaki dört çalışma haftası göreli bir plan önerisidir; gerçek süre donanım ve veri inceleme yüküne göre güncellenecektir. Grup içinde görev paylaşımı yapılacak, kritik çıktılar başka bir üye tarafından kontrol edilecektir.

| Dönem | İş paketi | Çıktı / geçiş koşulu |
| --- | --- | --- |
| 1. hafta | Kaynak uygunluğu, dosya/etiket denetimi, bölünme | Onaylı veri kartı ve sabit listeler |
| 2. hafta | Ortak ön işleme ve küçük teknik deneme | Doğru boyut/aralık, girdi eşdeğerliği |
| 3. hafta | ResNet-50 eğitimi, uygun ağ kaydı, son test | Kilitli model, ölçümler ve hata analizi |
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

# 21. Proposal özeti ve teknik savunma

## 21.1. Proposal’a aktarılabilecek amaç ve yöntem metni

“Bu projede, kullanıcı tarafından yüklenen göğüs röntgenlerini Normal, Bakteriyel pnömoni ve Viral pnömoni olarak sınıflandırmayı hedefleyen bir MATLAB masaüstü uygulaması tasarlanacaktır. Seçilen veri setinde dosya, etiket ve tekrar kontrolleri yapılacak; eğitim, doğrulama ve test ayrımı korunacaktır. Görüntüler gri tona dönüştürülecek, yoğunlukları ölçeklenecek, en-boy oranı korunarak boyutlandırılacak ve yerel kontrast düzenleme ile hafif Gauss yumuşatma sonrasında kareye tamamlanacaktır. Önceden eğitilmiş ResNet-50 ağı üç sınıfa uyarlanacak; eğitimin uygun ağırlık kaydı doğrulama verisiyle belirlenecektir. Ayrılmış test verisinde sınıf bazlı ölçümler raporlanacak ve model ortak ön işleme işleviyle uygulamaya entegre edilecektir.”

## 21.2. Neden–beklenti ilişkisini savunma

**Neden korelasyon?** Eğitim verisindeki olası benzer/tekrarlanmış görüntüleri incelemek için. Hastalık sınıfını korelasyon belirlemeyecek.

**Neden filtre?** Kontrastı düzenlemek ve küçük yoğunluk dalgalanmalarını hafifçe bastırmak için. Filtre kendi başına hastalığı tanımayacak; ayrıntı kaybı riski kontrol edilecek.

**Neden sıfır dolgu?** En-boy oranını bozmadan ve kenarları kırpmadan sabit ağ girdisi oluşturmak için. Siyah bantların yan ipucu olması riski kaydedilecek.

**Neden ResNet-50?** Hazır ağırlık, MATLAB uyumu ve görüntü temsillerini öğrenebilen derin yapı sayesinde uygulanabilir bir başlangıç sağladığı için. En iyi ağ olduğu iddia edilmeyecek.

**Neden 10 epoch?** Hesap bütçesini yöneterek öğrenme eğrisini görmek için. Doğrulama sürüyorsa testten önce bütçe gözden geçirilecek; 10 zorunlu optimum sayılmayacak.

**Neden 8’lik grup ve 0.0001 oran?** Belleği sınırlamak ve hazır ağırlıkları kontrollü uyarlamak için. Gerçek cihaz davranışı ve eğriler üzerinden uygunluk kontrol edilecek.

**Neden özellik çıkarımı ayrı bir işlem değil?** Özellikler evrişimli ağ içinde öğrenileceği için. Güvenilir maskeler olmadan segmentasyon ana akışa eklenmeyecek.

## 21.3. Nihai proposal düzeni

Başlık ve grup üyeleri → özet → problem ve uygulama hedefi → veri seti → önerilen algoritma ve iş akışı → değerlendirme planı → beklenen uygulama ve sınırlar → görev/takvim → kaynakça. Resmî IEEE konferans şablonu kullanılacak [8]. Önceden elde edilmiş sonuç veya tamamlanan işlem anlatımı bu öneri metnine eklenmeyecektir.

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

**[9] İki boyutlu korelasyon hesabı**

MathWorks, corr2 documentation.

https://www.mathworks.com/help/images/ref/corr2.html

**[10] Yapısal benzerlik ölçümü**

MathWorks, ssim documentation.

https://www.mathworks.com/help/images/ref/ssim.html

**[11] Eğitim ve doğrulama seçenekleri**

MathWorks, trainingOptions documentation.

https://www.mathworks.com/help/deeplearning/ref/trainingoptions.html
