# V3 için gerekli manuel kurulum ve kontrol

Önce run_v3_preflight / Calistir_V3.ps1 -Mode check sonucundaki preflight.json dosyasına bak. Gerçek ortam sonucu SURUM_RAPORU_TR.md içinde ayrıca kaydedilir. Bu paket otomatik yazılım/ağırlık indirmez, ekran kontrolü almaz, ücretli deneme başlatmaz.

## Araç kutuları

MATLAB R2025b ve Image Processing Toolbox (görüntü işleme araç kutusu), Deep Learning Toolbox (derin öğrenme araç kutusu) gerekir. GPU (Graphics Processing Unit; grafik işlem birimi) ile eğitim için Parallel Computing Toolbox (paralel hesaplama araç kutusu) kurulumu ve gerçek cihaz kullanılabilirliği kontrol edilir. License testinin olumlu olması ürünün kurulu olduğunu tek başına göstermez.

1. MATLAB'ı kendin aç; Home sekmesindeki Add-Ons/Manage Add-Ons alanından kurulu ürünleri kontrol et.
2. Parallel Computing Toolbox eksikse mevcut lisansına bağlı MathWorks yükleyicisinde kurulumunu değiştirme/ürün ekleme yolunu kullan. Arayüz sürüme göre değişebilir. Yeni lisans, ödeme veya trial (deneme aboneliği) isteyen ekranda ilerleme; mevcut lisans kapsamını kontrol et.
3. Kurulum bittiğinde MATLAB'ı kapatıp yeniden aç. PowerShell'de `matlab -batch "disp(gpuDeviceCount('available'))"` ile kontrol et. Fonksiyon bulunamıyorsa araç kutusu hâlâ kullanılamıyor; sayı 0 ise sürücü/cihaz uyumluluğu araştırılmalı. 0 değerini kodla atlama.

## Önceden eğitilmiş model ağırlıkları

MATLAB Add-Ons/Get Add-Ons içinde aşağıdaki MathWorks paketlerini ara:

- Deep Learning Toolbox Model for ResNet-18 Network.
- Deep Learning Toolbox Model for ResNet-50 Network.

ResNet (Residual Network; artık bağlantılı ağ) fonksiyon dosyasının bulunması ImageNet (geniş doğal görüntü veri seti) ağırlıklarının kurulu olduğunu kanıtlamaz. Model paketi kurulumu MATLAB/araç kutusu lisansının yerini tutmaz. Mevcut lisansın dışındaki ücretli işlemleri başlatma.

Kurulumdan sonra V3 ön kontrolünü yeni çıktı klasörüyle tekrar çalıştır. Her model için `PretrainedWeightsLoaded=true` gerçek yükleme denemesinin başarılı olduğunu gösterir. `GPUReady=true` GPU eğitim önkoşullarının geçmesini; `CPUReady=true` merkezi işlem birimiyle eğitim önkoşullarını belirtir. Bu işaretler eğitimin yapıldığı veya model başarısının ölçüldüğü anlamına gelmez.

Kurulum adımında hata çıkarsa ilgili hata metnini paylaş; parola veya hesap erişim anahtarı paylaşma. Ekrandaki manuel işlemleri sen yapacaksın.

Kaynak: https://www.mathworks.com/help/deeplearning/ref/imagepretrainednetwork.html
