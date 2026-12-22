# Maske rehberi — tarihsel protokol

FINAL uygulamasını kullanmak için yeniden maske çizmek gerekmez. D modeli tam görüntüyü kullanır; akciğer konturu yalnız gösterilir. FINAL sürümü yeniden eğitim veya control değerlendirmesi başlatmaz.

Araştırma protokolünde her akciğer ayrı kapalı çokgenle işaretlenir; kalp, karın ve görüntü dışı alanlar birleştirilmez. Belirsiz sınırlar not edilir ve uzman incelemesi istenir. Algoritmanın çıktısını referans diye kopyalamak bağımsız değerlendirmeyi bozar.

V6 eğitimi eski 20 development maskesini kullanmıştır. Yeni 20 control maskesi eğitimde kullanılmamıştır; eski control sonuçları tarihsel karşılaştırmadır. Listeler results/manifests altında, maskeler ve kaynak görüntüler depo dışındadır. FINAL kontrolünde bu 60 kaynağın test ile yol/piksel çakışması sıfır bulunmuştur.

Öğrenci referanslarının bağımsız ikinci/uzman incelemesi doğrulanmamıştır. Gelecek çalışmada ikinci kişinin bağımsız çizimleriyle gözlemciler arası Dice raporlanmalı; yeni control seti yalnız kilitli yöntemle değerlendirilmelidir. Bu teslimde çizim, model veya eşik değiştirilmedi.

Tarihsel çizim ve değerlendirme kodu src/research altında yöntem kaydı olarak korunur; donmuş sürüm koruması nedeniyle çalıştırılmaz. Yeni çalışma ayrı protokol ve bağımsız veri gerektirir.
