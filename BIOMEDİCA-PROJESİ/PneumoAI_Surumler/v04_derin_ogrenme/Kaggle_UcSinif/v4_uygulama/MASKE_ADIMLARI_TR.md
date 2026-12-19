# 40 referans maskeyi tamamlama

Hazır liste:
C:/Users/ASUS/Documents/ChatGPT/BIOMEDİCA-PROJESİ/PneumoAI_Surumler/ortak/v31_masks_20261216

Bu listede40 eğitim görüntüsü var:20development,20control. Tüm maskeler henüz eksik. Test seti kullanılmadı. Listeyi değiştirme, kolay görüntülerle değiştirme. Birinci kişi iki akciğer alanını çizer, ikinci kişi orijinalle karşılaştırır. Öğrenci referansı olduklarını raporda belirtin.

1. PowerShell:

    Set-Location 'C:\Users\ASUS\Desktop\PneumoAI_TEST\V4_GUNCEL'
    .\Calistir_V4.ps1 -Mode masks

2. Açılan görüntüde ilk akciğer alanının çevresini çokgen noktalarıyla çiz; çift tıklayarak bitir. İkinci akciğeri de çiz ve çift tıkla. İki alanın birleşimi maskedir. Sınır belirsizse ekip/hoca ile kontrol edin; belirsizliği saklamayın.
3. Kaydet: mevcut maskeyi kaydeder ve sonraki görüntü gelir. Dur: çizimi keser; aynı komut kaydedilmeyen ilk görüntüden devam eder. Tekrar: bu görüntüyü kaydetmeden durur; komutu tekrar açıp yeniden çizersin.
4.40 dosya tamamlanınca ikinci kişi:

    .\Calistir_V4.ps1 -Mode review

Bu inceleme ekranı otomatik algoritma tahminlerini göstermez; insan maskesi ve orijinali gösterir. Önceki/Sonraki ile gez; her birinde 'Bu referansı kontrol ettim' işaretle. Hatalıysa onay verme; kilitlenmeden önce ilgili maskeyi ekip düzeltsin. Bütün40 kontrol edilince ikinci kişi onayı düğmesi açılır. Çizen ve kontrol eden farklı gerçek kişi adlarını girin. Referans hashleri kilitlenir.
5. MATLAB Command Window (PowerShell değil):

    r=evaluate_masks_v31('C:/Users/ASUS/Documents/ChatGPT/BIOMEDİCA-PROJESİ/PneumoAI_Surumler/ortak/v31_masks_20261216')

mask_metrics.csv ve mask_evaluation.json oluşur. Passed=1 olduğunda önceden belirlenmiş proje kapısı geçilmiştir. Passed=0 ise hatalar raporlanır; tam görüntü sınıflandırıcı kullanılmaya devam eder. Kontrol sonuçları görüldükten sonra aynı20control üzerinde eşik ayarı yapma.

Dice iki maskenin örtüşmesini ölçer. IoU (Intersection over Union; kesişim/birleşim) diğer örtüşme ölçüsüdür. Kapı: kontrol medyanDice≥.80; en az18/20örnekte kutu akciğer piksellerinin≥%95'ini korumalı; sınıf başına en çok1fallback. Bunlar klinik standart değildir. Güncel örneklerde ölçülmeden başarı sayılmaz.

Kapı geçerse sonraki oturumda mevcut V3.1 eğitim motoruna -Masks ile liste verilip ROI (Region of Interest; ilgi bölgesi) deneyi yapılabilir. Bu uzun deney bu teslim sırasında başlatılmadı; yeni model yalnız doğrulama sonuçlarıyla seçilecek.
