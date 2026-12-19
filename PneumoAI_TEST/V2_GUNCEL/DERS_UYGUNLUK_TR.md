# Ders koşulları ve veri kaynağı — 1 Aralık 2026

Mahmut Büyükbaş'ın EE3005 duyurusunda: yasak listesinde bulunmama,
erişilebilirlik/deneye yeterlilik ve özgün kaynak bağlantısı isteniyor.
Yerel Medical Dataset Resources.pdf (2 sayfa, 30 yasaklı giriş) okundu.
Seçilen tam Kaggle adresi yasak listesinde bulunmuyor; Kaggle kaynak platformu öneriliyor.
Bu tespit öğretim üyesinin bireysel onayı anlamına gelmez. Aynı yasaklı veriyi başka
adres üzerinden kullanmak kabul edilebilir sayılmamıştır; karışık COVID/NIH derlemeleri kullanılmaz.

Seçilen indirme bağlantısı: https://www.kaggle.com/datasets/paultimothymooney/chest-xray-pneumonia
Asıl veri yayını: https://data.mendeley.com/datasets/rscbjbr9sj/2
DOI: 10.17632/rscbjbr9sj.2
Kermany, Zhang, Goldbaum (2018), Labeled Optical Coherence Tomography (OCT) and Chest X-Ray Images for Classification.
Çalışma: Kermany et al., Identifying Medical Diagnoses and Treatable Diseases by Image-Based Deep Learning, Cell (2018), doi:10.1016/j.cell.2018.02.010.
Asıl kaynağın lisansı: CC BY 4.0. Atıf korunmalı; üretilen resize/CLAHE türevleri raporda belirtilmeli.
Bu projede yalnız chest X-ray alt kümesi kullanılacak; OCT görüntüleri kullanılmayacak.

Kaggle web sayfası açıldı ancak otomatik metin görünümü boş döndü. Bu nedenle
bu oturumda indirme ve arşiv erişimi doğrulanmış sayılmıyor. Kullanıcı Kaggle hesabıyla
indirecek. Yayın ve örnek çalışmalar yaklaşık 5.8 bin görüntü bildiriyor; kesin sayı
sürüm/ayna farklılıkları nedeniyle gerçek arşivden hesaplanacak, beklenen sayıya zorlanmayacak.
Ön yeterlilik: üç sınıf içerdiği dosya adları ve yayımlanmış deneyle destekleniyor;
kesin yeterlilik v1 sonrası sınıf/grup sayıları ve kalite incelemesiyle belirlenecek.

Üçlü etiket uygulaması örneği:
https://github.com/annaallayioti/chest-xray-pneumonia-classification
Bu kaynak Python'dur, MATLAB hazır paket olduğu iddia edilmez. Kod yeniden yazıldı.
Normal / bacteria / virus dosya adları kaynak etiketi kabul edilir; bağımsız tıbbi
etiket doğrulaması yapılmadı. Görüntüde görülen örüntüden araştırma sınıflandırması
planlanıyor. Çocuk görüntülerinden geliştirilecek model yetişkin veya farklı hastane
röntgenlerine doğrulanmış sayılmaz; kişisel görüntü için klinik tanı/tedavi çıkarımı yapılmaz.

Belgedeki Mendeley genel olarak ayrı bir önerilen platform maddesi değildir;
önceki sohbetin bu yöndeki ifadesi düzeltilmiştir. Buradaki kaynak-platform uygunluğu
PDF'de açıkça yazan Kaggle üzerinden kurulmaktadır.
