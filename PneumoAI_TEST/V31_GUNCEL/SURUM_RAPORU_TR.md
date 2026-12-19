# V3.1 uygulama ve son işlem raporu

16 Aralık 2026. Yeni v3_1_yontemler oluşturuldu. Eski V3 değiştirilmedi.

Uygulandı: ham görüntüden median/CLAHE ve baseline, Otsu+morfoloji aday maskesi ve tam görüntü fallback, 28 özellik, SVM eğitim/validation araması, ResNet18/50 üç aday ve kapı geçerse ROI dördüncü derin aday, kaynak piksel kimlik denetimi, ROC alanı, model kaydı ve tek görüntü tahmini. Kodun bulunması tüm bileşenlerin gerçek deneyde doğrulandığı anlamına gelmez.

Sınırlamalar: Statistics toolbox olmadığı için SVM eğitim yolu çalıştırılamadı. 40 referans maske çizilmedi; segmentasyon başarısı ölçülmedi, ROI adayı kapalı. Tam eğitim henüz yok. V4 masaüstü son arayüzü ve Grad-CAM bu pakette yok. Batch16 sığmazsa alternatif BN istatistik dondurma uygulanmış değildir; açık hata ile durulur. Otomatik yeniden başlatma yok.

Deney: 3805/948/624 eski bölünme korunur. Tam model yalnız doğrulamadan seçilir; eski test maruziyeti raporlanır. Ham piksel hashleri okuma anında eski audit ile karşılaştırılır. Veri kopyası yok.

Testler: temel MATLAB ön işleme/özellik/ROC testleri başarılı; SVM SKIP. 40 eğitim görüntüsü listesi deterministik hazırlandı; 20development/20control. İlk GPU pilotu kod çalışırken yapılan biçim düzenlemesini bütünlük kontrolünde yakaladı; FAILED kaydı korunuyor. Son sabit kodun r2 kanıtı DOGRULAMA_KANITLARI klasöründedir. Pilot skorları nihai sınıflandırma başarısı değildir.

Morfoloji araştırması için planlanan kapı ve parametreler UYGULAMA_PLANI_TR.md içindedir. Maske ve sınıflandırma ayrı ölçülür. Gösterilen skorlar klinik olasılık değildir.

Son gerçek pilot r2 MATLAB exit0: üç derin aday/batch16/36train18validation/test0. Kayıtlı model ham görüntü/datastore skor farkı<1e-5. Statistics lisans testi1 fakat ürün kullanılamıyor. Full çalıştırması Statistics tamamlanana kadar durur.

Son maske kontrol testinde boş segmentasyon kabul edilmedi (PASS). MATLAB statik analizinde iki ALIGN girinti uyarısı var (annotate_masks_v31.m ve +p31/svm.m); sözdizimi hatası bildirilmedi. SVM çalışma testi SKIP olarak kaldı.
