from pathlib import Path
import csv, json, shutil, hashlib, zipfile, base64, html, subprocess

checks=Path(__file__).resolve().parent
workspace=checks.parents[2]
package=workspace/'PneumoAI_Surumler/v04_derin_ogrenme/Kaggle_UcSinif/v2_onisleme'
out=Path('C:/Users/ASUS/Desktop/PneumoAI_Ciktilar/v2_20261205')
v1=out.parent/'v1_kendim'
assert (out/'STATUS.txt').read_text().startswith('COMPLETED')
s=json.loads((out/'summary.json').read_text(encoding='utf-8-sig'))
def rows(p):
    with p.open(encoding='utf-8-sig',newline='') as f:return list(csv.DictReader(f))
before=rows(v1/'manifest.csv');after=rows(out/'manifest_processed.csv')
assert len(before)==len(after)
for a,b in zip(before,after):
    for key in ['Path','OriginalSplit','Class','Group','PixelHash','Status','Split','DHash']:
        assert a[key]==b[key],(a['Path'],key)
assert (v1/'manifest.csv').read_bytes()==(out/'manifest_input.csv').read_bytes()
assert len(list((out/'images').rglob('*.png')))==s['GeneratedPNGs']==3*s['Accepted']
for r in after:
    for col in ['BaselinePath','ClahePath','GaussianPath']:
        if r['Status']=='ok': assert (out/r[col]).is_file()
        else: assert r[col]==''
padding=rows(out/'padding_by_class.csv')
stats='\n'.join(f"| {r['Class']} | {int(r['GroupCount'])} | %{100*float(r['mean_PaddingFraction']):.2f} |" for r in padding)
report=f'''# V2 gerçek veri ön işleme raporu — 5 Aralık 2026

V1'in sabit manifesti ve aynı satırları içeren V1.1 denetimi kullanıldı. Kaynak yeniden bölünmedi. V1/V1.1 klasörleri alternatif değildir: V1 etiket/bölünme, V1.1 denetim, V2 görüntü üretimidir.

## Sonuç

- Kabul edilen kaynak: {s['Accepted']}; üretilen uint16 PNG: {s['GeneratedPNGs']}.
- Yöntemler: baseline, CLAHE, CLAHE+Gaussian. Hedef: {s['TargetSize']}×{s['TargetSize']}.
- Orijinal test: {s['OriginalTest']}; ek tekilleştirilmiş test: {s['AdditionalDeduplicatedTest']}.
- Her kabul edilen kaynağın piksel hash'i V1 manifestiyle yeniden karşılaştırıldı.
- Her PNG geri okunup kaydedilen uint16 piksellerle eşitliği doğrulandı. En büyük normalize yuvarlama hatası: {s['MaxNormalizationError']:.10g}.
- Üretim sonrası bağımsız Python kontrolü: tüm satırlarda Path/OriginalSplit/Class/Group/PixelHash/Status/Split/DHash aynı; manifest_input byte düzeyinde V1 ile aynı; PNG sayısı ve bütün kabul edilen çıktı yolları doğru.
- Model eğitilmedi. Kalite/benzerlik uyarıları devam ediyor.

## Sınıfa göre ortalama padding

| Sınıf | Görüntü | Ortalama padding |
|---|---:|---:|
{stats}

Sınıflar arasındaki padding farkları ileride modelin çekim/çerçeve özelliklerini öğrenme riski açısından izlenmeli. Padding sınıf etiketine göre ayarlanmıyor; aynı geometri kuralı uygulanıyor. Ortalama farklar tek başına nedensellik veya model yanlılığı kanıtı değildir.

## Kod ve test kapsamı

Yeni giriş run_v2.m; cxr.preprocess hedef boyutu parametre alıyor ve geometri döndürüyor. CLAHE/Gaussian padding öncesinde uygulanıyor. Dar görüntüde güvenli CLAHE uygulanamıyorsa açık hata veriliyor. Kaynak ve çıktı klasörleri ayrı olmalı; mevcut çıktının üzerine yazılmıyor. Kimliği belirleyen CSV alanları açıkça karşılaştırılıyor; boş isteğe bağlı sütunlarda MATLAB tür çıkarımı hatası giderildi. DHash metin olarak korunuyor.

Son run_tests sentetik entegrasyon testleri; 64/32 hedef boyutları, 2×2 görüntü, aşırı ince görüntüde hata, %50 padding, sabit split, orijinal/ek test listesi ve PNG geri okuma kontrollerini içerir. Sentetik V1.1 girdisi test için fixture'dır; gerçek kalite denetimi diye sunulmaz. Gerçek üretimde kullanıcının v1_1_kendim dosyaları kullanıldı. Çalıştırma günlüğü TEST_SONUCU.log içinde.

## Açık sınırlar

V1.1'deki hasta kimliği belirsizliği, 2802 kalite bayrağı ve ayrıntılı skorlanmayan 3354 pHash çifti devam ediyor. DHashMax yapılandırmasının V1 listesini geriye dönük değiştirmemesi ve JPEG/döndürme/kontrast yanlış pozitif testleri V1.1 açık işleridir. Bunlar ön işlemeyi engellemez; eğitimden önce değerlendirme protokolü kapsamında ele alınmalı. Görsel filtreler hastalık başarısını artırdı iddiası yoktur. V3–V5 başlatılmadı.

## Dosyaların yeri

Gerçek çıktı: {out}
Kod: Desktop/PneumoAI_TEST/V2_GUNCEL
Kendi tekrar çalıştırmanız: V2_CALISTIR_TR.md. Görüntüler teslim ZIP'ine kopyalanmaz; aynı ortak çıktı klasöründen kullanılır. ZIP'te küçük rapor ve örnekler bulunur.
'''
(package/'RAPOR_TR.md').write_text(report,encoding='utf-8')
(package/'README_TR.md').write_text((package/'V2_CALISTIR_TR.md').read_text(encoding='utf-8'),encoding='utf-8')
(package/'DOGRULAMA_TR.md').write_text('Güncel kanıt: RAPOR_TR.md, TEST_SONUCU.log ve GERCEK_V2_SONUCLARI. MATLAB sentetik testleri ve gerçek üretim tamamlandı. Ayrıntılı sonuç ve sınırlılıklar RAPOR_TR.md içinde.\n',encoding='utf-8')
evidence=package/'GERCEK_V2_SONUCLARI';evidence.mkdir(exist_ok=True)
for name in ['STATUS.txt','summary.json','configuration.json','resize_padding.csv','padding_by_class.csv','example_Normal.png','example_Bacterial.png','example_Viral.png']:
    shutil.copy2(out/name,evidence/name)
shutil.copy2(checks/'v2_final_tests_and_real_20261205.log',package/'TEST_SONUCU.log')
proc=subprocess.run(['C:/Program Files/MATLAB/R2025b/bin/win64/mlint.exe',*[str(p) for p in package.rglob('*.m')]],capture_output=True)
lint=(proc.stdout+proc.stderr).decode('utf-8',errors='replace')
assert proc.returncode==0 and not any(line and not line.startswith('==========') for line in lint.splitlines()),lint
(package/'STATIC_CHECK.txt').write_text(lint,encoding='utf-8')
doc='<!doctype html><html lang="tr"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>PneumoAI V2 sonuçları</title><style>body{font:17px/1.6 system-ui;background:#f2f5f6;color:#17303c;margin:0}main{max-width:1200px;margin:auto;padding:28px}section{background:white;padding:24px;margin:20px 0;border-radius:12px}img{width:100%}table{border-collapse:collapse}td,th{padding:10px;border:1px solid #ddd}</style><main><h1>V2 gerçek görüntü üretimi tamamlandı</h1>'
doc+=f'<p>{s["Accepted"]} kaynak → {s["GeneratedPNGs"]} PNG. Her yöntemde aynı eğitim/validation/test bölünmesi kullanıldı. Tüm PNG dosyaları geri okunarak doğrulandı.</p>'
for cls in ['Normal','Bacterial','Viral']:
    data=base64.b64encode((out/f'example_{cls}.png').read_bytes()).decode()
    doc+=f'<section><h2>{cls} — eğitim grubundan örnek</h2><p>Soldan sağa: kaynak, baseline, CLAHE, CLAHE+Gaussian.</p><img alt="{cls} yöntem karşılaştırması" src="data:image/png;base64,{data}"></section>'
doc+='<section><h2>Nasıl kontrol edebilirim?</h2><p>Üç yöntemin boyutu aynı olmalı; görüntü esnetilmeden merkezde yer almalı. CLAHE kontrastı, Gaussian yumuşatmayı değiştirir. Daha hoş görünüm daha başarılı tanı anlamına gelmez. Geometri ve piksel kontrolleri üretimde ayrıca yapıldı.</p><p>Model henüz eğitilmedi. V1.1 inceleme uyarıları devam ediyor.</p></section></main></html>'
(evidence/'V2_GORSEL_SONUCLAR.html').write_text(doc,encoding='utf-8')
(package/'SHA256SUMS.txt').write_text(''.join(hashlib.sha256(f.read_bytes()).hexdigest()+'  '+f.relative_to(package).as_posix()+'\n' for f in sorted(package.rglob('*')) if f.is_file() and f.name!='SHA256SUMS.txt' and not f.name.endswith('.bak')),encoding='utf-8')
zpath=package.parent/'TESLIM_ZIP/PneumoAI_Kaggle_V2_20261205.zip'
with zipfile.ZipFile(zpath,'w',zipfile.ZIP_DEFLATED) as z:
    for f in sorted(package.rglob('*')):
        if f.is_file() and not f.name.endswith('.bak'): z.write(f,'V2_GUNCEL/'+f.relative_to(package).as_posix())
with zipfile.ZipFile(zpath) as z:
    assert z.testzip() is None
    for line in z.read('V2_GUNCEL/SHA256SUMS.txt').decode().splitlines():
        h,n=line.split('  ',1);assert hashlib.sha256(z.read('V2_GUNCEL/'+n)).hexdigest()==h
zpath.with_suffix('.zip.sha256').write_text(hashlib.sha256(zpath.read_bytes()).hexdigest()+'  '+zpath.name+'\n')
print(json.dumps({'result':s,'independent_checks':'PASS','zip':str(zpath),'padding':padding},ensure_ascii=False,indent=2))
