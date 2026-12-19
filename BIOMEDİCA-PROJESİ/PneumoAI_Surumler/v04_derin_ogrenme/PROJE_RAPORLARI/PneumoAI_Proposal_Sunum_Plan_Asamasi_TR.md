# PneumoAI | Proje Önerisi ve Sunum Planı

Veri seti seçimine dayalı öneri metni • 13 Aralık 2026
Grup üyeleri: [Ad Soyad – Öğrenci Numarası]
Kurum / bölüm: [Doldurulacak]
Bu Türkçe içerik taslağı, IEEE (Institute of Electrical and Electronics Engineers; Elektrik ve Elektronik Mühendisleri Enstitüsü) konferans şablonuna aktarılmak üzere hazırlanmıştır. Nihai şablon biçimlendirmesi ve yazar bilgileri teslimden önce tamamlanacaktır.

# Önerilen başlık

Göğüs Röntgenlerinde Normal, Bakteriyel ve Viral Pnömoni Sınıflandırması için MATLAB Tabanlı Derin Öğrenme Yaklaşımı

# Özet / Abstract

Bu projede, göğüs röntgenlerini Normal, Bakteriyel Pnömoni ve Viral Pnömoni olarak sınıflandırmayı hedefleyen bir MATLAB masaüstü uygulaması önerilmektedir. Seçilen Kaggle Chest X-Ray Images (Pneumonia) veri seti üzerinde veri denetimi, oran koruyan boyutlandırma ve üç farklı ön işleme yaklaşımı uygulanacaktır. Önceden eğitilmiş ResNet-18 ve ResNet-50 ağları transfer öğrenme ile uyarlanacak; adaylar aynı eğitim ve doğrulama bölünmesinde karşılaştırılacaktır. Model seçimi doğrulama verisine dayanacak ve seçilen model ayrılmış test kümesinde değerlendirilecektir. Beklenen çıktı, görüntü yükleme, sınıf tahmini ve sonuç açıklaması sağlayan bir araştırma prototipidir.

# I. Problem tanımı ve araştırma sorusu

Proje, göğüs röntgenlerinin seçilen veri setindeki üç etikete göre otomatik sınıflandırılması problemini ele alacaktır. Araştırma sorusu, ön işleme yönteminin ve ağ derinliğinin üç sınıflı başarıya ve hesaplama maliyetine etkisi olacaktır. Bakteriyel ve viral etiketlerin görüntülerden öğrenilebilirliği deneysel olarak incelenecek; kesin ayrım veya klinik tanı başarısı önceden varsayılmayacaktır.

# II. Seçilen veri seti

Kaggle üzerinde Paul Mooney tarafından sunulan Chest X-Ray Images (Pneumonia) veri seti seçilmiştir [1]. Kaynak, pediatrik göğüs röntgenleri içermektedir. NORMAL klasörü normal örnekleri, PNEUMONIA klasörü pnömoni örneklerini barındırır. Bakteriyel ve viral alt etiketler özgün dosya adlarından okunacak ve denetlenecektir. Eksik veya belirsiz alt etiketlere yeni sınıf uydurulmayacaktır. Sınıf sayıları, bozuk dosyalar ve tekrarlar veri hazırlığı sırasında raporlanacaktır. Pediatrik veri üzerinde geliştirilecek modelin yetişkin görüntülerine genellenebilir olduğu kabul edilmeyecektir.

# III-A. Veri hazırlama ve bölünme

Görüntülerin okunabilirliği, etiket tutarlılığı ve aynı piksel içeriğine sahip kopyalar kontrol edilecektir. Yakın benzerlik taraması inceleme adayları oluşturacaktır. Orijinal test üyeliği korunacak; geliştirme verisinin yaklaşık yüzde 20’si sınıf oranlarını ve mümkün olduğunca dosya gruplarını koruyan doğrulama kümesine ayrılacaktır. Eğitim ve doğrulama gruplarının çakışması önlenmeye çalışılacaktır. Dosya adından türetilen grup bilgisi doğrulanmış hasta kimliği olarak sunulmayacaktır. Tüm modeller aynı bölünmeyi kullanacaktır.

# III-B. Boyutlandırma, normalizasyon ve padding

Görüntüler gri tona dönüştürülecek ve yoğunluklar kaynak bit derinliğine göre [0,1] aralığına ölçeklenecektir. En-boy oranı korunarak 224×224 sınırına boyutlandırılacak, kalan alan merkezlenmiş sıfır padding (kenar doldurma) ile tamamlanacaktır. Böylece anatominin kareye zorla esnetilmesi önlenecektir. Küçültmede antialiasing (örnekleme kaynaklı bozulmayı azaltma) kullanılacaktır. Kare doldurma filtrelerden sonra uygulanacak; ağ girdisinde gri görüntü üç kanala kopyalanacaktır.

# III-C. Ön işleme karşılaştırması

Üç kol planlanmaktadır: (1) baseline, yani ek kontrast veya yumuşatma filtresi olmayan temel işlem; (2) CLAHE (Contrast-Limited Adaptive Histogram Equalization; kontrastı sınırlı uyarlamalı histogram eşitleme); (3) CLAHE ardından Gaussian (Gauss) yumuşatma. Yerel kontrast artırımı düşük kontrastlı ayrıntıları görünür kılabilir; ancak gürültüyü de artırabilir. Gauss filtresi gürültüyü azaltabilir, fakat ince ayrıntıları silebilir. Başlangıç adayları CLAHE için 0.01 kırpma sınırı ve 8×8 bölge, Gauss filtresi için sigma=0.5 pikseldir. Filtrenin replicate sınırı kenar piksellerini tekrarlayacak; bu işlem kareye sıfır doldurmadan ayrı olacaktır. Parametrelerin üstünlüğü önceden iddia edilmeyecektir.

# III-D. Segmentasyon yaklaşımı

Temel akışta tüm göğüs röntgeni kullanılacaktır. Veri setinde doğrulanmış akciğer maskeleri bulunmadığı için zorunlu segmentasyon eklenmesi planlanmamaktadır. Bu tercih, hatalı akciğer sınırlarının sınıflandırmaya ek hata taşımasını ve proje kapsamının gereksiz büyümesini önleyecektir. Güvenilir maske kaynağı ve doğrulama olanağı sağlanırsa akciğer bölgesi çıkarımı ek deney olarak değerlendirilebilecektir. Segmentasyon başarısı ölçülmeden başarılı bir akciğer ayrımı iddia edilmeyecektir.

# III-E. Özellik çıkarımı ve olası modeller

CNN (Convolutional Neural Network; evrişimli sinir ağı) yapıları görüntü özelliklerini eğitim sırasında öğrenecektir; temel deney için elle tasarlanmış özellik çıkarımı zorunlu olmayacaktır. ResNet (Residual Network; artık bağlantılı ağ) ailesinin ResNet-50 modeli ana aday, ResNet-18 modeli daha düşük hesaplama maliyetli karşılaştırma olacaktır [2]. ImageNet üzerinde öğrenilmiş ağırlıklar üç sınıflı göreve uyarlanacaktır. Ağ derinliğinin tek başına daha iyi başarı garantilemediği kabul edilecek; nihai seçim doğrulama sonuçlarına dayanacaktır. İki mimari ve üç ön işleme yöntemi toplam altı deney oluşturacaktır.

# III-F. Önerilen eğitim ayarları

Başlangıç eğitim bütçesi aday başına 10 epoch (eğitim verisi üzerinden geçiş), 8 görüntülük mini-batch (küçük eğitim grubu) ve 0.0001 öğrenme oranı olacaktır. Adam (Adaptive Moment Estimation; uyarlamalı moment kestirimi) iyileştiricisi kullanılacak ve ağın öğrenilebilir parametreleri ince ayarlanacaktır. Sınıf dengesizliği için yalnız eğitim kümesinden hesaplanan sınıf ağırlıklı çapraz entropi değerlendirilecektir. Ağırlık w_c=N/(3n_c) olacaktır; N toplam eğitim örneği, n_c ilgili sınıfın örnek sayısıdır. Yalnız eğitimde ±5 derece döndürme ve ±4 piksel kaydırma planlanacaktır. Doğrulama ve testte rastgele veri artırma uygulanmayacaktır.

# IV. Metodoloji ve iş akışı

Seçilen veri seti → okunabilirlik ve etiket denetimi → tekrar incelemesi → sabit eğitim/doğrulama/test ayrımı → üç ön işleme kolu → ResNet-18 ve ResNet-50 eğitimi → doğrulama ile model seçimi → seçimin sabitlenmesi → test değerlendirmesi → MATLAB uygulamasına entegrasyon. Veri artırma ve sınıf ağırlıkları yalnız eğitim verisine dayanacaktır. Yeni yüklenen görüntüye seçilen modelle aynı ön işleme uygulanacaktır.

# V. Değerlendirme planı

Temel seçim ölçütü makro F1 olacaktır. F1, precision (kesinlik) ve recall (duyarlılık) değerlerinin harmonik ortalamasıdır; makro ortalama üç sınıfa eşit ağırlık verir. Testte genel doğruluk, sınıf başına kesinlik, duyarlılık ve F1, makro F1, dengeli doğruluk ve karışıklık matrisi raporlanacaktır. Model seçimi test sonucuna göre değiştirilmeyecektir. Eğitim süresi ve model boyutu uygulanabilirlik açısından karşılaştırılacaktır. Kopyaların etkisi için gerekirse özgün test ile tekilleştirilmiş alt küme sonuçları ayrı verilecektir. Başarı yüzdesi proje başlamadan taahhüt edilmeyecektir.

# VI. Beklenen çıktı ve sınırlılıklar

Beklenen çıktı, kullanıcının röntgen yükleyebildiği, işlenmiş görüntüyü görebildiği ve Normal/Bakteriyel/Viral sınıf skorlarını inceleyebildiği MATLAB masaüstü prototipidir. Görüntü kalitesi uyarıları, öncesi-sonrası görünümü ve dışa aktarılabilir sonuç özeti planlanacaktır. Grad-CAM (Gradient-weighted Class Activation Mapping; gradyan ağırlıklı sınıf etkinleştirme haritası) uygulanabilirlik doğrulanırsa açıklama özelliği olarak değerlendirilecektir; bu harita lezyon sınırı veya nedensel açıklama sayılmayacaktır. Model skorları doğrulanmış klinik olasılıklar olarak sunulmayacaktır. Etiket güvenilirliği, sınıf dengesizliği, pediatrik kaynak ve hasta kimliği belirsizliği raporlanacaktır.

# VII. Grup iş planı

Çalışma bireysel yürütülmeyecektir. Grup üyeleri arasında veri denetimi ve ön işleme; model eğitimi ve değerlendirme; uygulama entegrasyonu ve raporlama görevleri paylaşılacaktır. Üye sayısına göre görevler birleştirilebilecek, deney sonuçları ve nihai metin tüm grup tarafından gözden geçirilecektir. Aşamalar: veri denetimi → kontrollü model deneyleri → uygulama ve entegrasyon testleri → rapor ve sunum.

# Kaynaklar

[1] P. Mooney, Chest X-Ray Images (Pneumonia), Kaggle. https://www.kaggle.com/datasets/paultimothymooney/chest-xray-pneumonia
[2] K. He, X. Zhang, S. Ren ve J. Sun, “Deep Residual Learning for Image Recognition,” CVPR, 2016. https://doi.org/10.1109/CVPR.2016.90
[3] MathWorks, imagePretrainedNetwork documentation. https://www.mathworks.com/help/deeplearning/ref/imagepretrainednetwork.html

# SUNUM PLANI | 7 dakika + 3 dakika soru-cevap

Sunum yalnız problem, veri seti, önerilen metodoloji ve değerlendirme planını aktaracaktır. Geçmiş çalışmalar, deney sonuçları, sürüm numaraları ve tamamlanan işlemler sunuma dahil edilmeyecektir.

# Slayt 1 — Problem ve amaç | 45 saniye

Ekranda: proje başlığı, grup üyeleri, üç hedef sınıf.
Konuşma: “Bu projede göğüs röntgenlerini normal, bakteriyel pnömoni ve viral pnömoni olarak sınıflandırmayı hedefleyen bir MATLAB uygulaması geliştirmeyi öneriyoruz. Ön işleme yöntemlerinin ve ağ derinliğinin sonuçlara etkisini kontrollü deneylerle inceleyeceğiz.”

# Slayt 2 — Veri seti | 60 saniye

Ekranda: Kaggle kaynak bağlantısı, klasör yapısı, üç sınıfın nasıl oluşturulacağı.
Konuşma: “Chest X-Ray Images (Pneumonia) veri setini seçtik. Normal etiketini klasörlerden, bakteriyel ve viral alt etiketleri özgün dosya adlarından okuyacağız. Önce dosyaları ve etiketleri denetleyeceğiz. Pediatrik kaynak nedeniyle yetişkinlere genelleme iddiasında bulunmayacağız.”

# Slayt 3 — Veri denetimi ve bölünme | 60 saniye

Ekranda: denetim → eğitim/doğrulama/test şeması.
Konuşma: “Bozuk dosyaları, kopyaları ve etiket çatışmalarını araştıracağız. Orijinal testi koruyacağız; geliştirme verisinden yaklaşık yüzde 20 doğrulama ayıracağız. Benzer dosya gruplarının bölünmeler arasında karışmasını önlemeye çalışacağız. Tüm adaylar aynı bölünmeyi kullanacak.”

# Slayt 4 — Ön işleme ve segmentasyon | 75 saniye

Ekranda: gri ton → oran koruyan 224×224 → üç ön işleme kolu.
Konuşma: “Anatomiyi esnetmemek için en-boy oranını koruyup boş alanı dolduracağız. Temel işlem, CLAHE ve CLAHE artı Gauss filtresini karşılaştıracağız. Kontrast artırma ayrıntıları güçlendirebilir; yumuşatma bazı ayrıntıları silebilir. Bu nedenle etkilerini ölçmek istiyoruz. Doğrulanmış maskeler olmadan temel akışa segmentasyon eklemeyeceğiz.”

# Slayt 5 — Özellikler, modeller ve eğitim | 75 saniye

Ekranda: iki ağ × üç yöntem = altı aday.
Konuşma: “Evrişimli ağlar özellikleri doğrudan öğrenecek. ResNet-50 ana adayımız, ResNet-18 daha hafif karşılaştırmamız olacak. Transfer öğrenme kullanacağız. Sınıf dengesizliğini eğitimden hesaplanan ağırlıklarla ele alacağız. Veri artırmayı yalnız eğitim kümesine uygulayacağız.”

# Slayt 6 — Değerlendirme | 60 saniye

Ekranda: doğrulama ile seçim → tek seçilmiş modelde test; makro F1 ve karışıklık matrisi.
Konuşma: “Sınıfları eşit önemsemek için temel seçim ölçütümüz makro F1 olacak. Ayrıca sınıf başına kesinlik ve duyarlılığı raporlayacağız. Test kümesini seçim amacıyla kullanmayacağız. Başarı yanında eğitim süresini ve model boyutunu da karşılaştıracağız.”

# Slayt 7 — Beklenen uygulama ve iş planı | 45 saniye

Ekranda: görüntü yükle → işle → üç sınıf skorunu göster → sonuç özeti.
Konuşma: “Nihai hedefimiz çalışan bir MATLAB masaüstü prototipi. Veri hazırlama, model deneyleri ve uygulama entegrasyonu grup içinde paylaşılacak. Çıktılar araştırma amaçlı sunulacak; klinik tanı iddiası taşımayacak. Yedi dakikalık anlatımdan sonra üç dakika soru-cevap ayıracağız.”

# Teslim kontrolü

Proposal resmi IEEE konferans şablonuna aktarılacak; tüm grup üyeleri eklenecek. Veri kaynağı açıkça belirtilecek. Seçilen veri setinin dersin yasaklı listesinde bulunmadığı özgün belge üzerinden teyit edilecek. Sunum prova edilerek 7 dakikanın altında tutulacak. Gelecek zamanlı ifadeler korunacak; sonuç tablosu veya geçmiş deney skoru eklenmeyecek.