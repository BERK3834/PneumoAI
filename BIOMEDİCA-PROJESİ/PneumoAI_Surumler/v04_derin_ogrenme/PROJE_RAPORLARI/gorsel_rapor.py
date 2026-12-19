"""Build a read-only, self-contained HTML view of existing V1/V1.1 outputs."""
import argparse
import base64
import collections
import csv
import html
import json
from pathlib import Path


def read_csv(path):
    with path.open(encoding='utf-8-sig', newline='') as f:
        return list(csv.DictReader(f))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--v1', type=Path, required=True)
    parser.add_argument('--v11', type=Path, required=True)
    parser.add_argument('--dataset', type=Path, required=True)
    parser.add_argument('--test-log', type=Path, required=True)
    parser.add_argument('--reference', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=False)
    s = json.loads((args.v11 / 'summary.json').read_text(encoding='utf-8-sig'))
    v = json.loads((args.v1 / 'summary.json').read_text(encoding='utf-8-sig'))
    rows = read_csv(args.v1 / 'manifest.csv')
    good = [r for r in rows if r['Status'] == 'ok']
    checks = []

    def check(label, passed, detail):
        checks.append(dict(Kontrol=label, Gecti=bool(passed), Kanit=detail))

    for name, folder in [('V1', args.v1), ('V1.1', args.v11)]:
        check(name + ' işlemi tamamlandı', (folder / 'STATUS.txt').read_text().startswith('COMPLETED'), str(folder / 'STATUS.txt'))
    check('Yapay veri testinde PASS kaydı var', 'PASS:' in args.test_log.read_text(encoding='utf-8', errors='replace'), str(args.test_log))
    check('Kaynak / kabul / dışlama sayıları tutarlı', len(rows) == v['RawImages'] == s['SourceImages'] and len(good) == s['Accepted'] == v['Accepted'] and len(rows)-len(good) == s['Excluded'] == v['Excluded'], 'manifest.csv satırları summary.json ile bağımsız olarak karşılaştırıldı.')
    source_paths = set()
    source_test = set()
    for split in ['train', 'val', 'test']:
        for cls in ['NORMAL', 'PNEUMONIA']:
            for f in (args.dataset / split / cls).rglob('*'):
                if f.is_file() and f.suffix.lower() in ['.jpeg', '.jpg', '.png']:
                    name = f.relative_to(args.dataset).as_posix()
                    source_paths.add(name)
                    if split == 'test':
                        source_test.add(name)
    norm = lambda r: r['Path'].replace('\\', '/')
    check('Kaynak dosyaların tümü manifestte', source_paths == {norm(r) for r in rows}, 'Klasörlerdeki dosya adları karşılaştırıldı; piksel karmaları bu kontrolde yeniden hesaplanmadı.')
    test_rows = [r for r in rows if r['OriginalSplit'] == 'test']
    check('Orijinal test üyeleri korundu', source_test == {norm(r) for r in test_rows} and all(r['Split']=='test' and r['Status']=='ok' for r in test_rows), f'{len(source_test)} kaynak test dosyası; hiçbiri eğitim veya validation grubuna taşınmamış.')
    for key, title in [('PixelHash', 'Kayıtlı tam piksel hash'), ('Group', 'Dosya grubu')]:
        overlap = set()
        for a, b in [('train','validation'), ('train','test'), ('validation','test')]:
            overlap |= {r[key] for r in good if r['Split']==a} & {r[key] for r in good if r['Split']==b}
        check(title + ' splitler arasında çakışmıyor', not overlap, f'Çakışan kayıtlı değer: {len(overlap)}. Hasta kimliği bağımsızlığı kanıtı değildir.')
    original = read_csv(args.v11 / 'original_test_manifest.csv')
    dedup = read_csv(args.v11 / 'deduplicated_test_manifest.csv')
    first = {}
    for r in test_rows:
        first.setdefault(r['PixelHash'], norm(r))
    check('İki test listesi doğru oluşturulmuş', {norm(r) for r in original} == source_test and len(original)==len(source_test) and [norm(r) for r in dedup] == list(first.values()) and len(dedup)==s['DeduplicatedTest'], f'Orijinal {len(original)}, ilk manifest sırasına göre tekilleştirilmiş {len(dedup)}.')
    quality = read_csv(args.v11 / 'image_quality.csv')
    flagged = sum(r['QualityReviewRequired'].lower() in ['1','true'] for r in quality)
    check('Kalite tablosu özete uyuyor', len(quality)==len(rows) and flagged==s['QualityReviewRequired'], f'{flagged} inceleme bayrağı; kalite nedeniyle otomatik silme yok.')
    reference = read_csv(args.reference)
    keys = ['Path','OriginalSplit','Class','Group','PixelHash','Status','Split']
    check('Önceki doğrulanan V1 ile aynı bölünme', [[r[k] for k in keys] for r in rows] == [[r[k] for k in keys] for r in reference], 'Dosya, etiket, grup, kayıtlı hash, kabul durumu ve split birebir karşılaştırıldı.')
    counts = collections.Counter((r['Split'],r['Class']) for r in good)
    matrix = [[counts[sp, c] for c in v['Classes']] for sp in v['CountRows']]
    check('Üç sınıfın dağılımı özete uyuyor', matrix==v['Counts'] and all(x>0 for row in matrix for x in row), 'Her splitte üç sınıf da mevcut.')
    metrics = dict(V1=v, V11=s, Kontroller=checks, Tarih='5 Aralık 2026', PikselHashYenidenHesaplandi=False)
    (args.output/'KONTROL_SONUCU.json').write_text(json.dumps(metrics, ensure_ascii=False, indent=2), encoding='utf-8')

    esc = html.escape
    def number(n):
        return f'{n:,}'.replace(',', '.')
    def figure(filename, title, caption):
        raw = (args.v11 / filename).read_bytes()
        assert raw.startswith(b'\x89PNG\r\n\x1a\n')
        return f'<section><h2>{esc(title)}</h2><p>{esc(caption)}</p><img alt="{esc(title)}" src="data:image/png;base64,{base64.b64encode(raw).decode()}"></section>'
    passed = all(c['Gecti'] for c in checks)
    verdict = 'Dosya ve bölünme kontrolleri geçti' if passed else 'Kontrol hatası var — ayrıntıları incele'
    cards = ''.join(f'<div class="card"><strong>{number(n)}</strong><span>{esc(label)}</span></div>' for label,n in [('Kaynak görüntü',len(rows)),('Kabul edilen',len(good)),('Dışlanan',s['Excluded']),('Orijinal test',len(original))])
    table = ''.join('<tr><th>'+sp+'</th>'+''.join(f'<td>{number(n)}</td>' for n in row)+f'<td>{number(sum(row))}</td></tr>' for sp,row in zip(['Eğitim','Validation','Test'],matrix))
    checklist = ''.join(f'<details><summary>{"✓ GEÇTİ" if c["Gecti"] else "✕ HATA"} · {esc(c["Kontrol"])}</summary><p>{esc(c["Kanit"])}</p></details>' for c in checks)
    doc = '''<!doctype html><html lang="tr"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>PneumoAI · V1.1 görsel kontrol</title>
<style>body{margin:0;background:#f2f5f6;color:#17303c;font:16px/1.6 system-ui,sans-serif}main{max-width:1080px;margin:auto;padding:32px 20px}h1{font-size:clamp(28px,4vw,42px);line-height:1.2}h2{font-size:22px}header{border-top:5px solid #087f82;padding-top:14px}small{color:#506774}.cards{display:grid;grid-template-columns:repeat(auto-fit,minmax(180px,1fr));gap:14px}.card,section{background:white;border:1px solid #d9e3e7;border-radius:12px;padding:22px;margin:18px 0}.card strong{display:block;font-size:34px;color:#087f82}.card span{display:block}img{display:block;width:100%;height:auto}table{border-collapse:collapse;width:100%}th,td{padding:12px;border-bottom:1px solid #d9e3e7;text-align:right}th:first-child{text-align:left}.status{background:#d9f2e6;padding:16px;border-radius:8px}.warning{background:#fff2d5;border-left:5px solid #b87900;padding:18px}details{padding:12px 0;border-bottom:1px solid #d9e3e7}summary{cursor:pointer;font-weight:600}code{overflow-wrap:anywhere}footer{font-size:14px;color:#506774}@media print{body{background:white}section{break-inside:avoid}}</style><main>'''
    doc += f'<header><small>PNEUMOAI / KULLANICI ÇALIŞTIRMASI / 5 ARALIK 2026</small><h1>V1.1 çalışmam doğru tamamlandı mı?</h1><p class="status">{verdict}. Bu sayfa mevcut çıktı dosyalarından oluşturuldu.</p><p>Önce aşağıdaki sayı ve grafikleri incele. Kontrol satırlarına tıklayarak dayandıkları kanıtı görebilirsin. Bu dosya çift tıklanarak açılır ve internet gerektirmez.</p></header><div class="cards">{cards}</div>'
    doc += '<p class="warning"><b>İşlem tamamlandı; veri incelemesi sürüyor.</b> Model eğitilmedi, hastalık tahmini veya başarı yüzdesi üretilmedi. Yeşil kontroller dosya ve bölünme tutarlılığını gösterir; klinik uygunluk ve hasta bağımsızlığı garantisi vermez.</p>'
    doc += f'<section><h2>1 · Eğitim ve test düzeni</h2><p>Validation, geliştirme havuzunun yaklaşık %20’si. Orijinal test sabit tutuldu.</p><table><tr><th>Bölüm</th><th>Normal</th><th>Bacterial</th><th>Viral</th><th>Toplam</th></tr>{table}</table></section>'
    doc += f'<section><h2>2 · Bağımsız dosya kontrolleri</h2>{checklist}</section>'
    doc += figure('split_distribution.png','3 · Sınıflar her grupta var mı?','Her grupta üç sınıfın sütununu görmelisin. Sütunların eşit olmaması hata değildir; veri dengeli değil. Bu grafikte model başarısı gösterilmiyor.')
    doc += figure('class_retention_comparison.png','4 · Hangi sınıfta daha çok veri dışlandı?','Bacterial sınıfında daha fazla dışlama var. Bu durum kayıtlı nedenlerle açıklanıyor; dosya grubu çakışması aynı hasta olduğunun kanıtı değildir.')
    doc += figure('image_quality_distribution.png','5 · Görüntü parlaklıkları nasıl dağılıyor?','Yatay eksen normalize ortalama parlaklık, dikey eksen görüntü sayısıdır. Grafik tek başına görüntünün tanı için uygunluğunu göstermez.')
    doc += figure('quality_review_examples.png','6 · İnceleme için işaretlenen gerçek örnekler','Bunlar eğitim grubundan seçilmiş kalite uyarısı örnekleri. Karanlık kenar, düşük kontrast ve küçük boyut gibi nedenler görülebilir. Uyarı hastalık etiketi veya kesin bozuk görüntü kararı değildir.')
    sim = s['Similarity']
    doc += f'<section><h2>7 · Sarı uyarılar nasıl okunur?</h2><ul><li>{number(flagged)} görüntü kalite incelemesi için işaretlendi; bunlar otomatik silinmedi.</li><li>{number(sim["PHashShortlisted"])} pHash aday çiftinin {number(sim["SSIMAndNCCEvaluated"])} tanesinde ayrıntılı SSIM/NCC hesaplandı; kalanlar ayrıntılı incelenmedi.</li><li>Ek tekilleştirilmiş test {len(dedup)} görüntü içeriyor. Orijinal {len(original)} görüntü yerinde duruyor.</li><li>Şüpheli çift sayısı, kesin kopya görüntü sayısı değildir.</li></ul><p>COMPLETED yalnız işlemin bitmesi; ReviewRequired ise inceleme konusu olması demektir. İki durum birlikte görülebilir.</p></section>'
    doc += '<section><h2>Sonraki adım</h2><p>Kullanıcı çalıştırması doğrulandı. V2’ye geçiş hazırlığında hedef boyut/padding kayıtları, uç görüntüler ve eksik dönüşüm testleri ele alınmalı. Bu rapor oluşturulurken V2 üretimi veya CNN eğitimi başlatılmadı.</p><p>Temp klasöründe görünen 50/55 görüntü, testlerin oluşturduğu yapay örneklerdir; test bitince geçici klasör silinir. Gerçek veri raporları aşağıdaki kalıcı klasörlerdedir.</p></section>'
    doc += '<footer><p>Kaynak V1: <code>'+esc(str(args.v1))+'</code><br>Kaynak V1.1: <code>'+esc(str(args.v11))+'</code></p><p>Sayfa kayıtlı sonuçların anlık kopyasıdır; yeni çalıştırmadan sonra yeniden oluşturulmalıdır. Grafikler MATLAB çıktı dosyalarından gömüldü. Tarayıcıda görsel kontrol otomasyonu yapılmadı; kaynak veriler ve HTML içeriği dosya düzeyinde denetlendi.</p></footer></main></html>'
    path=args.output/'V1_1_GORSEL_KONTROL.html'
    path.write_text(doc, encoding='utf-8')
    assert doc.count('data:image/png;base64,')==4
    print(json.dumps({'report':str(path.resolve()),'checks':len(checks),'passed':sum(c['Gecti'] for c in checks)},ensure_ascii=False))
    if not passed:
        raise SystemExit('At least one recorded check failed; inspect KONTROL_SONUCU.json')


if __name__=='__main__':
    main()
