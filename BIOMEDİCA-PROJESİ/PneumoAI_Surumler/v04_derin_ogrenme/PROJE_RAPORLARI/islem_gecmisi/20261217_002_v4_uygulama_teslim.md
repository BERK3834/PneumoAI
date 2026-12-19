# V4 MATLAB uygulaması ve maske inceleme aracı teslim edildi

Tarih: 17 Aralık 2026

## Yapılan işlem

## 17 Aralık 2026 — V4 uygulaması teslim; insan referans maskeleri bekliyor

V4 kaynak Kaggle_UcSinif/v4_uygulama; masaüstü Desktop/PneumoAI_TEST/V4_GUNCEL; ZIP PneumoAI_Kaggle_V4_20261217.zip.49dosya88130927bayt;ZIP CRC/üye SHA ve masaüstü SHA PASS. ZIP SHA256 90508dda519035baf2fb3d767f964018df6c855091954b022c3a32bcc1eed588. Model dahil: V3.1 doğrulama seçimi ResNet50 baseline, modelSHA67da9f516756f37d488b0144f37174bd2d38cb7b68829caa0b59ecdd593f5f51. Veri seti kopyalanmadı.

Uygulama: görüntü yükleme, orijinal/model girdisi,üç skor,Grad-CAM orijinal koordinata dönüş,deneysel maske,görüntü özellikleri,HTML/JSON/PNG dışa aktarım. Referansları ikinci kişinin40görüntü gezerek kontrol etmesi için review_masks_v4. Eski ön işleme aynıhashlerle kullanılıyor. Baseline tahmininde segmentasyon yok. MATLAB batch testexit0: gerçek validation görüntüsünde tahmin eşitliği,Grad-CAM,export,bozuk dosya/hash/üzerine yazma korumaları,görünmez UI kurulumu. Ekran kontrolü yapılmadı; manuel tıklama/görsel yerleşim kullanıcı kontrolünde. Statik1ALIGN ve5NOCOMMA biçim uyarısı;PowerShell parsePASS.

İnsan işi bitmedi:40referans maske sayısı0. Kullanıcı V4_GUNCEL/Calistir_V4.ps1 -Mode masks ile çizer; -Mode review ikinci kişi incelemesi; evaluate_masks_v31 ileDicekapısı. Otomatik maskeler referans sayılmaz. Kapı geçerse sonraki V3.1 ROI deneyi; aksi halde segmentasyon başarısızlıkları raporlanır. Uygulama -Mode app ile şimdi açılabilir. MASKE_ADIMLARI_TR.md ve README_TR.md adımları içerir. V4 teslimi segmentasyon doğrulaması veya klinik doğrulama tamamlandı demek değildir. Yeni eğitim/test seti değerlendirmesi yapılmadı.

## Doğrulama ve kanıt

v4_checks_20261217.log exit0 ve ortak/v4_checks_20261217/summary.json; v4_static_20261217.txt; PowerShell parse;v4_package_verification_20261217.json;masaüstü tüm hashlerPASS. Grad-CAM MathWorks belgesiyle API doğrulandı.

## Açık kalanlar

40 manuel referans ve ikinci kontrol,Dice/ROI değerlendirmesi,gerektiğinde ROI deneyi. Arayüzün görünür manuel tıklama testi kullanıcıda. Klinik doğrulama ve hasta kimliği sınırlamaları sürüyor.

## Sonraki adım

Kullanıcı V4_GUNCEL içinde Calistir_V4.ps1 -Mode app; ardından -Mode masks/-Mode review ve evaluate_masks_v31. Ekran devralınmayacak.

