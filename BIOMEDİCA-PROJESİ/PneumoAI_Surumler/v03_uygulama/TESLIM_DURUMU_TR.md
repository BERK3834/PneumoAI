# Teslim durumu — 27 Kasım 2026

Üç ayrı sürüm tamamlandı: v01 veri, v02 başlangıç modeli, v03 masaüstü uygulaması.
Eski proje, kaynak ZIP ve gerçek veri dosyaları korundu.

## Gerçek veri kontrolü

2505 görüntü kabul edildi; 16 belge/metaveri dosyası görüntü dışı olarak atlandı.
Bozuk/okunamayan veya tam kopya görüntü nedeniyle dışlama yapılmadı.
Eğitim: 1595 (793 Normal, 802 Pneumonia).
Doğrulama: 399 (198 Normal, 201 Pneumonia).
Test: 511 (256 Normal, 255 Pneumonia). Orijinal test üyeleri korundu.
Üç varyant için 7515 MAT ve 7515 PNG dosyası üretildi; eksik çıktı bulunmadı.
Ön işlenmiş görüntüler ortak/preprocessed_v1 içinde saklanır; ZIP'lerde tekrar edilmez.

64-bit dHash taraması 29105 benzerlik adayı işaretledi; 15215 çift farklı final
split'lerde. Bunlar doğrulanmış kopya veya hasta eşleşmesi değildir. Basit dHash
benzer göğüs anatomisinde çok sayıda yanlış aday üretebilir. Manuel inceleme
ve hasta bağımsızlığı doğrulaması yapılmadı. Bu sınır test ölçümleriyle birlikte
raporlanmalıdır. Skorların dış veri veya klinik başarıya genellenmesi doğrulanmadı.

## Model

Tür: 338 özellik + L2 lojistik regresyon. CNN veya transfer öğrenme değildir.
Deep Learning Toolbox ve Statistics Toolbox fonksiyonları kurulu değildi;
bu model MATLAB + Image Processing Toolbox ile gerçekten eğitildi.
Baseline, CLAHE ve CLAHE+Gaussian ayrı eğitildi. Seçim doğrulama log loss ile
clahe_gaussian oldu. Test sonucu model seçiminde kullanılmadı.

- Test doğruluğu: %90.02
- Duyarlılık: %92.55
- Özgüllük: %87.50
- F1: 0.9025
- AUC: 0.9736
- Doğru pozitif: 236; doğru negatif: 224
- Yanlış pozitif: 32; yanlış negatif: 19

Bu sayılar yalnız bu görüntü bazlı test ayrımına aittir. Hasta bazlı güven aralığı
hesaplanmadı; hasta kimliği yoktur. Skorlar kalibre edilmiş hastalık olasılığı değildir.

## Çalıştırılan kontroller

MATLAB R2025b Update 4 kullanıldı. Son tam test: 13 başarılı, 0 başarısız,
0 eksik (13.3811 saniye). Kod denetimi: 0 açık uyarı. Eski sürüm kontrolü için
uyumluluk amaçlı tek açıklamalı bastırma korunur.
Altı gerçek test görüntüsünde kaynak görüntüden uygulama skorunun hesaplanması,
kayıtlı test tahminiyle 1e-10 toleransta eşleşti. Masaüstü arayüzünün oluşturulması,
görüntü yükleme, sonuç temizleme, JSON rapor kaydetme ve ekran görüntüsü alma
akışları çalıştırıldı. Arayüz ekran görüntüsü görsel olarak incelendi.

Test sırasında bulunan sonuç belleği ve JSON ayar vektörü biçimi sorunları
düzeltildi; JSON dönüşümü için ek regresyon testi yazıldı. Son testler bu
son sürüm üzerinde geçti. İlk başarısız denemelerin günlükleri silinmedi.

Örnek ekran görüntüsü veri setinin ilk Normal test görüntüsünü kullanır;
model bu örnekte yanlış pozitif üretmiştir. Bu örnek başarı seçkisi değildir
ve model sınırlılıklarının sunumda tartışılması için korunmuştur.

## Pakete dahil / hariç

v01: Kaynak kod, Türkçe kılavuz, veri denetim raporları ve split manifesti.
v02: Bunlara ek olarak gerçek eğitilmiş model, test tahminleri ve ölçümler.
v03: Bunlara ek olarak beş sekmeli uygulama, yorum/kalite/karar deneyi,
kişisel görüntü yükleme, JSON raporu ve arayüz önizlemesi.
Ham görüntüler ve büyük ön işleme çıktıları ZIP'lerde çoğaltılmaz; mevcut
bilgisayarda korunur. v03, model pakete dahil olduğu için tek başına açılabilir.
MATLAB gerektirir; bağımsız EXE değildir. DICOM, CNN, Grad-CAM, segmentasyon,
klinik tanı ve tedavi önerisi bu sürümde yoktur. Genel açıklamalar için NHS
kaynağı kılavuzda ve uygulamada belirtilmiştir.
