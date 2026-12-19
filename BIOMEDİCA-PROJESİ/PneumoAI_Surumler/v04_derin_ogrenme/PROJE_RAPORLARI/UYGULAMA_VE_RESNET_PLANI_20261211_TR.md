# Güncel uygulama ve derin öğrenme planı — 11 Aralık 2026

Ana hedef: Kullanıcının yüklediği göğüs röntgenine Normal / Bacterial / Viral sınıf tahmini üreten çalışan MATLAB masaüstü uygulaması. Ön işleme karşılaştırması bu hedefi destekleyen deneydir. Klinik kesin tanı veya yetişkin/dış merkez genellemesi iddia edilmez.

ResNet-18 ve ResNet-50 derin öğrenme CNN mimarileridir; 18/50 yazılım sürümü değil ağ derinliğidir. ResNet-50 ana geliştirme adayı, ResNet-18 hafif referans modelidir. Nihai uygulama modeli validation macro-F1, sınıf recall değerleri ve ölçülen çıkarım süresiyle seçilecek; ResNet-50'nin daha iyi olduğu peşinen kabul edilmeyecek.

V2.1 kodu/ZIP ve 5377 kaynaklı mevcut veri korunur. V3 için önerilen deney matrisi: 2 mimari x 3 ön işleme (baseline, CLAHE, CLAHE+Gaussian), sabit train/validation/test manifesti. Her mimaride aynı ön işleme kolları için aynı eğitim protokolü; mimariler arasında ortak pilot bütçesi ve eşit ayar arama hakkı. İlk kısa pilot eğitim kapasitesini doğrular, nihai model kararını tek başına vermez. Olanak varsa finalistler üç seed ile tekrarlanır. Model ve ön işleme validation üzerinde kilitlendikten sonra test değerlendirilir; test ile model seçilmez.

V3: Parallel Computing Toolbox kurulum/lisans ve gerçek GPU kullanılabilirliği; ResNet-18/50 destek paketleri ve ağırlık yükleme kontrolü; üç sınıfa transfer öğrenme; kayıtlı model, sınıf sırası ve ön işleme konfigürasyonu; doğrulama ve son test metrikleri.
V4: MATLAB uygulamasında görüntü seçme, ön işleme önizlemesi, üç sınıf skoru, baskın sınıf, Grad-CAM ve sonuç dışa aktarma. Skorlar kalibre klinik olasılık değildir; Grad-CAM segmentasyon değildir. Geçersiz dosya kontrolü, akciğer dışı görüntüleri güvenilir biçimde saptamakla karıştırılmaz.
V5: Tek görüntü ve toplu değerlendirme tutarlılığı, kaydedilmiş modelin yeniden yüklenmesi, kullanıcı testi, paket ve teknik rapor.

MATLAB güncel yaklaşımı: imagePretrainedNetwork / dlnetwork / trainnet. ResNet-18 ve ResNet-50 için 224x224 giriş. [0,1] PNG okumasından modelin beklediği ölçeğe dönüşüm ve ağın kendi normalizasyonu tek bir ortak eğitim/tahmin fonksiyonuyla yönetilecek; çift normalizasyon yapılmayacak.

Mevcut durum: Deep Learning ve Image Processing kurulu; Parallel Computing lisans hakkı görünüyor ama ürün kurulu değil. Windows RTX 4060 Laptop GPU bildiriyor, MATLAB GPU çalışması ölçülmedi. Hazır ağırlıklar yüklenmedi. Bu plan güncellemesinde kurulum/eğitim/test başlatılmadı.

Kaynaklar:
https://www.mathworks.com/help/deeplearning/ref/imagepretrainednetwork.html
https://www.mathworks.com/help/deeplearning/ug/pretrained-convolutional-neural-networks.html
https://www.mathworks.com/help/deeplearning/ug/transition-trainnetwork-seriesnetwork-and-dagnetwork-code-to-dlnetwork-workflows.html
