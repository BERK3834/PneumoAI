# V3.1 R2 — Son sürüm ve devam noktası

Bu sürüm Statistics kurulumu sonrası SVM doğrulamasını tamamlamak için oluşturuldu. Eski V31_GUNCEL ve ZIP korunur. Artık kullanacağınız klasör V31_R2_GUNCEL.

## Sonraki oturum
Kurulumu yeniden yapma. Önce raporları incele; tam deney için PowerShell:

    Set-Location 'C:\Users\ASUS\Desktop\PneumoAI_TEST\V31_R2_GUNCEL'
    .\Calistir_V31.ps1 -Mode full -Device gpu

Bu uzun işlem bu teslim sırasında başlatılmadı. Dört model ailesi/koşulu: GLCM+SVM referansı ve üç derin aday (ResNet18 enhanced, ResNet50 enhanced, ResNet50 baseline). 40 referans maske henüz çizilmedi; maske kapısı olmadan ROI deneyi yok. Maskeler tamamlanıp kapıyı geçince -Masks 'MASKE_KLASORU' ile dördüncü derin aday eklenir. Full çıktısı yeni klasöre yazılır.

Mevcut referans listesi:
C:/Users/ASUS/Documents/ChatGPT/BIOMEDİCA-PROJESİ/PneumoAI_Surumler/ortak/v31_masks_20261216

Maske çizim, ikinci kişi kontrolü ve değerlendirme adımları README_TR.md içinde. Tam deney sonuçları ve V4 arayüz sonraki çalışma. Eski V3 nihai modeliyle yeni V3.1 pilot modellerini karıştırma.

verify_statistics_v31 fonksiyonu ayrı SVM kontrolüdür; daha önce doğrulanmış GPU eğitimini tekrarlamadan çalışır. Çıktı summary.json içinde gerçek doğrulama durumu tutulur. Test setinden görüntü okumaz.
