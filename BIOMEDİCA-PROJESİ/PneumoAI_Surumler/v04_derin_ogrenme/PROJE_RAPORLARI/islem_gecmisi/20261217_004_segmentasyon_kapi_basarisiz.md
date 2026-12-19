# Segmentasyon kontrol kapısı geçilmedi

Tarih: 17 Aralık 2026

## Yapılan işlem

17 Aralık 2026 maske değerlendirmesi:40referans mevcut,20control üzerinde Passed=false,MedianDice=0. Normal6/6fallbacksiz(Dice .843–.863);Bacterial5/6fallback;Viral6/8fallback. Toplam11/20fallback;kod bu durumlarda Dice/IoU0 atar,medyan bu yüzden0. Retention18/20,11tamgörüntü fallbackini içerir;gerçek9kırpmadan7si≥%95retention. Bu nedenle18/20 başarılı segmentasyon demek değildir. İki viral kırpma retention .8473 ve .7574. ROI üretimde açılmayacak;V4baseline tamgörüntü devam. reference_review.json var ve iki farklı ad kayıtlı fakat kullanıcı önce ikinci kişi olmadığını söylediğinden bağımsız insan incelemesi doğrulanmış sayılmaz;sonuçlar ön değerlendirme olarak kaydedilir. Kontrol maskeleri görüldü;aynı20kontrole göre eşik ayarlanmaz.

## Doğrulama ve kanıt

mask_evaluation.json,mask_metrics.csv20control satırı ve review kaydının varlığı okundu. Referans anatomik doğruluk onayı verilmedi;MATLAB tekrar çalıştırılmadı.

## Açık kalanlar

Gerçek ikinci kişi kontrolünün teyidi. ROI kapısı başarısız;bağımsız referans niteliği henüz doğrulanmadı.

## Sonraki adım

Tam görüntü modeliyle devam;segmentasyon olumsuz sonucunu raporla;ikinci insan kontrolünü teyit et. Kontrol setinde eşik optimizasyonu yapma.

