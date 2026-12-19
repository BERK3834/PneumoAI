# V3 sürüm ve doğrulama raporu — 11 Aralık 2026

## Teslim edilen iş

V3, mevcut V2/V2.1 verisi üzerinden eğitim ve değerlendirme sağlayan yeni MATLAB kod paketidir. Veri ön kontrolü, kısa pilot, altı adaylı tam deney, doğrulama verisiyle model seçimi, test değerlendirmesi, model kaydı ve tek görüntü tahmini birleştirildi. Kalan ikinci aşama V4 masaüstü arayüzü/entegrasyon/son test/teslimdir. Eski V5 işleri V4'e birleşti.

Ana dosyalar: run_v3_preflight.m, run_v3_tests.m, run_v3.m, predict_v3.m ve Calistir_V3.ps1. +p3 içindeki yardımcılar veri akışı, eğitim, ölçümler, güvenli yollar ve raporlama işlerini yapar. +cxr/preprocess.m ve read_image.m, V2.1'den aynı içerikle alındı. Eski sürümler ve veri değiştirilmedi; büyük veri seti pakete kopyalanmadı.

## Gerçek çalıştırılan kontroller

1. Ölçüm testi önce eksik yardımcı nedeniyle beklenen hatayla başarısız oldu; uygulamadan sonra geçti.
2. MATLAB R2025b run_v3_tests ikinci çalıştırması exit 0. Üç sınıf sırası, ağırlıklı çapraz entropi sayısal örneği, ham görüntüden ve V2 PNG'den aynı sayısal giriş, çıktı koruması ve ölçüm formülleri kontrol edildi.
3. Küçük CNN (Convolutional Neural Network; evrişimli sinir ağı) ile gerçekten trainnet çağrıldı. Pilot ve iki adaylı tam sentetik akış çalıştı. Pilot sırasında test görüntü dosyaları bilerek bozuldu; pilot bunları okumadan tamamlandı. Tam akışta test geri yüklenip 12 yapay test örneği değerlendirildi.
4. Eğitilmiş sentetik model kaydedilip yeniden yüklendi. Tek görüntü tahmini ile toplu tahmin 1e-5 toleransta eşleşti. Bu sonuç ResNet-18/50 eğitiminin veya pnömoni başarısının kanıtı değildir.
5. Gerçek V2/V2.1 ön kontrolü exit 0: 5377 kabul, 16131 görüntü yolu, 3805/948/624 bölünmesi ve 618 ek test listesi doğrulandı. Üç eğitim ön işleme örneği açıldı. Bütün PNG pikselleri geçmiş üretimle yeniden karşılaştırılmadı.
6. Gerçek ResNet-18 ve ResNet-50 ağırlık yükleme denemeleri, gerekli destek paketlerinin kurulu olmadığını bildirdi. Deep Learning ve Image Processing Toolbox kurulu; Parallel Computing Toolbox kurulu değil. CPU (Central Processing Unit; merkezi işlem birimi) ve GPU (Graphics Processing Unit; grafik işlem birimi) üretim hazırlığı bu nedenle false.
7. Üretim girişinin eksik hazır ağırlıklarda p3:Setup hatasıyla eğitimden önce durduğu beklenen hata testiyle doğrulandı. Bu test komutunun exit 0 olması gerçek eğitimin tamamlandığı anlamına gelmez.
8. 22 MATLAB dosyasında mlint statik kontrolü exit 0, uyarı yok. PowerShell betiği ayrıştırma kontrolünde hata yok. Test ölçümleri ve karışıklık matrisinin HTML (HyperText Markup Language; web belge işaretleme dili) raporuna yazılması ayrı kontrol edildi. Tarayıcı/ekran kontrolü yapılmadı.

## Testte bulunan ve giderilen iki sorun

- İki satırlık aday CSV (Comma-Separated Values; virgülle ayrılmış tablo) dosyasında otomatik ayırıcı Windows yolundaki ters eğik çizgi olarak algılandı. Okumada virgül ve başlık ayarları açıkça tanımlandı. Üretim manifest okuyucusu da açık virgül/UTF-8 karakter kodlaması kullanır.
- Ortam envanterindeki boş yapı dizisine ilk model bilgisinin eklenmesi düzeltilerek model başına eksik paket mesajları korunur hâle getirildi.

İlk başarısız günlükler proje geçmişinde tutuldu; teslim kanıtları son başarılı test ve açık kurulum eksikliği raporunu içerir.

## Eksik olan ve tamamlandı denmeyen işler

**Bu pakette gerçek pnömoni verisiyle eğitilmiş model yoktur.** ResNet-18/50 destek paketleri ve GPU için Parallel Computing Toolbox kurulumu kullanıcı tarafından tamamlanmalı. Rastgele başlatılmış ağla gerçek eğitim yapılmış gibi sonuç üretilmedi. GPU üzerinde eğitim doğrulanmadı; sentetik eğitim CPU üzerinde yapıldı.

Model başarı yüzdesi, süre tahmini ve klinik güvenilirlik vaat edilmiyor. 2802 kalite bayrağı, doğrulanmamış hasta kimlikleri, dönüşüme duyarlı yakın-kopya taraması ve dış veri genelleme sınırları sürüyor. Veri setinin ders yasak listesine uygunluğu bu kod teslimiyle onaylanmış olmaz.

Kodda çoklu seed (rastgelelik başlangıcı) tekrarı, otomatik yarım eğitim sürdürme, segmentasyon veya son masaüstü arayüzü yoktur. Arayüz ve açıklama görselleri V4 kapsamıdır. ReleaseEligible alanı yalnız tam deney protokolünün tamamlanma bayrağıdır; klinik onay değildir.

## Kullanıcının bir sonraki işlemi

README_TR.md içindeki check komutuyla başla. KURULUM_TR.md ile eksik yerel paketleri tamamla. Ön kontrol hazır olunca pilot; pilot tamamlanınca full (tam) modu çalıştır. Aynı V3 klasöründe kal, veri taşıma. Elde edilen selected_model.mat ve raporlar V4'ün girdisi olacaktır.

## Kanıt dosyaları

DOGRULAMA_KANITLARI içinde test_summary.json, son MATLAB test günlüğü, gerçek veri ön kontrolü, üretim eksik-kurulum koruma günlüğü, statik kontrol ve rapor kontrolü bulunur. Sentetik model dosyası son uygulama modeli sanılmaması için pakete eklenmez. Arşiv üye özetleri SHA256SUMS.json dosyasında; arşiv/dosya doğrulama sonucu merkezi proje raporlarında tutulur.
