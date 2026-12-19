# Kullanıcı V1.1 çalıştırması ve görsel kontrol raporu

Tarih: 5 Aralık 2026

## Yapılan işlem

Kullanıcının v1_kendim ve v1_1_kendim çıktı klasörleri okundu. JSON, manifest ve test listelerinden 12 bağımsız dosya tutarlılık kontrolü yapıldı. Dört mevcut MATLAB grafiği/örnek görselini içeren, internet gerektirmeyen HTML rapor üretildi. Masaüstü PneumoAI_Ciktilar/v1_1_gorsel_kontrol_20261205 klasörüne HTML ve kanıt JSON kopyalandı; kopya karmaları eşleşti.

## Doğrulama ve kanıt

12/12 kontrol geçti: tamamlanma işaretleri, yapay test PASS kaydı, sayım, kaynak dosya listesi, orijinal test üyeliği, kayıtlı hash ve dosya grubu çakışmasızlığı, deterministik ek test listesi, kalite sayısı, önceki V1 ile aynı bölünme ve sınıf dağılımı. Kanıt: gorsel_kontrol_20261205/KONTROL_SONUCU.json. HTML dört geçerli PNG içeriyor; oluşturucu exit0. MATLAB bu işlemde yeniden çalıştırılmadı; ham piksel hashleri yeniden hesaplanmadı; tarayıcı/ekran otomasyonu yapılmadı.

## Açık kalanlar

2802 kalite bayrağı ve ayrıntılı incelenmeyen 3354 pHash adayı var. Hasta kimliği bağımsızlığı garanti edilmez. DHashMax yapılandırma tutarsızlığı, dönüşüm testleri ve V2 boyut/padding ölçümleri önceki açık işler olarak duruyor.

## Sonraki adım

Kullanıcı görsel HTML raporu çift tıklayarak grafiklere ve kontrol açıklamalarına bakabilir. Sonraki geliştirme V2 öncesi açık teknik maddeler ve ardından ön işleme üretimi; bu işlemde V2 veya model eğitimi başlatılmadı.

