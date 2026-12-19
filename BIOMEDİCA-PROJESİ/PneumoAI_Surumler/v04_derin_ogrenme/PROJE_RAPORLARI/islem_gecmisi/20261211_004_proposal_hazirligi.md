# V2.1 kullanıcı test rehberi ve proposal metodolojisi hazırlandı

Tarih: 11 Aralık 2026

## Yapılan işlem

V2.1 README ve son doğrulama raporu okundu. Kullanıcı için ayrı sentetik test/gerçek veri komutları, beklenen çıktı ve IEEE proposal başlıkları hazırlandı. Kermany, ResNet, Grad-CAM ve Zech kaynakları çevrimiçi araştırıldı. Plan: sabit split, üç ön işleme kolu, ResNet-18 ana aday, isteğe bağlı doku özellikleri/SVM, validation macro-F1 seçimi; segmentasyon masksiz veride zorunlu değil ve ek deney olarak ele alınacak.

## Doğrulama ve kanıt

Mevcut README komutları ve önceki gerçek sonuçlar esas alındı; bu işlemde MATLAB yeniden çalıştırılmadı. Kaynaklar: doi.org/10.1016/j.cell.2018.02.010; doi.org/10.1109/CVPR.2016.90; doi.org/10.1109/ICCV.2017.74; journals.plos.org/plosmedicine/article?id=10.1371/journal.pmed.1002683. IEEE konferans şablonu yönlendirmesi doğrulandı.

## Açık kalanlar

Grup üyeleri, öğretmenin sayfa sınırı, kesin takvim ve yasak veri seti listesinin güncel onayı eksik. Yeni model eğitilmedi. Segmentasyon, SVM ve Grad-CAM öneridir; yapılmış sonuç olarak sunulmamalı.

## Sonraki adım

Kullanıcı V2.1 testini yapar; grup bilgileriyle proposal IEEE konferans şablonuna yerleştirilir. V3 uygulaması ayrıca istenir.

