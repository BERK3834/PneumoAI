from pathlib import Path
import json

checks=Path(__file__).resolve().parent
workspace=checks.parents[2]
p=workspace/'PneumoAI_Surumler/v04_derin_ogrenme/PROJE_RAPORLARI'
out=Path('C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v2_20261205')
assert (out/'STATUS.txt').read_text().startswith('COMPLETED')
s=json.loads((out/'summary.json').read_text(encoding='utf-8-sig'))
record=dict(Id='20261205_002_v2_gercek_uretim',Tarih='5 Aralık 2026',Baslik='V1 ve V1.1 girdilerinden V2 gerçek ön işleme üretimi',
    Yapilan=f"run_v2 girişine geçildi: v1_kendim manifesti ile v1_1_kendim denetimi birlikte kullanıldı. Yeniden bölünme yapılmadı. Hedef boyut ayarlanabilir; görüntü başına resize/padding ve sınıfa göre ortalama kaydediliyor. {s['Accepted']} kaynaktan üç yöntemle {s['GeneratedPNGs']} uint16 PNG üretildi. V2_GUNCEL aktif kod klasörü ve tarihli V2 ZIP'i oluşturuldu. Eski V1/V1.1 dosyaları korunuyor.",
    Dogrulama=f"MATLAB son run_tests ve gerçek üretim günlüğü: ortak/kaggle_release_checks/v2_final_tests_and_real_20261205.log. Kaynak piksel hashleri doğrulandı; tüm PNG'ler geri okunup uint16 eşitliği ve normalizasyon hatası kontrol edildi. Bağımsız paketleme kontrolünde satırların Path/Class/Group/PixelHash/Status/Split/DHash alanları ve orijinal manifest byte'ları aynı; PNG sayısı ve yolları doğru. Orijinal test {s['OriginalTest']}, ek test {s['AdditionalDeduplicatedTest']}. İlk Normal önce/sonra görseli incelendi. mlint ve ZIP CRC/SHA kontrolleri geçti.",
    AcikKalan='V1.1 hasta kimliği belirsizliği, 2802 kalite bayrağı ve ayrıntılı skorlanmayan 3354 pHash adayı sürüyor. DHashMax tutarsızlığı ve dönüşüm bazlı benzerlik yanlış pozitif testleri ayrı açık işler. V2 model eğitimi veya tanı sonucu üretmez. Sonuçlar bunların çözüldüğü anlamına gelmez.',
    SonrakiAdim='Kullanıcı V2_GORSEL_SONUCLAR.html ve resize_padding.csv ile V2 çıktısını inceleyebilir. Kendi tekrar çalıştırması için V2_GUNCEL/V2_CALISTIR_TR.md kullanılacak. V3–V5 ve model eğitimi için ayrıca sonraki aşama kararı bekleniyor.',
    DurumOzeti=f"V2 gerçek ön işleme tamamlandı: {s['Accepted']} kaynak, {s['GeneratedPNGs']} PNG, {s['TargetSize']} kare hedef; aynı train/validation/test bölünmesi. Kod Desktop/PneumoAI_TEST/V2_GUNCEL; çıktı Desktop/PneumoAI_Ciktilar/v2_20261205. V1 ve V1.1 iki gerekli girdi olarak korunuyor. Model eğitilmedi; V1.1 inceleme sınırları devam ediyor.")
(p/(record['Id']+'_girdi.json')).write_text(json.dumps(record,ensure_ascii=False,indent=2),encoding='utf-8')
f=p/'PROJE_TEMELI_TR.md';text=f.read_text(encoding='utf-8')
text=text.replace('V2 temel kodu ve sentetik ön işleme testleri mevcut. Tam gerçek veri üretimi henüz yapılmadı. Kullanıcı V1 ve V1.1\'i kendi çalıştırdı; 5 Aralık 2026\'da dosyalar üzerinde yapılan 12 tutarlılık kontrolü geçti. V2 açık işleri sonraki aşamadır.',f"Kullanıcının V1/V1.1 çıktıları doğrulandıktan sonra 5 Aralık 2026'da V2 gerçek üretimi tamamlandı: {s['GeneratedPNGs']} PNG. run_v2 sabit V1 manifestini ve V1.1 denetimini kullanıyor. Boyut/padding kayıtları ve geri okuma doğrulaması mevcut.")
text=text.replace('- V2: hedef boyutun ayarlanabilir olması; her görüntünün resize/padding ölçümlerinin ve sınıf ilişkilerinin kaydı; küçük/uç en boy oranlı görüntülerde güvenli CLAHE davranışının test edilmesi; ardından gerçek veri üretimi.', '- V2: hedef boyut parametresi, resize/padding kayıtları, sınıf ortalamaları, küçük görüntü testi ve aşırı ince görüntüde açık hata koruması tamamlandı. Gerçek üretim tamamlandı; kullanıcı görsel çıktıları inceleyebilir.')
f.write_text(text,encoding='utf-8')
f=workspace/'PneumoAI_Surumler/DEVAM_NOKTASI_TR.md'
f.write_text('## 5 Aralık 2026 — V2 gerçek üretimi tamamlandı\n\n'+record['DurumOzeti']+'\n\n'+record['Dogrulama']+'\n\n'+record['AcikKalan']+'\n\n'+f.read_text(encoding='utf-8-sig'),encoding='utf-8')
f=workspace/'AGENTS.md';text=f.read_text(encoding='utf-8-sig');text=text.replace('V2 real run pending.','V2 real preprocessing completed 5 December: 5377 sources / 16131 PNGs, frozen V1 split. See latest continuation and report.');f.write_text(text,encoding='utf-8')
print('V2 completion event prepared; run Rapora-Ekle.ps1 for 20261205_002_v2_gercek_uretim_girdi.json')
