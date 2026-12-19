# V3 eğitim ve değerlendirme uygulama planı

Kullanıcı yeni sürümü ve kalan işin iki aşamada birleştirilmesini istedi. Tasarım kararı: V3 eğitim/değerlendirme/model kaydı; V4 masaüstü arayüzü/entegrasyon/son test/teslim. Önceki V5 işleri V4'e birleşir. Bu kullanıcı isteği önceki eğitim bekleme kapsamını yeni sürüm geliştirme ve gerekli doğrulamalar için günceller.

V3: MATLAB R2025b; mevcut V2 ve V2.1 çıktıları; sıfır büyük veri kopyası; sabit üç sınıf sırası; iki mimari × üç yöntem. Pilot test verisini kullanmaz; full modu tüm geliştirme verisini kullanır ve seçimi validation macro-F1 ile kilitleyip orijinal/tekilleştirilmiş testi değerlendirir. ResNet-50 ana adaydır, üstünlük varsayılmaz. Her ağ içindeki en iyi kontrol noktası validation macro-F1 ile seçilir.

Yeni kaynak Kaggle_UcSinif/v3_egitim. Ana girişler run_v3_preflight, run_v3_tests, run_v3, predict_v3. +p3 yardımcıları girdi güvenliği, veri okuma, model eğitimi, ölçüm ve rapordan sorumlu. +cxr ön işleme önceki sürümden sabit kopyadır.

- [x] Veri/ölçüm regresyon testini eksik yardımcıyla başarısız gör; yardımcıları uygula.
- [x] Ortam/yerel ağırlık kontrolü; kullanıcıya manuel kurulum yönergesi. Otomatik indirme, ödeme veya ekran kontrolü yok.
- [x] Sınıf ağırlıklı çapraz entropi, eğitim artırması, veri akışı, seçilmiş model ve yeniden yükleme testleri. Sentetik küçük ağ yalnız yazılım testi; ResNet başarısı olarak sunulmaz.
- [x] Tam akış, validation seçimi, testin pilottan ayrılması, yeni çıktı zorunluluğu ve kaynak koruması.
- [x] Gerçek veride eğitim öncesi kontrol; eğitim önkoşulları yoksa engeli raporla. Gerçek eğitim yapılmadıysa bunu açıkça belirt.
- [x] Türkçe kılavuz, iki aşamalı devam planı, teknik gerekçeler, kanıtlar, ZIP ve masaüstü kopyası.

Riskler: Sınıf sırası otomatik alfabetik sırayla kaymamalı; [0,1] görüntü hazır ağın [0,255] girişine doğru dönüştürülmeli; test model seçimine girmemeli; bozuk/pilot model gerçek tam eğitilmiş diye sunulmamalı; kaynak/çıktı yol çakışması engellenmeli. Üretimde rastgele ağırlıklı ağla sessiz yedekleme yok.

Test stratejisi: Sayısal confusion matrix örnekleri, uint16 kaynak aralığı, kaynak/manifest güvenliği, sentetik küçük ağla gerçek trainnet çağrısı ve model kaydet/yükle/tahmin; üretim ağırlık yükleme koşulları ayrı kontrol. Yeni bağımlılık kurulmaz. Sabit ön işleme tercihlerinin gerekçesi mevcut rehbere bağlanır.


Sonuç: V3 yazılım/teslim ve sentetik gerçek eğitim testi tamamlandı. Gerçek ResNet eğitimi hazır ağırlık/araç kutusu eksikliği nedeniyle yapılmadı. Kurulum ve gerçek eğitim sonraki kullanıcı adımıdır.
