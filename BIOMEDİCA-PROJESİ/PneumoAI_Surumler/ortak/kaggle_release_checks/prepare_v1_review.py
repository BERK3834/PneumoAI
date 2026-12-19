from pathlib import Path
import csv, json, collections, shutil, hashlib, zipfile, subprocess

checks = Path(__file__).resolve().parent
workspace = checks.parents[2]
base = workspace / 'PneumoAI_Surumler/v04_derin_ogrenme/Kaggle_UcSinif'
package = base / 'v1_veri'
out = checks / 'v1_real_corrected_20261202'
assert (out/'STATUS.txt').read_text().startswith('COMPLETED')
log = checks/'v1_corrected_tests_and_real.log'
assert 'PASS:' in log.read_text(encoding='utf-8', errors='replace')
s = json.loads((out/'summary.json').read_text(encoding='utf-8-sig'))
rows = list(csv.DictReader((out/'manifest.csv').open(encoding='utf-8-sig')))
excluded = collections.Counter(r['Status'] for r in rows if r['Status'] != 'ok')
groups = collections.defaultdict(set)
for r in rows:
    if r['FilenameGroup']: groups[r['FilenameGroup']].add(r['Class'])
accepted = [r for r in rows if r['Status']=='ok']
assert len(rows)==5856 and len(accepted)==s['Accepted']
assert all(r['Split']=='test' for r in rows if r['OriginalSplit']=='test')
assert sum(r['Split']=='test' for r in rows)==624
assert not any(r['Status']=='unknown_label_or_id' for r in rows)
for a,b in [('train','validation'),('train','test'),('validation','test')]:
    for key in ['Group','PixelHash']:
        assert not ({r[key] for r in accepted if r['Split']==a} & {r[key] for r in accepted if r['Split']==b})
assert any(r['Path'].endswith('person447_virus_921_1.jpeg') and r['Class']=='Viral' for r in rows)
pair_count=exact_count=cross_count=0
for pair in csv.DictReader((out/'near_duplicate_candidates.csv').open(encoding='utf-8-sig')):
    a,b=rows[int(pair['RowA'])-1],rows[int(pair['RowB'])-1]
    exact=a['PixelHash']==b['PixelHash']
    cross=a['Split']!=b['Split']
    assert (pair['ExactPixelMatch'] in ['1','true'])==exact
    assert (pair['CrossSplit'] in ['1','true'])==cross
    pair_count+=1; exact_count+=exact; cross_count+=cross
assert (pair_count,exact_count,cross_count)==(s['NearDuplicateCandidates'],s['ExactPairsInNearScreen'],s['CrossSplitCandidates'])
evidence = package/'GERCEK_V1_SONUCLARI'
evidence.mkdir(exist_ok=True)
for f in out.iterdir():
    if f.is_file(): shutil.copy2(f,evidence/f.name)
shutil.copy2(log,package/'TEST_SONUCU.log')
table = '\n'.join('| '+name+' | '+' | '.join(str(n) for n in counts)+' | '+str(sum(counts))+' |' for name,counts in zip(s['CountRows'],s['Counts']))
report = f'''# V1 teknik inceleme ve deney raporu

Tarih: 2 Aralık 2026. Sürüm: Kaggle V1, dosya adı düzeltmesi ve açıklamalı denetim çıktıları.

## Amaç ve kapsam

Amaç, sonraki görüntü işleme ve üç sınıflı öğrenme deneyleri için izlenebilir bir veri listesi ve tekrarlanabilir bölünme hazırlamaktır. V1 bir sınıflandırıcı eğitmez; görüntüden hastalık tahmini yapmaz. Normal/Bacterial/Viral etiketleri kaynak klasör ve dosya adlarından okunur. Bu etiketleri okumak, modelin başarılı sınıflandırma yaptığı anlamına gelmez.

Veri: https://www.kaggle.com/datasets/paultimothymooney/chest-xray-pneumonia
Özgün kaynak: https://data.mendeley.com/datasets/rscbjbr9sj/2
Ders kısıtları için DERS_UYGUNLUK_TR.md içindeki önceki PDF inceleme kaydı esas alınır; bu çalıştırmada ders belgesi yeniden değerlendirilmedi. Öğretmen onayı iddiası yoktur.

## Nasıl çalışıyor?

1. Açılmış chest_xray kökünü bulur. Doğrudan geçerli kök verilirse onun train/val/test klasörlerini okur; ayrıca bulunan iç içe chest_xray kopyasını tekrar saymaz. Birden fazla aday kök varsa kullanıcıdan açık kök ister.
2. NORMAL dosyalarından Normal; PNEUMONIA dosyalarındaki bacteria/virus parçalarından Bacterial/Viral etiketi çıkarır. Tanınmayan adları tahmin etmez, raporlar.
3. Görüntülerin okunabilirliğini, boyutlarını ve desteklenen piksel biçimini denetler. Açılmış RGB pikselleri, boyut ve veri tipi üzerinden SHA-256 hesaplar; dosya baytı yerine görüntü içeriğini karşılaştırır.
4. Geliştirme havuzundaki aynı etiketli tam kopyadan birini tutar. Testle tam kopya veya konservatif dosya-grubu çakışması olan geliştirme kayıtlarını dışlar. Etiket çatışmasını ayrıca raporlar. Orijinal test görüntülerini değiştirmez; testte bozuk/bilinmeyen/çelişkili kayıt varsa durur.
5. Orijinal train ve küçük val klasörlerini geliştirme havuzunda birleştirir. Dosya grupları ve tam kopya bağlantıları bölünmeler arasında ayrılmaz. Seed=42 ile 1000 grup seçimi arasından üç sınıfın yaklaşık %20 validation hedefine en yakın olanı seçilir. Bu, grup kısıtlı yaklaşık stratifikasyondur; tam %20 garantisi değildir.
6. 8×9 küçültülmüş gri görüntüden 64 bit dHash üretir. Hamming uzaklığı ≤5 olan çiftleri yalnız inceleme adayı olarak kaydeder. Bu eşik nedeniyle hiçbir görüntü otomatik silinmez. ExactPixelMatch sütunu kesin piksel eşleşmesini kaba adaydan ayırır.
7. Manifest, dışlama listesi, kopya çiftleri, dağılım grafiği, ayarlar ve özet oluşturur. Ham dosyaları taşımaz/değiştirmez. Var olan çıktı dizininin üzerine yazmayı reddeder.

V1 içindeki gri dönüşüm ve küçük dHash resmi denetim içindir. Eğitim için 224×224 baseline/CLAHE/CLAHE+Gaussian dosyaları üretmek V2 işidir; V1 run_project bunu başlatmaz. Ortak kod ve testler V2 işlevlerini de içerir.

## Düzeltilenler

- Önceki klasör keşfi hatası düzeltilmişti; üst klasör ve birden fazla kök testleri korundu.
- person447_virus_921_1.jpeg gibi sayısal ek taşıyan geçerli dosyalar artık tanınır. Ek yalnız sayısal olabilir; rastgele metin kabul edilmez. Yeni regresyon testi önce eski kodda hata verdi, düzeltme sonrası geçti.
- Benzerlik CSV'sine ExactPixelMatch; özete doğrulanmamış çift sayısı ve dosya-grubu politikasını açıklayan alanlar eklendi. Kaba benzerlik eşiği sonuçları güzelleştirmek için değiştirilmedi.
- Aynı ortak düzeltmeler V2 kaynak koduna da işlendi; V2 gerçek veri tam ön işlemesi bu teslimin kapsamında değildir.

## Gerçek veri sonucu

Kaynak: C:/Users/ASUS/Desktop/archive/chest_xray
Kaynak görüntü: {s['RawImages']}; kabul: {s['Accepted']}; dışlama: {s['Excluded']}.

| Bölünme | Normal | Bacterial | Viral | Toplam |
|---|---:|---:|---:|---:|
{table}

Validation oranı geliştirme havuzu içinde %{100*s['ActualValidationFraction']:.4f}. Test orijinal 624 dosyanın tamamıdır. Bu nedenle tüm veriyi yeniden rastgele %80/%20 bölmedik.

Dışlama nedenleri: {json.dumps(dict(excluded),ensure_ascii=False)}.
Önceki çalışmada 5376 kabul/480 dışlama vardı; sayısal dosya eki düzeltmesi sonrası yeni sayılar yukarıdadır. Tanınmayan etiket sayısı sıfırdır.

Benzerlik aday çifti: {s['NearDuplicateCandidates']}; farklı splitler arasındaki aday: {s['CrossSplitCandidates']}. Aday havuzundaki tam piksel eşleşme çifti: {s['ExactPairsInNearScreen']}; diğerleri: {s['UnverifiedNearPairs']}. Sayılar görüntü değil çift sayısıdır. Testte aynı etiketli kopya notu taşıyan {s['TestRowsWithDuplicateNote']} satır korunmuştur.

## Sınırlılıklar ve henüz çözülmemiş incelemeler

- Dosya numarası gerçek hasta kimliği değildir. {sum(len(v)>1 for v in groups.values())} dosya grubu birden fazla sınıf etiketi içeriyor. Bacteria/virus arasında aynı numarayı aynı konservatif grupta tutmak bazı bağımsız hastaları gereksiz birleştirebilir. Dışlanan {s['FilenameGroupExclusions']} görüntünün gerçek hasta sızıntısı olduğu kanıtlanmadı. Bu bir güvenlik tercihi ve örnek kaybı riskidir; gerçek hasta bilgisi olmadan hasta bazlı bağımsızlık garanti edilemez.
- Düşük çözünürlüklü dHash anatomisi benzer röntgenlerde çok sayıda aday üretir. ExactPixelMatch=false olan çiftlerin kopya olup olmadığı doğrulanmadı; hepsi silinmemeli. Eğitim öncesi önceden belirlenmiş bir ikinci aşama görsel inceleme/benzerlik protokolü gerekir. Test performansına bakarak eşik ayarı yapılmamalıdır.
- ReviewRequired=true beklenen ve korunmuş bir uyarıdır. COMPLETED işlem tamamlandı demektir; veri tamamen temiz veya klinik olarak doğrulandı demek değildir.
- Etiketler bağımsız uzman incelemesiyle doğrulanmadı. Sınıflar dengesizdir. Model, accuracy, F1, confusion matrix ve klinik tanı sonucu yoktur.
- Bu Kaggle serisi eski Epic denemelerinden ayrıdır; eski serinin deney sonuçları bu veri için başarı kanıtı değildir.

## Yapılan doğrulamalar

- MATLAB R2025b run_tests: PASS. Üç etiket, sayısal ek, deterministik V1/V2 bölünme, kopya/grup bağlantısı, çatışma/bozuk dosya, test üyeliği, kaynak koruma, 224×224 uint16 PNG dönüşümü ve hata korumaları test edildi.
- Gerçek veri V1 run_project tamamlandı; ayrıntılı günlük TEST_SONUCU.log içinde.
- Manifest bağımsız Python kontrolü: 5856 satır; 624 orijinal test üyesi korunuyor; kabul edilen splitler arasında eşleşen PixelHash veya Group yok; düzeltilen dosyanın Viral etiketi var. Bu kontrol hasta bağımsızlığını kanıtlamaz.
- MATLAB mlint sonucu STATIC_CHECK.txt içinde. ZIP CRC ve iç dosya SHA-256 denetimleri paketleme sırasında uygulanır.

## Başka sohbette inceleme

Bu klasörü veya hazırlanan ZIP'i yükleyin. Önce bu rapor, +cxr/pipeline.m, +cxr/label.m, run_tests.m ve GERCEK_V1_SONUCLARI/summary.json incelensin. Dosya bazlı kanıt manifest.csv ve excluded.csv; çift listelerindeki RowA/RowB, başlık hariç manifestin 1 tabanlı satır numarasıdır. Piksel kopyası ile dosya grubu ve dHash iddiaları ayrı değerlendirilsin. Üç sınıf etiketi kaynağı, test koruması, olası hasta sızıntısı ve sentetik testlerin kapsamı sorgulansın.

ZIP ham görüntüleri içermez; dataset klasörü yer tutucudur. Gerçek görüntüleri açma veya piksel hashlerini yeniden hesaplama için özgün veri gerekir. GERCEK_V1_SONUCLARI içindeki özetler bu makinenin tarihsel mutlak yollarını içerir; başka makinede geçerli yol varsayılmamalıdır. V3–V5 bu inceleme tamamlanmadan geliştirilmedi.
'''
(package/'V1_INCELEME_RAPORU_TR.md').write_text(report,encoding='utf-8')
(package/'RAPOR_TR.md').write_text(report,encoding='utf-8')
(package/'DOGRULAMA_TR.md').write_text('# Güncel doğrulama — 2 Aralık 2026\n\nSentetik MATLAB testleri PASS; gerçek V1 çalıştırması COMPLETED. Ayrıntılar V1_INCELEME_RAPORU_TR.md, TEST_SONUCU.log ve GERCEK_V1_SONUCLARI klasöründe. Bu sonuç hasta bağımsızlığı veya model başarısı garantisi değildir.\n',encoding='utf-8')
readme=package/'README_TR.md'
text=readme.read_text(encoding='utf-8-sig').replace('PneumoAI_Ciktilar/v1','PneumoAI_Ciktilar/v1_yeni_kontrol').replace('PneumoAI_Ciktilar\\v1','PneumoAI_Ciktilar\\v1_yeni_kontrol')
text='Güncel gerçek veri sonucu ve bağımsız inceleme rehberi: V1_INCELEME_RAPORU_TR.md. Hazır çıktı kanıtları: GERCEK_V1_SONUCLARI/.\n\n'+text
readme.write_text(text,encoding='utf-8')
mlint=Path('C:/Program Files/MATLAB/R2025b/bin/win64/mlint.exe')
v2=base/'v2_onisleme'
for relative in ['+cxr/label.m','+cxr/pipeline.m','run_tests.m']:
    assert (package/relative).read_bytes()==(v2/relative).read_bytes()
(v2/'DOGRULAMA_TR.md').write_text('# Güncelleme — 2 Aralık 2026\n\nV1 ile ortak label/pipeline/test kodu birebir aynıdır. Sayısal dosya eki düzeltildi ve dHash adaylarına ExactPixelMatch eklendi. V1 dizininden ortak run_tests başarıyla çalıştı; V2 ön işleme sentetik görüntülerde doğrulandı. Gerçek veri üzerinde yalnız V1 çalıştırıldı; V2 tam gerçek veri ön işlemesi henüz yapılmadı.\n',encoding='utf-8')
shutil.copy2(log,v2/'TEST_SONUCU.log')
for version in ['v1_veri','v2_onisleme']:
    p=base/version
    proc=subprocess.run([str(mlint),*[str(x) for x in p.rglob('*.m')]],capture_output=True)
    assert proc.returncode==0
    output=(proc.stdout+proc.stderr).decode('utf-8',errors='replace')
    assert not any(line and not line.startswith('==========') for line in output.splitlines())
    (p/'STATIC_CHECK.txt').write_text(output,encoding='utf-8')
    files=[f for f in sorted(p.rglob('*')) if f.is_file() and f.name!='SHA256SUMS.txt' and not f.name.endswith('.bak')]
    (p/'SHA256SUMS.txt').write_text(''.join(hashlib.sha256(f.read_bytes()).hexdigest()+'  '+f.relative_to(p).as_posix()+'\n' for f in files),encoding='utf-8')
zip_path=base/'TESLIM_ZIP/PneumoAI_Kaggle_v1_INCELEME_20261202.zip'
with zipfile.ZipFile(zip_path,'w',zipfile.ZIP_DEFLATED) as z:
    for f in sorted(package.rglob('*')):
        if f.is_file() and not f.name.endswith('.bak'): z.write(f,'v1_veri/'+f.relative_to(package).as_posix())
with zipfile.ZipFile(zip_path) as z:
    assert z.testzip() is None
    for line in z.read('v1_veri/SHA256SUMS.txt').decode().splitlines():
        digest,name=line.split('  ',1)
        assert hashlib.sha256(z.read('v1_veri/'+name)).hexdigest()==digest
zip_path.with_suffix('.zip.sha256').write_text(hashlib.sha256(zip_path.read_bytes()).hexdigest()+'  '+zip_path.name+'\n')
for version in ['v1_veri','v2_onisleme']:
    p=base/version
    standard=base/'TESLIM_ZIP'/('PneumoAI_Kaggle_'+version+'.zip')
    backup=standard.with_suffix('.zip.pre_suffix_fix_20261202.bak')
    if standard.exists() and not backup.exists(): shutil.copy2(standard,backup)
    with zipfile.ZipFile(standard,'w',zipfile.ZIP_DEFLATED) as z:
        for f in sorted(p.rglob('*')):
            if f.is_file() and not f.name.endswith('.bak'): z.write(f,version+'/'+f.relative_to(p).as_posix())
    with zipfile.ZipFile(standard) as z:
        assert z.testzip() is None
        for line in z.read(version+'/SHA256SUMS.txt').decode().splitlines():
            digest,name=line.split('  ',1)
            assert hashlib.sha256(z.read(version+'/'+name)).hexdigest()==digest
    standard.with_suffix('.zip.sha256').write_text(hashlib.sha256(standard.read_bytes()).hexdigest()+'  '+standard.name+'\n')
continuation=workspace/'PneumoAI_Surumler/DEVAM_NOKTASI_TR.md'
continuation.write_text(f'''# Güncel V1 teslimi — 2 Aralık 2026

Sayısal dosya eki hatası V1/V2 kaynaklarında düzeltildi; regresyon testi önce FAIL, sonra PASS. MATLAB R2025b sentetik testleri ve gerçek V1 denetimi tamamlandı. Yeni sonuç: {s['RawImages']} ham, {s['Accepted']} kabul, {s['Excluded']} dışlama; orijinal 624 test korunuyor. dHash adayları doğrulanmış kopya değildir; ExactPixelMatch ve açıklayıcı summary alanları eklendi. Hasta kimliği belirsizliği giderilmiş sayılmamalı. V3-v5 bekliyor.

Gerçek çıktı: {out}
Rapor: {package/'V1_INCELEME_RAPORU_TR.md'}
İnceleme ZIP: {zip_path}
Günlük: {log}
Eski gerçek çıktı Desktop/PneumoAI_Ciktilar/v1 korunmuştur. Güncel kanıtlar V1 paketinin GERCEK_V1_SONUCLARI klasöründe. V2 gerçek veri tam çalıştırması yapılmadı. Aşağıdaki eski sayılar tarihsel kayıttır.

'''+continuation.read_text(encoding='utf-8-sig'),encoding='utf-8')
print(json.dumps({'summary':s,'excluded':dict(excluded),'zip':str(zip_path),'zip_bytes':zip_path.stat().st_size,'verification':'PASS: manifest, mlint, ZIP CRC and SHA256'},ensure_ascii=False,indent=2))
