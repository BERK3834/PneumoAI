from pathlib import Path
import re
root=Path(__file__).resolve().parents[1]/'v04_derin_ogrenme'/'PROJE_RAPORLARI'
source=root/'PneumoAI_Detayli_Proposal_Planlama_TR.md'
parts=re.split(r'\n---\n',source.read_text(encoding='utf-8'))
parts[0]='''# PneumoAI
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
'''
parts[1]='''# 1. Projenin amacı ve kullanıcıya sağlayacağı işlev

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
'''
parts[3]='''# 3. Veri temizliği ve benzerlik incelemesinin gerekçesi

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
'''
parts[7]='''# 7. Tek ön işleme zinciri: filtrelerin rolü ve ayarları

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
'''
parts[10]='''# 10. Neden ResNet-50 ve transfer öğrenme?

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
'''
parts[11]='''# 11. Eğitim ayarları: neden bu değerler?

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
'''
parts[12]='''# 12. Kayıp fonksiyonu, sınıf dengesi ve veri artırma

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
'''
parts[13]='''# 13. Eğitilmiş ağı seçme ve test etme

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
'''
parts[19]='''# 19. Teknik riskler ve uygulanabilirlik sınırları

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
'''
parts[21]='''# 21. Proposal özeti ve teknik savunma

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
'''
# Focus remaining inherited chapters on one trained model and one image path.
replacements={
'Tüm modeller aynı bölünmeyi kullanacaktır.':'Model geliştirme boyunca aynı bölünme korunacaktır.',
'adayların ve eğitim sırasında saklanacak modelin seçileceği':'eğitim sırasında saklanacak ağ kaydının ve gerekli ayarların belirleneceği',
'bütün deneylerde aynı liste':'model geliştirme boyunca aynı liste',
'adaylar aynı kabul listelerini kullanacaktır.':'veri hazırlığı ile eğitim aynı kabul listelerini kullanacaktır.',
'Bölünme listesi dosyaya kaydedilip bütün deneylerde':'Bölünme listesi dosyaya kaydedilip bütün çalıştırmalarda',
'Oran koruyan':'Oran koruyan',
'seçilen kontrast/yumuşatma kolu':'yerel kontrast düzenleme ve hafif yumuşatma',
'Bu hedef, seçilecek ResNet ağlarıyla ortak girdi oluşturmak':'Bu hedef, ResNet-50 için uygun sabit girdi oluşturmak',
'Üç yöntem için üç görüntü dosyası üretilmesi bağımsız hasta veya çekim sayısını üç katına çıkarmayacaktır. Aynı kaynağın bütün sürümleri aynı bölünmede kalacaktır.':'Bir kaynağın işlenmiş görüntüsü yeni hasta veya bağımsız çekim sayılmayacaktır. Özgün ve işlenmiş görüntü aynı kayıtla ilişkilendirilecektir.',
'yöntem çıktısının yolu':'işlenmiş çıktının yolu',
'beklenen yöntem çıktıları':'beklenen işlenmiş görüntüler',
'Başlangıç çalışması iki derin öğrenme mimarisine odaklanacaktır.':'Ana tasarım, ResNet-50 ile üç sınıflı uygulamaya odaklanacaktır.',
'Süre ölçümünde cihaz, ilk çalıştırma maliyeti ve tekrar sayısı açıklanacaktır.':'Süre ölçümünde cihaz, ilk çalıştırma maliyeti ve ölçüm tekrar sayısı açıklanacaktır.',
'tek görüntü işlem süresi.':'tek görüntü işlem süresi.',
'Farklı model için yanlış filtrenin uygulanmasını önlemek amacıyla':'Eğitimden farklı filtre uygulanmasını önlemek amacıyla',
'Eğitimden bağımsız bir açıklama ekranında üç yöntemin görsel farkı sunulabilir. Ancak kullanıcı en güzel görünen filtreyi seçtiğinde farklı eğitim dağılımıyla tahmin üretmeyeceğiz; gerçek tahmin seçilen modelin kayıtlı yöntemini kullanacaktır.':'İşlem basamakları açıklama ekranında gösterilebilecektir. Kullanıcı görsel olarak beğendiği farklı bir filtreyle tahmin yapmayacak; gerçek tahmin modelin kayıtlı ortak zincirini kullanacaktır.',
'Aday tamamlandığında model ve günlük saklanacaktır. İşlem kesilirse tamamlanan aday kayıtları korunacak;':'Eğitim tamamlandığında model ve günlük saklanacaktır. İşlem kesilirse mevcut günlükler ve varsa model kayıtları korunacak;',
'deney protokolü ve karşılaştırılabilirlik':'eğitim protokolü ve kaynak ihtiyacı',
'model karşılaştırması başlamayacaktır.':'model eğitimi başlamayacaktır.',
'kontrollü model deneyleri':'algoritmanın geliştirilmesi',
'Altı aday eğitimi, doğrulama seçimi, son test':'ResNet-50 eğitimi, uygun ağ kaydı, son test',
'Veri hazırlama, model deneyleri':'Veri hazırlama, model geliştirme',
'eğitim/ön işleme yapılandırmaları':'eğitim/ön işleme yapılandırmaları',
'eğitim ve testte':'eğitim ve testte',
'bu görevde ölçülmelidir':'doğrulama ile incelenmelidir'
}
text='\n\n---\n\n'.join(p.strip() for p in parts)+'\n'
for a,b in replacements.items():text=text.replace(a,b)
text=text.replace('Rastgelelik için seed (rastgele sayı başlangıç değeri) 42 başlangıç tercihi olacaktır.', 'Rastgelelik için seed (rastgele sayı başlangıç değeri) 42 kullanılacaktır; bu sayının diğer sayılara göre başarı üstünlüğü yoktur.')
text=text.replace('Ön işleme karşılaştırma görünümü','Ön işleme açıklama görünümü')
text=text.replace('Aynı veri protokolünde gerekçeli karşılaştırma','Aynı veri protokolünde gerekçeli geliştirme')
text=text.replace('model deneyleri','model geliştirme')
text=text.replace('3. hafta | Altı aday', '3. hafta | Model')
text += '''
**[9] İki boyutlu korelasyon hesabı**

MathWorks, corr2 documentation.

https://www.mathworks.com/help/images/ref/corr2.html

**[10] Yapısal benzerlik ölçümü**

MathWorks, ssim documentation.

https://www.mathworks.com/help/images/ref/ssim.html

**[11] Eğitim ve doğrulama seçenekleri**

MathWorks, trainingOptions documentation.

https://www.mathworks.com/help/deeplearning/ref/trainingoptions.html
'''
target=root/'PneumoAI_Uygulama_Odakli_Teknik_Proposal_TR.md'
target.write_text(text,encoding='utf-8')
print('Source written:',target.name)
for term in ['hipotez','ResNet-18','altı aday','üç kol','karşılaştır','aday']:
    hits=[line for line in text.splitlines() if term.lower() in line.lower()]
    print(term,':',len(hits))
    for line in hits: print(line)
