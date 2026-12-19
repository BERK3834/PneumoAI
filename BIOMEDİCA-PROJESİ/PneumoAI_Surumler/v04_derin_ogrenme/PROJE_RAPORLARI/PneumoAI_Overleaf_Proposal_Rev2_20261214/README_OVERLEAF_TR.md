# Overleaf kullanım rehberi

Bu paket, Chest_XRay_3Class_Proposal.pdf taslağını temel alan İngilizce, ileriye dönük bir proje önerisidir. IEEEtran conference sınıfı kullanılır. Ana teslim tek ResNet-50 ile Normal/Bacterial/Viral sınıflandırması yapan MATLAB uygulamasıdır.

## Dosyalar

- `main.tex`: Düzenlenecek tüm LaTeX kodu. Metin, tablolar, iş akışı çizimi ve kaynakça bu dosyadadır.
- `main.pdf`: Yerelde derlenmiş okuma kopyası.
- `DEGISIKLIKLER_TR.md`: İlk taslağın değerlendirmesi ve yapılan teknik düzeltmeler.
- `README_OVERLEAF_TR.md`: Bu yönerge.

## ZIP ile açma

1. `PneumoAI_Overleaf_Proposal_Rev2_20261214.zip` dosyasını al.
2. Overleaf hesabında **New Project → Upload Project** seç.
3. ZIP dosyasını yükle; `main.tex` dosyasını aç.
4. Proje ayarlarında **Main document: main.tex**, **Compiler: pdfLaTeX** seç.
5. **Recompile** düğmesine bas.
6. Yazar, kurum ve öğrenci numarası yer tutucularını değiştir. Gerçek grup büyüklüğüne göre isim sayısını düzenle.
7. Veri seti izin kontrolünü tamamla; PDF önizlemesini son kez incele ve **Download PDF** ile indir.

## Yalnız kodla açma

Overleaf'te boş proje açıp `main.tex` dosyasının bütün içeriğini verilen `main.tex` ile değiştirmen de yeterlidir. Kaynaklar dosyanın sonundaki `thebibliography` bölümündedir; ayrı `.bib` dosyası veya BibTeX çalıştırması gerekmiyor. İş akışı TikZ ile çizilir; dışarıdan resim yüklemek gerekmiyor.

## Düzenleme notları

- Sayfa düzeni IEEEtran sınıfına bırakıldı. Kenar boşluklarını daraltan veya yapay biçimde sayfa sayısını artıran ayar kullanılmadı.
- İsim, kurum veya metin değişiklikleri sayfa kırılmalarını etkileyebilir. Son Overleaf çıktısının 6–7 sayfa aralığını tekrar kontrol et.
- Proposaldaki sayılar başlangıç tasarım tercihleridir; deney sonucu değildir. Ölçülmemiş doğruluk/başarı oranı ekleme.
- Dersin yasaklı veri seti belgesi kontrol edilmeden kesin “izinli” ifadesini kullanma.
- Tam çalışmanın sonradan hazırlanacak raporu, gerçek yöntem ve sonuçlara göre ayrıca güncellenecektir. Bu belge yalnız proposal içindir.

Yerel PDF derleme ve sayfa kontrolünün ayrıntıları ayrıca `DOGRULAMA_TR.txt` dosyasında verilecektir.
