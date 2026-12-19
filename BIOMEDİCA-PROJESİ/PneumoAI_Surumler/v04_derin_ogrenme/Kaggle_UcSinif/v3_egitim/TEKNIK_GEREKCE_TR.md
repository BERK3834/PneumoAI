# V3 teknik gerekçeler ve sınırlar

## İki aşama

V3 eğitim/değerlendirme/model kaydı; V4 arayüz, açıklama görselleri, kullanıcı testleri ve son teslim. Veri denetimi V2.1'de hazır. Pilot ve full (tam) modları aynı V3 sürümünün çalışma biçimleridir. Nihai amaç Normal / Bacterial / Viral sınıf tahmini üreten uygulamadır.

## Veri ve giriş ölçeği

V2/V2.1 manifestleri, orijinal 624 ve ek 618 test üyeliği, sınıf sırası ve gruplar arası tam piksel özet çakışması kontrol edilir. Mevcut PNG (Portable Network Graphics; kayıpsız görüntü biçimi) yolları doğrulanır; eğitimde okunan her dosya 224×224, gri tonlu uint16 (işaretsiz 16 bit tamsayı) olmalıdır. Ön kontrol üç eğitim örneğini açar; tüm PNG'lerin tarihsel V2 piksel eşitliğinin yeni bir kanıtı değildir. V2 kaynak piksel geri-okuma kanıtı ayrı tutulur.

Girdi im2single ile [0,1]'e alınır, 255 ile çarpılır ve üç kanala kopyalanır. Bu adım hazır ağın [0,255] giriş ölçeği içindir; yeni renk bilgisi üretmez. Ağın giriş katmanı normalizasyonu korunur. Ham tek görüntü tahmininde aynı gri ton/resize/filtre/padding uygulanır; V2'nin 16 bit nicemlemesi de tekrar edilerek modelin gördüğü sayısal girdiler eşleştirilir. Kod özetleri modelle kaydedilir.

## Sabit sınıf sırası

Normal / Bacterial / Viral kategorileri açık sırayla oluşturulur; otomatik alfabetik sıralama kullanılmaz. Modelin birinci, ikinci ve üçüncü skorları bu sırayla etiketlenir. Sıra sentetik eğitim, kayıt/yükleme ve tek görüntü/toplu tahmin testiyle kontrol edilir.

## Ağ ve eğitim

ResNet (Residual Network; artık bağlantılı sinir ağı)-18 ve ResNet-50 ImageNet (geniş doğal görüntü veri seti) ağırlıklarıyla başlatılır, son çıkış üç sınıfa uyarlanır. Gerçek üretimde ağırlıklar yoksa program açık hata verir; rastgele ağırlıklı ağı transfer öğrenme diye kullanmaz. Küçük rastgele başlatılmış CNN (Convolutional Neural Network; evrişimli sinir ağı) yalnız sentetik yazılım testine enjekte edilir.

İlk sürümde bütün öğrenilebilir parametreler 1e-4 öğrenme oranıyla ince ayarlanır; ayrı bir başlık eğitimi/dondurma aşaması uygulanmaz. Önceki taslaktaki iki kademeli ince ayar seçeneği bu sürümde zorunlu kapsamdan çıkarılmıştır. Bu tercih akışı basitleştirir; daha fazla ayar/karşılaştırma gereksinimi ortaya çıkarsa test verisine bakmadan yeni deney olarak planlanır.

Adam (Adaptive Moment Estimation; uyarlamalı moment kestirimi) kullanılır. Kayıp sınıf ağırlıklı cross-entropy (çapraz entropi): w_c = N / (3 n_c); N eğitim örnek sayısı, n_c ilgili eğitim sınıfı sayısıdır. Ağırlıklar yalnız o çalıştırmanın eğitim görüntülerinden hesaplanır. Pilot sınıfları dengeli seçtiğinden ağırlıklar 1 olabilir. Bu yaklaşım örnekleri fiziksel olarak çoğaltmadan az sayıdaki sınıfın kayba katkısını artırır; modelin her sınıfta eşit başarı göstereceğini garanti etmez.

Artırma yalnız eğitimde: -5/+5 derece rotasyon, her eksende -4/+4 piksel öteleme. Sabit görüntü boyutunda bu değişimler küçük konum çeşitliliği sağlar; sınır etkileri ve bilgi kaybı riski vardır. Doğrulama/test girdilerine rastgele artırma uygulanmaz.

## Kontrol noktası ve aday seçimi

Her epoch (eğitim verisi üzerinden geçiş) sonunda doğrulama değerlendirmesi planlanır. Eğitim motoru en iyi doğrulama makro F1 kontrol noktasını döndürür. Makro F1, üç sınıfın F1 değerlerinin eşit ağırlıklı ortalamasıdır. Adaylar önce makro F1, eşitlikte balanced accuracy (dengeli doğruluk; sınıf duyarlılıklarının ortalaması), sonra sabit sıra ile seçilir. Sabit sıra ResNet-18/baseline gibi daha basit seçenekleri eşitlikte önce tutar. Tahmin/eğitim süreleri raporlanır; otomatik seçim formülünde zaman eşiği kullanılmaz.

Bir adayın yalnız son epoch modeliyle kıyaslanması önlenir. 10 epoch sabit ilk deney bütçesidir, optimal sayı değildir. Tek seed (rastgelelik başlangıcı) 42 kullanılır; donanımlar arasında bit düzeyinde tekrar üretilebilirlik garanti edilmez. Bu sürüm çoklu seed güven aralığı deneyi içermez.

## Pilot ve tam deney

Pilot sınıf başına en fazla 12 eğitim, 6 doğrulama örneği; ResNet-50 baseline; 2 epoch. Test pikselleri açılmaz. Bu sayı küçük yazılım/ortam pilotu içindir; istatistiksel model başarısını değerlendirmek için yeterli kabul edilmez.

Tam deney: iki mimari × üç yöntem, tam eğitim/doğrulama. Kazanan önce selection_locked.json ve selected_model.mat ile kaydedilir. Ardından yalnız bu model 624 testte değerlendirilir; 618 alt kümesinin skorları aynı tahminlerden çıkarılır. Altı aday test skorlarıyla sıralanmaz. Testi gördükten sonra ayar değiştirmek yeni ve bağımsız test başarısı anlamına gelmez.

## Raporlanan ölçümler

Precision (kesinlik) = doğru pozitif / tahmin edilen pozitif. Recall (duyarlılık) = doğru pozitif / gerçek pozitif. F1 = iki ölçümün harmonik ortalaması. Sıfır payda için sonuç 0 alınır; üç sabit sınıf makro ortalamadan düşürülmez. Accuracy (doğruluk), tüm doğru tahminlerin oranıdır. Karışıklık matrisi gerçek sınıf satır, tahmin sınıf sütun olacak şekilde kaydedilir. Her skor dosyasında sınıf sırası vardır.

ReleaseEligible (son entegrasyon için tam deney bayrağı), modun full olmasıdır; klinik başarı/dağıtım onayı değildir. Pilot model açıkça işaretlenir. Skorlar kalibre edilmiş klinik olasılık değildir. Hastaya göre bağımsızlık, erişkinlerde genelleme veya dış merkez başarısı bu sürümle doğrulanmaz.

## Ortam ve kapsam

GPU (Graphics Processing Unit; grafik işlem birimi) varsayılan eğitim isteğidir; eksikse sessiz CPU (Central Processing Unit; merkezi işlem birimi) eğitimine düşülmez. Kullanıcı açıkça cpu seçebilir. Parallel Computing Toolbox kurulu değilse GPUAvailable=false MATLAB'da kullanılabilirlik kontrolünün hazır olmadığını belirtir; bilgisayarda ekran kartı yok demek değildir.

Üretim ekran kontrolü, otomatik paket indirme veya trial (deneme aboneliği) başlatmaz. Kurulum adımları KURULUM_TR.md içinde. Eğitim başarısızsa tamamlanan adaylar kalır; otomatik kaldığı iterasyondan sürdürme bu sürümde yoktur. Model dosyası için 3 GiB (gibibyte; 2^30 bayt) başlangıç boşluk kontrolü yapılır; diğer uygulamaların disk tüketimine garanti değildir.

V4'te Grad-CAM (Gradient-weighted Class Activation Mapping; gradyan ağırlıklı sınıf etkinlik haritası), arayüz ve son kullanıcı testleri birleştirilecek. Segmentasyon ve klasik özellik modelleri bu teslimin zorunlu kapsamı değildir.

## Kaynaklar

- MathWorks, imagePretrainedNetwork: https://www.mathworks.com/help/deeplearning/ref/imagepretrainednetwork.html
- MathWorks, eğitim seçenekleri: https://www.mathworks.com/help/deeplearning/ref/trainingoptions.html
- MathWorks, ağırlıklı çapraz entropi: https://www.mathworks.com/help/deeplearning/ref/dlarray.crossentropy.html
- Yerel MATLAB R2025b fScoreMetric ve crossentropy belgeleri, bu sürümün API (Application Programming Interface; uygulama programlama arayüzü) seçenekleriyle karşılaştırıldı.

Ön işleme mekaniğinin ayrıntıları, paket içindeki GENEL_TEKNIK_SAVUNMA_REHBERI_TR.md dosyasında. Eski plan ile farklılık olduğunda V3'te gerçekten uygulanan ayrıntılar için bu dosya esas alınır.
