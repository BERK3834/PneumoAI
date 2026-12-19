# PneumoAI — sürüm sürüm proje

Bu klasör mevcut projenin yanına oluşturuldu; eski masaüstü projesi ve ham veri
korundu. Ham veri farklı sürümlerde çoğaltılmaz. Sürümler kümülatiftir: her biri
önceki aşamanın kodunu da içerir. Yeni denemeler için yeni çıktı yolu kullanılır.

## Adım 1 — v01_veri

Gerçek veriyi denetler, üç ön işleme seçeneği üretir, sınıf oranlarını korur.
Varsayılan kaynak, masaüstündeki mevcut `dataset/v6` klasörüdür.

```matlab
cd('v01_veri') % MATLAB'da önce PneumoAI_Surumler klasörünü açın
prepare_version
```

Veri başka yerdeyse `prepare_version('D:\veri\v6')` kullanın. Çıktı zaten varsa
yeniden üretilmez; yeni çalışma için `pneumo_config` ile ayrı OutputDir seçin.

| Küme | Normal | Pneumonia | Toplam | Tüm veride pay |
|---|---:|---:|---:|---:|
| Eğitim | 793 | 802 | 1595 | %63,67 |
| Doğrulama | 198 | 201 | 399 | %15,93 |
| Test | 256 | 255 | 511 | %20,40 |

Ana ayrım yaklaşık %80 geliştirme / %20 testtir. Geliştirme grubunun %20'si
doğrulama için ayrılır. Doğrulama, hangi modelin seçileceğini belirler; test
yalnız seçilmiş modelin son değerlendirmesinde kullanılır. Orijinal testin
üyeleri değiştirilmez. Kaynak dosyalar taşınmaz; işlenmiş çıktılar ayrı
training/validation/test klasörlerinde oluşturulur. Manifest atamaların kaydıdır.

Hasta kimliği olmadığı için bu görüntü bazlı ayrımdır. Tam kopya kontrolü hasta
bağımsızlığını kanıtlamaz. dHash benzerlik adayları manuel inceleme ister;
benzer anatomi nedeniyle yanlış pozitifler olabilir. Adaylar otomatik silinmez.

## Adım 2 — v02_model

```matlab
cd('../v02_model')
train_version
```

Kurulu ortam: MATLAB R2025b ve Image Processing Toolbox. Deep Learning Toolbox
ve Statistics Toolbox fonksiyonları kurulu değildir. Bu nedenle çalışır
başlangıç modeli ek araç kutusu gerektirmeyen L2 düzenlemeli lojistik regresyondur.
**Bu model CNN değildir.** 338 özellik kullanır: 16×16 küçültülmüş gri görüntü,
8×8 gradyan büyüklüğü, 16 histogram kutusu, parlaklık ve kontrast.

Özellik ortalaması/ölçeği yalnız eğitimden hesaplanır. En fazla 1500 adım;
doğrulama kaybı kötüleşirse erken durma. Her varyant için ayrı model eğitilir.
Varyant seçimi yalnız validation log loss ile yapılır; test sonucu model
seçiminde kullanılmaz. Sınıflandırma eşiği önceden sabit 0.5'tir.

`ortak/model_v2/` içinde model, test tahminleri, ölçümler ve öğrenme eğrisi
saklanır. Skorlar tıbbi olasılık olarak kalibre edilmemiştir. Bu sürüm ileride
CNN ile karşılaştırılabilecek gerçek, tekrar üretilebilir başlangıç ölçümüdür.

## Adım 3 — v03_uygulama

```matlab
cd('../v03_uygulama')
PneumoAI_App
```

Arayüzün beş bölümü:

1. **Görüntü ve sonuç:** PNG/JPEG/BMP/TIFF yükleme, model skoru, teknik kalite.
2. **Ön işleme atölyesi:** Baseline, CLAHE ve Gaussian yan yana; ayrı model skorları.
3. **Karar deneyi:** 4×4 bölge kapatma ve parlaklık hassasiyeti. Grad-CAM veya
   lezyon tespiti değildir; modelin teknik davranışını gösterir.
4. **Model karnesi:** Test karışıklık matrisi, duyarlılık, özgüllük, F1, AUC,
   öğrenme eğrisi, modelin hangi doğrulama kuralıyla seçildiği.
5. **Zatürreyi anlayalım:** Kısa ve kaynaklı açıklamalar, skorun nasıl okunacağı.

Görüntü yüklemeden önce göğüs röntgeni onayı gerekir. Yazılım bir fotoğrafın
gerçekten göğüs röntgeni olduğunu otomatik doğrulamaz. Telefonla çekilmiş film
fotoğrafı, farklı cihaz, yaş grubu ve hastalık dağılımı sonuçları değiştirebilir.
Kişisel görüntüler internete gönderilmez ve otomatik kaydedilmez. İstenirse
JSON araştırma raporu kaydedilir; kaynak dosya yolu ve görüntü pikselleri çıkarılır.
Var olan raporun üzerine yazılmaz. Görüntüyü temizle komutu sonuçları sıfırlar.

0.40–0.60 aralığı “kararsız” olarak gösterilir. Bu aralık ve teknik kalite
eşikleri sezgiseldir; klinik olarak doğrulanmış eşikler değildir. Normal sınıfı
tahmini hastalığı dışlamaz; Pneumonia sınıfı tahmini tanı koymaz. Sistem şiddet,
etken mikroorganizma veya tedavi belirlemez. Sağlık uzmanı değerlendirmesi gerekir.

## Sunum önerisi

Önce veri ayrımını ve hiç dokunulmayan test kümesini gösterin. Aynı görüntünün
üç ön işleme görünümünü karşılaştırın. Model karnesindeki yanlış pozitif ve
yanlış negatifleri açıklayın. Bölge kapatma deneyinde modelin yazı/kenar gibi
istenmeyen ipuçlarına duyarlı olabileceğini tartışın. Son olarak modelin
başarısını ve sınırlarını birlikte sunun. Yüksek bir skor tanı başarısı değildir.

## Eksik gösterilmeyen sınırlar

- CNN, transfer öğrenme, Grad-CAM ve akciğer segmentasyonu bu sürümlerde yoktur.
- DICOM okuma, klinik karar ve hasta bazlı bağımsızlık doğrulaması yoktur.
- Veri etiketleri kaynak klasörlerden gelir; klinik yeniden etiketleme yapılmadı.
- Arayüz kendi görüntünüzde yorum üretir fakat dış veri başarısı doğrulanmadı.
- Derin öğrenme araç kutusu kurulursa yeni bir sürümde CNN karşılaştırması
  yapılabilir; mevcut başlangıç modeli bu süreçte referans olarak korunur.

## Kaynaklar

- Veri: https://data.mendeley.com/datasets/wndbd5r26y/6
- Genel zatürre açıklaması: https://www.nhs.uk/conditions/pneumonia/
- MATLAB görüntü işleme: https://www.mathworks.com/help/images/

Ölçülmüş sonuçlar ve teslim kontrolleri `TESLIM_DURUMU_TR.md` içine yazılır.
