# Başka sohbette inceleme isteği

Bu ZIP, MATLAB tabanlı PneumoAI Kaggle V1 veri denetimi ve bölünme paketidir. Önce V1_INCELEME_RAPORU_TR.md dosyasını okuyup kod ve gerçek çalışma kanıtlarıyla karşılaştır.

Şunları bağımsız değerlendir:

1. Normal/Bacterial/Viral etiket ayrıştırması dosya adlarına uygun mu? Sayısal ek regresyon testi yeterli mi?
2. Tam piksel kopyaları, etiket çatışmaları ve okunamayan dosyalar doğru ele alınıyor mu?
3. Orijinal test üyeleri korunuyor mu? Train/validation/test arasında hash veya dosya grubu örtüşmesi var mı?
4. Dosya numarasının hasta kimliği sayılmamasına rağmen konservatif gruplama ne kadar uygun? Örnek kaybı ve ölçüm yanlılığı riskini açıkla; hasta bağımsızlığı garantisi verme.
5. dHash aday çiftleri kesin kopyalardan doğru ayrılmış mı? Sadece benzerlik nedeniyle veri silinmiş mi?
6. Yaklaşık %20 grup bazlı validation seçimi, sabit seed ve sınıf dağılımı denetlenebilir mi?
7. Sentetik testler hangi hataları yakalıyor, hangi gerçek veri sorunlarını kanıtlayamıyor?
8. V2'ye geçiş öncesi önemli hata varsa dosya/satır ve gerekçesiyle belirt. V1'de model eğitimi veya doğruluk sonucu varmış gibi değerlendirme.

GERCEK_V1_SONUCLARI içindeki manifest.csv, excluded.csv, duplicates.csv, near_duplicate_candidates.csv, summary.json ve TEST_SONUCU.log kanıttır. ZIP'te ham röntgenler yoktur; görüntü içeriğini yeniden doğrulayamadığın yerleri açıkça belirt. Kaynak dosyaları değiştirmeden önce önerilen düzeltmeyi ve beklenen etkisini anlat.
