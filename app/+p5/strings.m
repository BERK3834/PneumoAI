function s=strings(lang)
if nargin<1,lang='TR';end;k=1;if strcmpi(lang,'EN'),k=2;end
D=struct;
D.open={'Görüntü aç','Open image'};D.export={'Dışa aktar','Export'};D.language={'Dil','Language'};D.original={'Orijinal','Original'};D.processed={'Modelin gördüğü','Model input'};D.heat={'Isı haritası','Heat map'};D.lung={'Akciğer bölgesi','Lung region'};D.details={'Ayrıntılar','Details'};
D.ready={'Bir görüntü seçin.','Choose an image.'};D.waiting={'Görüntü bekleniyor','Waiting for image'};D.loading={'Hazırlanıyor…','Preparing…'};D.result={'Model sonucu','Model output'};D.normal={'Normal','Normal'};D.bacterial={'Bakteriyel','Bacterial'};D.viral={'Viral','Viral'};
D.scoreNote={'Skorlar model çıktısıdır, olasılık değildir.','Scores are model outputs, not probabilities.'};D.footer={'Eğitim amaçlı prototiptir; tıbbi tanı yerine geçmez.','Educational prototype; not for medical diagnosis.'};
D.fullNote={'Bu sürümde model tüm görüntüye bakar; akciğer bölgesi yalnız gösterim içindir.','This model uses the full image; the lung region is shown for inspection only.'};D.found={'Akciğer bölgesi otomatik işaretlendi (gösterim amaçlı; model tüm görüntüye bakar).','The lung region was marked automatically (display only; the model uses the full image).'};D.notFound={'Akciğer bölgesi bu görüntüde otomatik bulunamadı; tüm görüntü kullanıldı.','The lung region could not be found automatically; the full image was used.'};
D.arch={'Mimari','Architecture'};D.method={'Yöntem','Method'};D.full={'Tam görüntü','Full image'};D.hash={'Model SHA-256','Model SHA-256'};D.crop={'Akciğer kırpması: kullanılmadı','Lung crop: not used'};D.feature={'Öznitelik','Feature'};D.value={'Değer','Value'};
D.error={'Dosya açılamadı. Görüntü dosyası seçtiğinizden emin olun.','Could not open the file. Please select an image file.'};D.heatError={'Isı haritası oluşturulamadı.','The heat map could not be created.'};D.saved={'Kaydedildi: ','Saved: '};D.exportError={'Sonuç kaydedilemedi. Yazılabilir bir klasör seçin.','Could not save. Choose a writable folder.'};D.images={'Tüm görüntüler','All images'};D.files={'Tüm dosyalar','All files'};D.folder={'Sonuç klasörü seçin','Choose an output folder'};D.done={'Hazır. Sonucu dışa aktarabilirsiniz.','Ready. You can export the result.'};
D.regionFull={'Tam','Full'};D.left={'Sol yarı','Left half'};D.right={'Sağ yarı','Right half'};D.contrast={'Kontrast','Contrast'};D.homogeneity={'Homojenlik','Homogeneity'};D.energy={'Enerji','Energy'};D.correlation={'Korelasyon','Correlation'};D.mean={'Ortalama','Mean'};D.sd={'Standart sapma','Standard deviation'};D.p10={'Yüzdelik 10','10th percentile'};D.p90={'Yüzdelik 90','90th percentile'};
D.roiFound={'Model yalnız işaretli akciğer bölgesine bakar.','The model looks only at the marked lung region.'};
D.roiFallback={'Akciğer bölgesi bulunamadı; tüm görüntü kullanıldı.','Lung region not found; the full image was used.'};
D.roiReady={'Akciğer bölgesi bulunup kırpılacak.','The lung region will be located and cropped.'};
D.roiGeometry={'Giriş maskenin %5 paylı dikdörtgenidir; kutu içinde akciğer dışı pikseller de bulunabilir.','The input is the mask bounding box with 5% padding; it can include non-lung pixels.'};
D.modelE={'Model: E (ResNet-50, akciğer kırpmalı)','Model: E (ResNet-50, lung crop)'};
D.modelD={'Model: D (ResNet-50, tam görüntü)','Model: D (ResNet-50, full image)'};
D.roi={'Akciğer kutusu + median + CLAHE','Lung box + median + CLAHE'};
D.priorSelection={'D, önceden belirlenen seçimdi; bkz. rapor. E, test sonrası seçildi.','D was the pre-registered choice; see report. E was chosen after test evaluation.'};
D.cropPending={'Kırpma kutusu: görüntü bekleniyor','Crop box: waiting for image'};D.box={'Kırpma kutusu [x1 y1 x2 y2]','Crop box [x1 y1 x2 y2]'};
s=struct;for key=string(fieldnames(D))',v=D.(key);s.(key)=v{k};end
end
