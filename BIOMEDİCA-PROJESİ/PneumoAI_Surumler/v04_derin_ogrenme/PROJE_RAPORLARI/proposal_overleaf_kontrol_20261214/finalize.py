from pathlib import Path
from pypdf import PdfReader
import re, json, zipfile, hashlib, html

reports = Path(__file__).resolve().parent.parent
project = reports / 'PneumoAI_Overleaf_Proposal_20261214'
source = (project / 'main.tex').read_text(encoding='utf-8')
pdf = PdfReader(project / 'main.pdf')
assert len(pdf.pages) == 7
assert all(len(p.extract_text()) > 1000 for p in pdf.pages)
cites = {k for group in re.findall(r'\\cite\{([^}]+)\}', source) for k in group.split(',')}
bibs = set(re.findall(r'\\bibitem\{([^}]+)\}', source))
assert cites == bibs and len(bibs) == 11
log = (project / 'main.log').read_text(encoding='utf-8', errors='replace')
assert 'Overfull' not in log
assert not re.search(r'(Citation|Reference).*undefined', log)
assert '\\documentclass[conference]{IEEEtran}' in source
note = '''DOĞRULAMA — 14 Aralık 2026

Ana kaynak: main.tex. IEEEtran conference sınıfı, 7 sayfa, 11 kaynak.
Codex yerleşik LaTeX derleyicisi başarı döndürdü.
Tectonic ile PDF dışa aktarma exit 0 ile tamamlandı.
PDF pypdf ile tekrar açıldı; yedi sayfada metin var.
Bütün sayfalar PNG olarak render edildi ve sayfa görünümü incelendi.
Kaynakça anahtarları eksiksiz; overfull kutu ve tanımsız atıf/referans yok.
Tectonic/XeTeX günlüğünde başlangıç font eşleme, inputenc'in UTF-8 motorunda
yoksayılması ve kaynakçadaki uzun bağlantılar için underfull satır uyarıları var.
Görünür taşma/kesilme görülmedi. Derleme uyarısızmış gibi sunulmuyor.
Overleaf hesabında derleme yapılmadı; önerilen derleyici pdfLaTeX.
İsim/kurum düzenlemesi ve Overleaf derleyicisi sayfa kırılmalarını etkileyebilir.
MATLAB çalıştırılmadı; model, veri veya eğitim kodu değiştirilmedi.
Özgün Downloads/Chest_XRay_3Class_Proposal.pdf korunmuştur.
'''
(project / 'DOGRULAMA_TR.txt').write_text(note, encoding='utf-8')
archive = reports / 'PneumoAI_Overleaf_Proposal_20261214.zip'
assert not archive.exists(), 'Existing release must not be overwritten'
names = ['main.tex','main.pdf','README_OVERLEAF_TR.md','DEGERLENDIRME_TR.md','DOGRULAMA_TR.txt']
with zipfile.ZipFile(archive, 'w', zipfile.ZIP_DEFLATED) as z:
    for name in names:
        z.write(project/name, name)
with zipfile.ZipFile(archive) as z:
    assert z.testzip() is None
    for name in names:
        assert z.read(name) == (project/name).read_bytes()

update = '''## 14 Aralık 2026 — Overleaf proposal ve belge değerlendirmesi

Kullanıcının dört sayfalık Chest_XRay_3Class_Proposal.pdf belgesi incelendi; özgün dosya korunarak IEEEtran conference biçiminde İngilizce 7 sayfalık ileriye dönük proposal oluşturuldu. Konum: PROJE_RAPORLARI/PneumoAI_Overleaf_Proposal_20261214; aynı adlı ZIP. Ana amaç tek ResNet-50 + CLAHE/Gaussian ön işleme ile Normal/Bacterial/Viral sonucu veren MATLAB uygulaması. Çoklu model/hibrit/klasik sınıflandırıcı ve zorunlu segmentasyon kapsamı proposalda kaldırıldı. Bu düzenleme mevcut V3 kodunu veya deneylerini geriye dönük değiştirmez. Proposal geçmiş işlem veya gerçek sonuç içermez.

PDF derleme, 7 sayfa, 11 kaynak, sayfa görselleri ve ZIP bütünlüğü doğrulandı. Overleaf hesabında test yapılmadı; yerleşik derleyici ve yerel Tectonic kullanıldı. Yazar/kurum/numara yer tutucuları tamamlanmalı; öğretmenin yasaklı veri seti belgesi hâlâ doğrulanmalı. Teknik değerlendirme DEGERLENDIRME_TR.md içindedir.

Gerçek yazılım durumu ayrı tutulur: 20261213_002_v3_tam_egitim kaydı ve mevcut devam dosyası V3 tam eğitimin tamamlandığını bildirir; bu işlemde yeniden eğitim veya model yükleme yapılmadı. V4 uygulama entegrasyonu sonraki yazılım aşamasıdır. Aşağıdaki eski tarihli kayıtlar tarihsel bağlamdır.

'''
base = reports / 'PROJE_TEMELI_TR.md'
base.write_text(update + base.read_text(encoding='utf-8-sig'), encoding='utf-8')
continuation = reports.parent.parent / 'DEVAM_NOKTASI_TR.md'
continuation.write_text(update + continuation.read_text(encoding='utf-8-sig'), encoding='utf-8')
guide_note = '''## 14 Aralık 2026 — Proposal için güncel kapsam ve kanıt sınırı

İleriye dönük Overleaf proposalı tek ResNet-50 ve tek CLAHE + Gaussian zincirine odaklanır. MATLAB CLAHE başlangıcı NumTiles=[8 8], ClipLimit=0.01, uniform; Gaussian sigma=0.5 piksel, 3x3, replicate sınırı; ardından merkezli sıfır dolgu, 224x224. Adam 1e-4, batch 8, 10 epoch başlangıç bütçesi, tüm parametrelerde fine-tuning, eğitim sayılarından sınıf ağırlıkları ve doğrulama macro-F1 ile checkpoint seçimi önerilir. Bunlar bu belge işleminde denenmiş veya optimal bulunmuş ayarlar değildir. Sayısal mekanizma, gerekçe, risk ve doğrulama planı yeni main.tex içinde verilmiştir.

Görüntü korelasyonu yalnız kopya benzerliği incelemesi içindir; hastalık sınıflandırıcısı değildir. Doğrulanmış maskeler olmadan zorunlu segmentasyon ve Grad-CAM anatomik doğruluk iddiası yoktur. Test korunur, dosya grupları doğrulanmış hasta kimliği gibi sunulmaz. Yeni proposal eski V3 çoklu aday kodunu değiştirmez; bu işlemde MATLAB çalıştırılmadı. Gerçek V3 eğitim durumu için 20261213_002_v3_tam_egitim kaydı geçerlidir. Aşağıdaki eski durumlar kendi tarihlerine aittir.

'''
guide = reports / 'TEKNIK_GEREKCE_VE_SAVUNMA_REHBERI_TR.md'
guide.write_text(guide_note + guide.read_text(encoding='utf-8-sig'), encoding='utf-8')
guide_html = reports / 'TEKNIK_GEREKCE_VE_SAVUNMA_REHBERI_TR.html'
old_html = guide_html.read_text(encoding='utf-8-sig')
block = '<section style="padding:16px;border:1px solid #aaa"><h2>14 Aralık 2026 — Güncel proposal kapsamı</h2><p>' + html.escape(guide_note).replace('\n\n','</p><p>') + '</p></section>'
if '</head>' in old_html:
    old_html = old_html.replace('</head>', '</head>'+block, 1)
else:
    old_html = old_html.replace('</style>', '</style>'+block, 1)
guide_html.write_text(old_html, encoding='utf-8')

record = {
 'Id':'20261214_001_overleaf_proposal', 'Tarih':'14 Aralık 2026',
 'Baslik':'Kullanıcı proposalı incelendi; 7 sayfalık IEEE Overleaf paketi oluşturuldu',
 'Yapilan':'Dört sayfalık özgün PDF incelendi ve korundu. MATLAB uygulaması odaklı, geçmiş sonuç içermeyen İngilizce proposal, Türkçe değerlendirme, yükleme yönergesi, main.tex/main.pdf ve ZIP hazırlandı. Önceki uygulama odaklı proposal yönelimi bu yeni kayıtla süreklilik belgelerine işlendi. MATLAB kodu ve veri değişmedi.',
 'Dogrulama':'Yerleşik LaTeX compile success; Tectonic exit 0; pypdf 7 sayfa; 11 kaynak anahtarı eşleşmesi; tüm sayfalar render ve görsel kontrol; overfull/tanımsız atıf yok; ZIP CRC ve beş dosyanın bayt eşitliği geçti. Tectonic font/inputenc ve kaynakça underfull uyarıları DOGRULAMA_TR.txt içinde açıklandı.',
 'AcikKalan':'Gerçek ekip adları/kurum/numaralar ve takvim doldurulacak. Yasaklı veri seti belgesi erişilebilir değildi; uygunluk onayı verilmedi. Overleaf web hesabında test edilmedi. Klinik doğrulama ve hasta bağımsızlığı iddiası yok.',
 'SonrakiAdim':'Kullanıcı ZIP dosyasını Overleaf Upload Project ile açıp main.tex üzerinde ekip bilgilerini tamamlayacak; pdfLaTeX ile son derleme ve sayfa sayısı kontrolü yapacak. Ayrı yazılım işinde V4 uygulama entegrasyonu bekliyor.',
 'DurumOzeti':'Yeni proposal: PneumoAI_Overleaf_Proposal_20261214, 7 sayfa/IEEE/tek ResNet-50/MATLAB uygulaması. Gerçek proje durumu 13 Aralık tam eğitim kaydına göre V3 tamamlandı, V4 bekliyor; bu işlem yalnız belge üretimi ve kontrolüdür. Proposala gerçekleşmiş eğitim sonuçları eklenmedi.'
}
(Path(__file__).parent / 'kayit.json').write_text(json.dumps(record, ensure_ascii=False, indent=2), encoding='utf-8')
print(json.dumps({'pages':7,'references':len(bibs),'zip_files':len(names),'zip_bytes':archive.stat().st_size,'zip_sha256':hashlib.sha256(archive.read_bytes()).hexdigest()},indent=2))
