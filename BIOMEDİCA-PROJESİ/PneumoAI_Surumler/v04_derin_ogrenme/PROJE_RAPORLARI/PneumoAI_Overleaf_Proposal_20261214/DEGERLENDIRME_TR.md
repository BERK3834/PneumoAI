# Hazırladığın proposalın değerlendirmesi

İncelenen belge: Downloads/Chest_XRay_3Class_Proposal.pdf (4 sayfa). Özgün dosya değiştirilmedi.

## Genel değerlendirme

Temel mantıklı: problem, veri seti, ön işleme, model, değerlendirme ve iş bölümü sıralaması bir proposal için uygun. Ancak belge, hedeflediğimiz görüntü yükleyip Normal/Bacterial/Viral sonucu veren MATLAB uygulamasından daha geniş bir araştırma projesi vaat ediyor. Sayfa sayısını artırmak için yöntem sayısını artırmak yerine, tek uygulanabilir sistemin kararlarını ve kontrol planını açıklamak daha savunulabilir.

Yeni İngilizce metin yalnız planlanan çalışmayı anlatır. Önceki kod sürümleri, eğitimler ve ölçülmüş sonuçlar proposalın içine alınmadı. Üç hipotez veya ayrı model yarışları eklenmedi.

## Düzeltilen başlıca noktalar

| Özgün belgedeki konu | Değerlendirme ve yeni yaklaşım |
|---|---|
| s. 1–3: SVM, RF, XGBoost, üç hazır CNN, özel CNN, hibrit model, U-Net | Her biri ayrı eğitim/ayar/doğrulama yükü getiriyor. Ana hedef için tek ResNet-50 ve MATLAB masaüstü uygulaması seçildi. CNN: Convolutional Neural Network, evrişimli sinir ağı. Diğer yöntemlerin kötü olduğu iddia edilmiyor; gerekli kapsamın dışında bırakılıyor. |
| s. 1: Veri seti yasaklı değil ifadesi | Yasaklı liste belgesi bu incelemede erişilebilir değildi. Kaggle önerilen bir kaynak olsa da her Kaggle veri setinin izinli olduğu sonucu çıkmaz. Kesin onay yerine öğretmenin liste kontrolü teslim öncesi koşul olarak yazıldı. |
| s. 1: Dosya adlarından kesin hasta kimliği ve patient-wise ayrım | Dosya adları gruplama ipucu sağlayabilir, hasta bağımsızlığını tek başına kanıtlamaz. Kesin hasta bağımsızlığı iddiası kaldırıldı. Doğrulanabilen kimlik/gruplar birlikte tutulacak, kalan belirsizlik açıklanacak. |
| s. 1: Bütün klasörleri birleştirerek %70/%15/%15 ayırmak | Mevcut test üyeliğini koruma kararımızla çelişiyor. Orijinal test korunacak; geliştirme havuzundan yaklaşık %20 doğrulama ayrılacak. %20 bütün veri setinin değil, geliştirme havuzunun oranıdır. |
| s. 2: CLAHE clip limit 2.0 | CLAHE: Contrast-Limited Adaptive Histogram Equalization, kontrast sınırlı uyarlamalı histogram eşitleme. MATLAB adapthisteq ClipLimit aralığı [0,1]; 2.0 bu API için geçerli değildir. 8×8 bölge, 0.01 kırpma ve uniform dağılım başlangıç ayarı olarak yazıldı. OpenCV ile MATLAB parametreleri doğrudan eşitlenemez. |
| s. 2: Median + CLAHE + Gaussian ve çok sayıda morfolojik sabit | Gürültünün türü ölçülmeden bütün filtreleri eklemek gereksiz ayrıntı kaybı oluşturabilir. Tek zincir CLAHE + hafif Gaussian olarak sınırlandı. Gaussian için sigma=0.5 piksel ve 3×3 pencere başlangıç seçimi; en iyi oldukları iddia edilmiyor. |
| s. 2: Zorunlu U-Net/Otsu segmentasyonu ve 50 elle maske | Veri setinin akciğer maskeleri doğrulanmadı. Güvenilir maske üretmek yeni veri/etiketleme/doğrulama yükü getirir. Ana sistem tam görüntüyle çalışacak. Segmentasyonun neden zorunlu olmadığı ayrıca açıklanıyor. Otsu ve iki büyük bileşen yöntemi hastalıklı akciğerde garanti sağlamaz. |
| s. 2–3: Korelasyonun rolü | Yeni metinde normalize çapraz korelasyon yalnız benzer görüntü incelemesini destekliyor; zatürre türünü belirleyen yöntem değil. Özellik seçimi korelasyonu ile görüntü benzerliği korelasyonu birbirinden ayrılıyor. Yüksek korelasyon tek başına kopya kararı oluşturmayacak. |
| s. 3: Bütün CNN'ler için 1024 boyutlu embedding | Özellik boyutu seçilen katmana/ağa bağlıdır; evrensel 1024 değeri savunulamaz. Hibrit kol kaldırıldı, öğrenilmiş özellikler aynı ResNet-50 içinde kullanılacak. |
| s. 3: Python/Colab merkezli uygulama | MATLAB, Image Processing Toolbox ve Deep Learning Toolbox planıyla değiştirildi. GPU hızlandırma için uygun donanım ve Parallel Computing Toolbox kontrolü yazıldı. Ücretsiz bulut GPU erişimi garanti edilmedi. |
| s. 3: Grad-CAM ile doğru anatomik gerekçeyi doğrulamak | Grad-CAM: Gradient-weighted Class Activation Mapping, gradyan ağırlıklı sınıf etkinleştirme haritası. Bir inceleme desteğidir; neden-sonuç veya klinik doğruluk kanıtı değildir. Maskeler olmadan lung-energy oranı ve buna dayalı doğruluk iddiası çıkarıldı. |
| s. 3: Test görsellerindeki dikkat hatalarını düzelterek modeli geliştirmek | Teste bakarak ayar değiştirmek testin tarafsız değerlendirme rolünü bozar. Model/ayar seçimi yalnız doğrulama verisinde yapılacak. Son test hataları raporlanacak; yeniden geliştirme yapılırsa yeni bağımsız değerlendirme gerekecek. |
| s. 4: CNN kesin daha iyi olacak, filtre/segmentasyon performansı artıracak | Beklenen teslim ile ölçülmemiş başarı ayrıldı. Çalışan uygulama ve dürüst değerlendirme hedef; doğruluk artışı garanti değil. |

## Neden ayrıntı ekledik?

- Sıfır dolgusu, Gaussian sınırında replicate dolgusu ve ağ katmanlarındaki padding farklı amaçlarla açıklanıyor.
- En-boy oranını koruyan 224×224 dönüşüm formülle ve örnekle açıklanıyor.
- 16 bit PNG depolama ile modelin normalizasyonu birbirinden ayrılıyor; kayıt yeni görüntü bilgisi üretmez.
- ResNet-50'nin artık bağlantıları ve hazır ağırlıkların neden kullanılacağı açıklanıyor; en iyi model olduğu öne sürülmüyor.
- Başlangıç öğrenme oranı 10^-4, mini-batch 8 ve 10 epoch bütçesi gerekçelendiriliyor. Epoch, eğitim örnekleri üzerinde bir geçiştir; 10 sayısının yeterliliği doğrulama eğrileriyle incelenecek.
- Sınıf ağırlıkları yalnız eğitim sayılarından hesaplanacak. Sınıf skorları klinik olasılık olarak sunulmayacak.
- Uygulamaya yüklenen görüntü ile çevrimdışı hazırlanan aynı görüntünün aynı girdiyi ve tahmini üretmesi bir kabul testi olacak.
- Hata mesajları, model yükleme, sonuç özeti ve grup iş bölümü eklenerek uygulama hedefi somutlaştırılıyor.

## Teslimden önce senin tamamlayacağın noktalar

1. Yazar adları, gerçek grup büyüklüğü, bölüm, üniversite ve öğrenci numaralarını değiştir. Dört isim yer tutucu; gerçek ekip bilgisi uydurulmadı.
2. Veri setinin öğretmenin yasaklı listesinde bulunmadığını belge üzerinden doğrula. Bu belgeyi görmeden onay veremeyiz.
3. Altı haftalık göreli iş planını gerçek ders takvimine ve ekip üyelerine uyarla.
4. Dersin özel sayfa sınırı, şablon veya dil talebi varsa son sürümü ona göre kontrol et.
5. Çalışma pediatrik veri etiketlerini sınıflandıracak. Yetişkin görüntülerinde veya klinik etken tanısında doğrulanmış bir sistem gibi sunma.

## Kaynak kontrol notları

- IEEE/Overleaf şablon bilgisi: https://www.overleaf.com/org/ieee
- MATLAB CLAHE parametre tanımı: https://www.mathworks.com/help/images/ref/adapthisteq.html
- MATLAB Gaussian filtre: https://www.mathworks.com/help/images/ref/imgaussfilt.html
- Veri seti: https://www.kaggle.com/datasets/paultimothymooney/chest-xray-pneumonia
- Radyografiden etken ayrımının sınırı: Swingler, Clinical Pediatrics, 2000; özet: https://www.ncbi.nlm.nih.gov/books/NBK68287/

Bu paket dokümantasyon düzenlemesidir. MATLAB kodu veya veri seti değişmedi, eğitim çalıştırılmadı. Proposaldaki ayarlar ileriye dönük tasarım önerileridir; mevcut kodun yeniden çalıştırıldığı veya bunlarla doğrulandığı anlamına gelmez.
