# v02 — Eğitilmiş başlangıç modeli

Gerçek V6 verisiyle eğitilen model `model/model.mat` içindedir.
Model lojistik regresyondur; CNN değildir. Ek eğitim aracı kurulumu gerekmez.
Yeniden eğitim: ön işleme sonrası bu klasörde `train_version` çalıştırın.
Mevcut çıktı üzerine yazılmaz; gerekirse `train_version(dataDir, yeniOutputDir)` kullanın.
Ölçümler `model/metrics.json`, tahminler `model/test_predictions.csv` içindedir.

Ayrıntılar: `PROJE_REHBERI_TR.md`. Ön işleme seçenekleri: `ON_ISLEME_TR.md`.
Son teslim doğrulaması: `TESLIM_DURUMU_TR.md`.
