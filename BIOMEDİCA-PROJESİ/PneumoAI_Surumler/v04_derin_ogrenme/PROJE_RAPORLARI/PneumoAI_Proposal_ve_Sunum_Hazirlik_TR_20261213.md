# PneumoAI: Proposal ve Sunum Hazırlık Belgesi

13 Aralık 2026 | Türkçe içerik taslağı. Bu belge IEEE konferans şablonuna ve slaytlara aktarılacak içeriktir; nihai IEEE biçiminde teslim belgesi değildir. Grup üyeleri, öğrenci numaraları ve kurum bilgileri teslimden önce eklenmelidir.

# Önerilen proje başlığı

Göğüs Röntgenlerinde Normal, Bakteriyel ve Viral Pnömoni Sınıflandırması için MATLAB Tabanlı Derin Öğrenme Uygulaması

# 1. Problem ve amaç

Amaç, yüklenen göğüs röntgenini veri setindeki Normal, Bacterial veya Viral etiketlerinden biriyle sınıflandıran bir MATLAB masaüstü prototipi geliştirmektir. Araştırma sorumuz: aynı veri bölünmesinde ön işleme yöntemi ve ağ derinliği üç sınıflı sınıflandırmayı nasıl etkiler? Çıktı model tahmini ve sınıf skorlarıdır; skorlar doğrulanmış klinik olasılıklar olarak sunulmayacaktır.

# 2. Veri seti ve kapsam

Kaynak: https://www.kaggle.com/datasets/paultimothymooney/chest-xray-pneumonia . Normal örnekler NORMAL klasöründen; bakteriyel ve viral etiketleri PNEUMONIA içindeki özgün dosya adlarından alınır. 5856 kaynak görüntünün denetiminden sonra 5377 görüntü kabul edilmiştir. Eğitim 3805, doğrulama 948, orijinal test 624 görüntüdür. Test kümesi yeniden rastgele bölünmez. Öğretim elemanının yasaklı veri listesine uygunluk, kaynak sitenin Kaggle olmasıyla kanıtlanmaz; özgün kısıt listesiyle ayrıca teyit edilmelidir.

# 3. Veri denetimi ve sızıntı önleme

Okunamayan görüntüler, aynı piksel içeriği ve etiket çatışmaları denetlenir. Dosya adından türetilen gruplar bölünmeler arasında ayrılır; bu gruplar doğrulanmış hasta kimliği değildir. Yakın benzerlik taraması inceleme adayı üretir; kopya yokluğunu kanıtlamaz. Testteki tam kopyaların etkisini göstermek için 618 görüntülük tekilleştirilmiş alt küme ayrıca raporlanır. Tüm ön işleme karşılaştırmaları aynı görüntü üyeliğini kullanır.

# 4. Ön işleme: ne, nasıl ve neden?

Görüntü gri tona çevrilir ve yoğunluklar kaynak bit derinliğine göre ölçeklenir. En-boy oranı korunarak 224×224 sınırına bilinear enterpolasyon ve küçültmede antialiasing ile yerleştirilir. Kareye tamamlamak için merkezlenmiş sıfır padding (kenar doldurma) uygulanır. Amaç anatomiyi zorla esnetmeden sabit ağ girdisi sağlamaktır. Siyah sınırların yapay ipucu olabileceği sınırlaması korunur.

# Üç kontrollü ön işleme kolu

Baseline: kontrast veya yumuşatma filtresi eklenmez. CLAHE (Contrast-Limited Adaptive Histogram Equalization; kontrastı sınırlı uyarlamalı histogram eşitleme): yerel kontrastı artırır; clip limit 0.01, normal boyutlarda 8×8 bölge. CLAHE+Gaussian: ardından sigma=0.5 piksel Gauss yumuşatma uygulanır. Filtre sınırı replicate (kenar pikselini tekrarlama), kareye tamamlama ise sıfır doldurmadır. Yumuşatma gürültüyü azaltabilir fakat ince ayrıntıyı silebilir. Bu nedenle üstünlük varsayılmayıp doğrulamada karşılaştırılır. PNG (Portable Network Graphics; kayıpsız görüntü biçimi) çıktıları 16 bit saklanır.

# 5. Segmentasyon ve özellik çıkarımı

Temel uygulanabilir akışta akciğer segmentasyonu zorunlu değildir. Doğrulanmış akciğer maskeleri olmadan başarılı segmentasyon veya bölge doğruluğu iddia edilmez. CNN (Convolutional Neural Network; evrişimli sinir ağı) özellikleri doğrudan öğrenir; ayrı elle tasarlanmış özellik çıkarımı zorunlu değildir. Gri görüntü üç kanala kopyalanarak önceden eğitilmiş ağın girdisine uyarlanır. İleride eklenecek açıklama haritası segmentasyon maskesi yerine geçmez.

# 6. Derin öğrenme ve model karşılaştırması

ResNet (Residual Network; artık bağlantılı ağ) bağlantıları derin ağlarda öğrenmeyi kolaylaştırır. ResNet-50 ana geliştirme adayı; ResNet-18 daha hafif karşılaştırmadır. 50 sayısı daha yeni sürüm veya kesin daha iyi başarı anlamına gelmez. Önceden öğrenilmiş ağırlıklar üç sınıflı göreve uyarlanır; tüm öğrenilebilir parametreler ince ayarlanır. İki ağ × üç ön işleme = altı aday. Nihai model doğrulama sonucuyla seçilir.

# 7. Eğitim protokolü

Tam deneyin başlangıç bütçesi aday başına 10 epoch (eğitim verisi üzerinden geçiş), mini-batch 8 görüntü ve öğrenme oranı 0.0001 olarak belirlenmiştir. Adam iyileştiricisi ve eğitim sınıf sayılarından hesaplanan N/(3×n_c) sınıf ağırlıklarıyla çapraz entropi kullanılır. N toplam eğitim sayısı, n_c ilgili sınıfın eğitim sayısıdır. Yalnız eğitimde ±5 derece döndürme ve ±4 piksel kaydırma uygulanır. Bu ayarlar uygulanabilir başlangıç seçimleridir; optimal oldukları iddia edilmez.

# 8. Değerlendirme ve iş akışı

Ham veri → denetim ve sabit bölünme → üç ön işleme → iki ağla altı eğitim → doğrulamayla seçim → modelin kilitlenmesi → tek seçilmiş modelde test → masaüstü uygulaması. Seçim ölçütü makro F1 (sınıfların F1 skorlarının eşit ağırlıklı ortalaması), eşitlikte dengeli doğruluk ve önceden belirlenmiş aday sırasıdır. F1 kesinlik ile duyarlılığın harmonik ortalamasıdır. Testte doğruluk, sınıf başına kesinlik/duyarlılık/F1, makro F1 ve karışıklık matrisi raporlanır. Test sonucu üzerinden yeniden model seçilmez. Dosya grupları, sınıf dengesizliği ve veri dışına genelleme sınırları açıklanır.

# 9. Tamamlananlar ve kalan iki aşama

V1 veri denetimi, V2 ön işleme ve V2.1 ek incelemeler tamamlandı. ResNet-18/50 ağırlıkları ve GPU (Graphics Processing Unit; grafik işlem birimi) kullanılabilirliği doğrulandı. Gerçek ResNet-50 pilotu: 36 eğitim, 18 doğrulama görüntüsü ve iki epoch; doğrulama makro F1=0.528. Bu küçük pilot nihai başarı kanıtı değildir. V3 tam deney bekliyor. V4: görüntü yükleme, ortak ön işleme, üç sınıf skoru, sonuç açıklaması ve dışa aktarım içeren MATLAB masaüstü arayüzü; açıklama haritası ve kalite uyarıları uygulanabilirlik testine bağlı ek özelliklerdir. Arayüz henüz tamamlanmadı.

# 10. Yedi dakikalık sunum akışı

Slayt 1 — Problem ve hedef: 45 saniye. Slayt 2 — Veri ve üç etiket: 60 saniye. Slayt 3 — Denetim/bölünme: 60 saniye. Slayt 4 — Ön işleme karşılaştırması: 75 saniye. Slayt 5 — ResNet ve eğitim: 75 saniye. Slayt 6 — Değerlendirme ve veri sızıntısı kontrolü: 60 saniye. Slayt 7 — Uygulama, mevcut durum ve kalan işler: 45 saniye. Toplam 420 saniye; soru-cevap için 3 dakika kalır. Sunumda nihai sonuç yerine pilot ve deney planı açıkça ayrılmalıdır.

# 11. Hocanın sorabileceği sorular

Neden üç sınıf? Kaynak dosya adları iki pnömoni alt etiketini sağlar. Neden 224? İki ağ için ortak, hesaplama açısından uygulanabilir girdi. Neden üç ön işleme? Kontrast artırmanın ve yumuşatmanın katkısını kontrollü ölçmek. Neden ResNet-50 ve 18? Kapasite ile işlem maliyetini karşılaştırmak. Neden yalnız doğrulamayla seçim? Testi bağımsız son değerlendirme olarak tutmak. Neden segmentasyon yok? Doğrulanmış maskeler olmadan ek hatayı ve kapsamı büyütmemek. Sonuç klinik tanı mı? Hayır; bu etiketleri öğrenen araştırma prototipidir.

# 12. Proposal teslim düzeni

IEEE konferans şablonunda önerilen sıra: başlık ve grup yazarları; Abstract (kısa amaç/yöntem/beklenen çıktı özeti); Introduction; Dataset; Proposed Methodology; Evaluation Plan; Expected Outcomes and Limitations; References. Sonuç üretmeden başarı yüzdesi yazılmamalıdır. Grup çalışması zorunluluğu için tüm üyeler ve görev paylaşımı eklenmelidir. Bu hazırlık belgesi kaynak doğrulaması yapılmış nihai akademik makalenin yerine geçmez. Veri kaynağı yukarıdadır; model API kaynağı: https://www.mathworks.com/help/deeplearning/ref/imagepretrainednetwork.html .