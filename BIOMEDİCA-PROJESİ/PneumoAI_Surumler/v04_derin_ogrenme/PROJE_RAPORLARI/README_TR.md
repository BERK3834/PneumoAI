# Proje raporlarını kullanma

Okumak için önce TUM_SUREC_VE_GUNCEL_DURUM_TR.md, sonra SON_ISLEM_RAPORU_TR.md dosyasını aç. islem_gecmisi önceki işlem kayıtlarını saklar. Raporlar her anlamlı proje işlemi sonrası güncellenir; terminali veya MATLAB'ı arka planda izleyen bir hizmet yoktur.

Yeni işlem kaydı için örnek *_girdi.json dosyasını yeni bir adla kopyala. Id alanını tarih ve artan sıra numarasıyla değiştir. Yapilan, Dogrulama, AcikKalan, SonrakiAdim ve DurumOzeti alanlarını kanıtlara göre doldur. Tarih alanına işlem tarihini yaz. Projenin genel bilgileri değişmişse PROJE_TEMELI_TR.md dosyasını da güncelle.

Bu klasörde PowerShell açıp çalıştır:

```powershell
.\Rapora-Ekle.ps1 -KayitDosyasi '.\yeni_islem_girdi.json'
```

Aynı Id tekrar kullanılırsa komut durur; eski kayıt değiştirilmez. Yeni bir kayıt düzeltme olarak eklenebilir. Ana raporlar geçmiş kayıtlardan yeniden oluşturulduğundan doğrudan onlarda elle düzeltme yapmak yerine kaynak dosyayı/kaydı düzeltme kaydıyla güncelle. Rapor yazıcısı içeriğin bilimsel doğruluğunu otomatik doğrulamaz; test sonucu ve dosya yolu kaydı giren kişi tarafından kontrol edilmelidir. Kullanıcı günlük kullanımda bu komutu çalıştırmak zorunda değil; Codex proje işlemlerinin sonunda bu kaydı oluşturacak.

Son teknik V1.1 işlem raporu islem_gecmisi/20261202_001_v1_1_gercek_denetim.md içindedir. SON_ISLEM_RAPORU_TR.md bugün raporlama düzeninin kurulmasını anlatır.
