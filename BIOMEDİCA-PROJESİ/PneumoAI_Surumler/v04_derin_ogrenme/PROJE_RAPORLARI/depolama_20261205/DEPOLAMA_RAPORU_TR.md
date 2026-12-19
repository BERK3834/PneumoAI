# Disk ve uygulama inceleme raporu — 5 Aralık 2026

Tarama: 1,565,213 dosyanın boyut bilgisi; 539 erişim hatası, 132 atlanan bağlantı/reparse girdisi. Hiçbir dosya silinmedi, uygulama kaldırılmadı. İçerik/şifre/anahtar okunmadı.

Boyutlar GiB (1024³ bayt) olarak mantıksal dosya uzunluklarıdır. Sıkıştırma, hardlink, erişilemeyen alanlar ve kullanım sırasında değişiklikler nedeniyle gerçek boşalacak alan farklı olabilir. Üst klasör ve alt klasör boyutlarını birbirine eklemeyin. Tüm Windows sistem alanları taranmadı. Uygulamaların kullanılmadığına ilişkin güvenilir kullanım kaydı incelenmedi; aşağıdaki kararlar koşulludur.

| Tür | Öğe | GiB | Değerlendirme |
|---|---|---:|---|
| Oyun | GTA V | 120.32 | Oynamıyorsan oyun başlatıcısından kaldırılabilir. Kullanılmadığı doğrulanmadı. |
| Oyun | FC 26 | 58.77 | Oynamıyorsan Steam/EA üzerinden kaldır. İki kayıt aynı klasöre bağlı; boyutu iki kez sayma. |
| Oyun | VALORANT | 33.13 | Oynamıyorsan uygulama kaldırma aracı üzerinden değerlendir. |
| Kişisel veri | GTA video klipleri | 9.05 | Kişisel kayıtlar; izle, gerekiyorsa başka diske taşı. Gereksiz olduğu varsayılamaz. |
| Geliştirme | Android emülatör sistemleri | 10.57 | Kullanılmayan sanal cihaz/sistem imajlarını SDK yöneticisinden kaldırma adayı; çalışan projeleri kontrol et. |
| Önbellek | npm önbelleği | 3.11 | Paket yöneticisiyle temizlik adayı; ileride yeniden indirme gerekir. |
| Önbellek | Gradle önbelleği | 2.60 | Android/Java derlemeleri kapalıyken değerlendirilir; sonraki derleme yeniden indirebilir. |
| Önbellek | uv önbelleği | 2.25 | Paket yöneticisiyle temizlik adayı. Uygulama ortamlarının dosya paylaşımı nedeniyle fiziksel kazanım farklı olabilir. |
| Önbellek | VS Code eklenti paketleri | 1.69 | Kurulu eklentilerden ayrı paket önbelleği; VS Code kapalıyken temizlik adayı. |
| Önbellek | Spotify Data | 2.04 | Spotify içinden önbellek temizleme adayı; tekrar indirme olabilir. |
| Geçici | Kullanıcı Temp | 1.95 | Windows geçici dosya temizliği ile değerlendir; kullanımda olan dosyaları atla. |
| Kurulum/yedek | Autodesk WI | 2.72 | Muhtemel kurulum dosyaları; kurulum ve onarım gereksinimi doğrulanmadan silme. |
| Kurulum/yedek | nRF indirilenleri | 1.95 | İndirilen araç paketleri; etkin SDK kurulum ilişkisini kontrol et. |
| Kurulum/yedek | Keil Backup.001 | 3.01 | Yedek adını taşıyor; içeriğin ve geri dönüş ihtiyacının doğrulanması gerekir. |
| Eski sürüm | Office 2007 Office12 | 0.53 | 365 de kurulu. 2007 gerekmiyorsa Programlar üzerinden kaldırma adayı; Office klasörünü bütünüyle silme. |
| İnceleme gerekli | Kullanıcı kökündeki Git geçmişi | 16.23 | 16 GiB büyük bir depo geçmişi; depo ilişkisi ve yedek doğrulanmadan silme. Git geçmişini değiştirmedik. |
| Korunacak | MATLAB R2025b | 8.45 | PneumoAI için aktif gereksinim; sırf büyük olduğu için kaldırılmamalı. |
| Geliştirme | STM32CubeIDE | 3.78 | Elektronik projelerinde kullanıyorsan gerekli; kullanılmıyorsa kaldırma adayı. |
| Geliştirme | Visual Studio Build Tools | 3.36 | Derleyici kullanan projeler için gerekebilir; bağımlılık kontrolünden sonra karar ver. |

## Somut temizlik önceliği

Önce kullanılmayan oyunlar için karar ver: tek başına GTA V yaklaşık120 GiB alan kullanıyor. Oyunları koruyacaksan npm, Gradle, uv, VS Code paket ve Spotify önbellekleri toplam yaklaşık11,7 GiB mantıksal alan içeriyor; bu toplam garantili boşalma değildir. Temp buna ek adaydır. Kişisel GTA video klipleri9,05 GiB; ancak bunlar kullanıcı içeriğidir.

## Büyük ama doğrudan silinmemesi gerekenler

- Kullanıcı .git klasörü16,23 GiB: Git geçmişi olabilir. Otomatik temizlik adayı değil.
- Windows Installer3,09 GiB, ProgramData/Package Cache1,23 GiB: onarım/kaldırma bileşenleri; elle silme.
- C:/pagefile.sys yaklaşık12,04 GiB ve hiberfil.sys6,25 GiB: Windows tarafından yönetilen sistem dosyaları; bu rapor bunları silmeyi önermiyor.
- WebView2, Visual C++ ve .NET çalışma zamanları diğer uygulamalar tarafından kullanılabilir.
- MATLAB, ham chest_xray veri seti, V1/V1.1 manifestleri ve aktif V2 sonucu proje için korunmalı.

## Yinelenmiş kayıt ile yinelenmiş dosya ayrımı

FC26 iki kurulum kaydı aynı klasöre işaret ediyor; iki oyun kopyası kanıtı yok. Microsoft365 tr-tr/en-gb aynı kurulum klasöründe; iki bağımsız Office kurulumu gibi toplanmadı. Office2007 ise ayrı eski sürüm kaydı ve Office12 klasörü içeriyor.

Desktop/archive.zip2,29 GiB açılmış veriyle birlikte mevcut. Yeniden indirme/yedek ihtiyacına göre harici diske taşıma adayıdır. İç içe chest_xray/chest_xray1,15 GiB ek veri ağacı var; bu oturumda tüm dosyaların kopyalığı hash ile doğrulanmadı ve silme önerisi kesinleştirilmedi.

## Tam yollar ve envanter

Adayların tam yolları TEMIZLIK_ADAYLARI.csv; ölçülen klasörler KLASOR_BOYUTLARI.csv; en büyük100 dosya BUYUK_DOSYALAR.csv; klasik uygulamalar kurulu_uygulamalar.json ve Store envanteri store_uygulamalari.json içindedir. Store listesi sistem bileşenlerini de içerir; sayı uygulama sayısıyla eş anlamlı değildir.