# 6 Aralık 2026 — V2.1 son kontroller ve V3 deney hazırlığı

## Amaç

Tamamlanan V2 kullanıcı çıktısını tek aktif deney girdisi olarak kaydetmek, üretimde yaşanan disk sorununa koruma eklemek ve üç sınıflı model deneyinden önce kalan veri/protokol kararlarını netleştirmek. Bu plan eğitim başlatıldığı anlamına gelmez. Bugün yeni model uygulanmadı.

Aktif aday çıktı: `C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v2_kendim_20261205_153639_v2`.
Önceki referans: `C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v2_20261205`.
Kod: `C:/Users/ASUS/Desktop/PneumoAI_TEST/V2_GUNCEL`.

## Sıra

1. **Disk alanı koruması:** üretim başlamadan önce hedef diskin boş alanını ve çıktı için tahmini gereksinimi kontrol et; yetersizse PNG üretimine başlamadan anlaşılır hata ver. Var olan çıktıların üzerine yazmama kuralını koru. Kullanıcı onaylamadan dosya/uygulama silme.
2. **V1.1 açık maddeleri:** DHashMax ayarının mevcut V1 aday listesine etkisiz olması sorununu gider veya sınırını açık ve doğrulanabilir hâle getir. JPEG yeniden sıkıştırma, boyutlandırma, hafif dönüş, kontrast değişimi ve farklı görüntü yanlış pozitifleri için eksik denetim testlerini tamamla. Test performansıyla eşik ayarlama.
3. **Yakın benzerlik ve kalite protokolü:** 3.354 ayrıntılı skorlanmamış pHash çifti için devam hesabını ve insan incelemesi listesini planla/uygula. Yeni doğrulanmamış benzerlik yüzünden otomatik dışlama yapma. 2.802 kalite bayrağını klinik geçersizlik olarak yorumlama. Hasta kimliğinin bulunmadığı sınırlılığı koru.
4. **Model ortamı envanteri:** MATLAB sürümü, Deep Learning Toolbox lisansı, mevcut ResNet-18 destek paketi, RAM ve GPU durumunu salt okunur kontrol et. Gereksiz kurulum veya ücretli abonelik başlatma.
5. **V3 deney planı:** ana aday transfer öğrenmeli ResNet-18; uygun araçlar varsa özellik+SVM karşılaştırması. Önce tek baseline deneyinin ayarları ve validation ölçütü yazılı olarak sabitlensin. Sonraki üç ön işleme deneyinde aynı split ve karşılaştırılabilir eğitim ayarları kullanılsın. Orijinal624 ve ek618 test listesi model seçiminde kullanılmasın.

## Teslimler ve kabul koşulları

- V2.1 kodu/çalıştırma yönergesi, disk koruması ve ilgili test kanıtı.
- Veri incelemesi durum tablosu: doğrulanmış, şüpheli, henüz incelenmemiş ayrımı.
- Model ortamı raporu ve ilk deneyin yazılı ayarları.
- Tüm süreç ve son işlem raporlarının güncellenmesi.
- Model eğitimi ancak veri/protokol ve ortam kontrolü sonrası kullanıcıyla kararlaştırılan sonraki aşamada başlayacak. Başarı oranı veya klinik tanı garantisi verilmeyecek.

## Depolama kararı

İki tam V2 çıktısı birlikte yaklaşık1,84 GiB tutar. Kullanıcının kendi çıktısı doğrulandıktan sonra önceki referansı kaldırma/harici diske taşıma seçenekleri sunulabilir; otomatik silme yapılmaz. Büyük alan kazancı için oyunlar, kişisel videolar ve paket önbellekleri ayrı depolama raporunda listelenmiştir. Kullanıcı .git geçmişi ve Windows kurulum bileşenleri doğrudan temizlenecekler değildir.
