# V3.1 tam deney sonuçları incelendi

Tarih: 17 Aralık 2026

## Yapılan işlem

17 Aralık 2026: kullanıcı V3.1 full tamamladı; çıktı Desktop/PneumoAI_Ciktilar/v31_full_20261217_204508_771. SVMCompleted=true;3derin aday;624test;maskeler olmadığı için ROI yok. Doğrulama makroF1: SVM .6973600,ResNet18 enhanced .8211972,ResNet50 enhanced .8158966,ResNet50 baseline .8242025;seçilen ResNet50 baseline. Test doğruluk .7772435897 (485/624),makroF1 .7683582493,makroAUC .9294042265. Normal148/234,Bacterial212/242,Viral125/148 doğru. Viral precision .5458515;74Normal→Viral. Önceki V3 test doğruluğu .7948718; yeni sürümde artış kanıtlanmadı, değişen çoklu ayarlar nedeniyle tek filtreye nedensel bağlanmaz. Yeni eğitim başlatılmadı. Sonraki iş40referans maske/segmentasyon kontrolü ve V4; test sonuçlarına göre hiperparametre ayarı yok.

## Doğrulama ve kanıt

Kullanıcı günlüğü,STATUS=COMPLETED,candidates.csv,selection_locked.json,test_metrics.json,test_roc.json,svm_validation.json doğrudan okundu. MATLAB yeniden çalıştırılmadı; model yükleme bu incelemede yapılmadı.

## Açık kalanlar

40 öğrenci referans maskesi,ROI doğrulaması,V4;hasta bağımsızlığı/klinik doğrulama yok. Test önceden görüldü.

## Sonraki adım

Yeni eğitim tekrarı olmadan maske çizim ve kontrolü; geçerse ROI deneyini önceden belirlenmiş doğrulama planıyla yürütme; V4 entegrasyonu.

