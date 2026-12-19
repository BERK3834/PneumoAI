function fig=pneumo_app(modelPath,visible)
% MATLAB desktop app. Tests can construct it invisibly without screen takeover.
root=fileparts(mfilename('fullpath')); if nargin<1, modelPath=fullfile(root,'models','selected_model.mat'); end
if nargin<2, visible='on'; end
bundle=p4.load_model(modelPath); result=[];
fig=uifigure('Name','PneumoAI | Goruntu Laboratuvari','Position',[80 80 1200 800],'Visible',visible,'Color',[.95 .97 .99]);
grid=uigridlayout(fig,[4 1]); grid.RowHeight={55,45,'1x',100};
head=uigridlayout(grid,[1 2]); head.ColumnWidth={'1x',300};
uilabel(head,'Text','PneumoAI | Normal · Bacterial · Viral','FontSize',24,'FontWeight','bold');
uilabel(head,'Text',char(bundle.Architecture+" / "+bundle.Method),'FontSize',16);
toolbar=uigridlayout(grid,[1 4]);
loadButton=uibutton(toolbar,'Text','Goruntu yukle','ButtonPushedFcn',@loadImage);
camCheck=uicheckbox(toolbar,'Text','Grad-CAM hesapla','Value',true);
exportButton=uibutton(toolbar,'Text','Sonucu disa aktar','Enable','off','ButtonPushedFcn',@export);
uibutton(toolbar,'Text','Maske calismasi rehberi','ButtonPushedFcn',@(~,~)showGuide);
tabs=uitabgroup(grid);
tab=uitab(tabs,'Title','Goruntu ve sonuc'); main=uigridlayout(tab,[2 2]); main.RowHeight={'1x',180};
originalAx=uiaxes(main); originalAx.Toolbar.Visible='off'; title(originalAx,'Orijinal');
processedAx=uiaxes(main); processedAx.Toolbar.Visible='off'; title(processedAx,'Modelin gordugu goruntu');
scoresTable=uitable(main,'ColumnName',{'Sinif','Model skoru (%)'},'Data',cell(0,2));
resultText=uitextarea(main,'Editable','off','Value',{'Bir gogus rontgeni yukleyin.','JPEG / PNG / TIFF; gri veya RGB, 8/16 bit.','Bu egitim uygulamasi klinik tani vermez.'});
camTab=uitab(tabs,'Title','Grad-CAM aciklamasi'); cg=uigridlayout(camTab,[2 1]); cg.RowHeight={'1x',70};
camAx=uiaxes(cg); camText=uitextarea(cg,'Editable','off','Value',{'Grad-CAM: Gradient-weighted Class Activation Mapping; gradyan agirlikli sinif etkinlik haritasi.','Kirmizi alanlar hastalik kaniti veya segmentasyon maskesi degildir.'});
maskTab=uitab(tabs,'Title','Deneysel segmentasyon'); mg=uigridlayout(maskTab,[2 1]); mg.RowHeight={'1x',70};
maskAx=uiaxes(mg); maskText=uitextarea(mg,'Editable','off','Value',{'Otsu + morfoloji adayi. 40 referans maskeyle dogrulama bekliyor.','Mevcut baseline modelinin tahmininde bu maske kullanilmaz.'});
featureTab=uitab(tabs,'Title','Ozellik laboratuvari'); fg=uigridlayout(featureTab,[2 1]); fg.RowHeight={60,'1x'};
uilabel(fg,'Text','GLCM: gri seviye es olusum matrisi. 28 el yapimi ozellik; derin ag tahminine dogrudan girdi degildir.','WordWrap','on');
featureTable=uitable(fg,'ColumnName',{'Ozellik','Deger'});
status=uitextarea(grid,'Editable','off','Value',{'Hazir. Model: ResNet-50 baseline.','Kayitli V3.1 test dogrulugu %77.72; bireysel goruntu garantisi degildir.','Sistem rontgen disi goruntuleri guvenilir bicimde ayiklayan bir denetleyici icermez.'});
fig.UserData=struct('ModelSHA256',bundle.ModelSHA256,'Version','4.0');
 function loadImage(~,~)
  [f,p]=uigetfile({'*.png;*.jpg;*.jpeg;*.tif;*.tiff','Goruntu dosyalari'}); if isequal(f,0), return; end
  result=[]; exportButton.Enable='off'; loadButton.Enable='off'; scoresTable.Data=cell(0,2);
  cla(originalAx); cla(processedAx); cla(camAx); cla(maskAx); featureTable.Data=cell(0,2);
  resultText.Value={'Isleniyor...'}; status.Value={'Goruntu ve model skorlari hesaplaniyor...'}; drawnow;
  try
   result=p4.analyze(bundle,fullfile(p,f),camCheck.Value);
   imshow(result.Original,'Parent',originalAx); title(originalAx,'Orijinal');
   imshow(result.Processed,'Parent',processedAx); title(processedAx,'224 x 224 model girdisi');
   scoresTable.Data=[cellstr(result.Classes(:)),num2cell(100*result.Scores(:))];
   resultText.Value={char("Model tahmini: "+result.Class),sprintf('Ilk iki skor farki: %.3f',result.ScoreMargin), ...
    'Skor farki guvenilirlik/kalibrasyon olcusu degildir.','Normal sonucu hastalik olmadigini kanitlamaz.'};
   imshow(result.Original,'Parent',maskAx); hold(maskAx,'on');
   contour(maskAx,double(result.Mask),[.5 .5],'Color',[0 .8 .8],'LineWidth',1); hold(maskAx,'off');
   maskText.Value={sprintf('Sekil kontrolu uygun: %d. Tahminde kullanildi: %d.',result.ExploratoryValid,result.MaskUsedForPrediction), ...
    'Sekil kontrolu anatomik dogruluk kaniti degildir; referans maske degerlendirmesi bekliyor.'};
   featureTable.Data=[featureNames(),num2cell(result.Features(:))];
   imshow(repmat(result.Original,1,1,3),'Parent',camAx);
   if ~isempty(result.Heatmap)
    hold(camAx,'on'); h=imagesc(camAx,result.Heatmap); h.AlphaData=.45*isfinite(result.Heatmap); colormap(camAx,turbo); hold(camAx,'off');
   end
   title(camAx,char("Grad-CAM / "+result.Class)); camText.Value={char(result.HeatmapStatus),'Bu harita lezyon segmentasyonu degildir.'};
   status.Value={'Tamamlandi. Sonucu HTML ve JSON olarak disa aktarabilirsiniz.','Model skorlari klinik olasilik degildir.'}; exportButton.Enable='on';
  catch err
   result=[]; resultText.Value={'Tahmin yapilamadi.'}; status.Value={err.message}; uialert(fig,err.message,'Islem tamamlanamadi');
  end
  loadButton.Enable='on';
 end
 function export(~,~)
  if isempty(result), return; end
  folder=uigetdir(pwd,'Sonuclarin kaydedilecegi ust klasor'); if isequal(folder,0), return; end
  out=fullfile(folder,['PneumoAI_' char(datetime('now','Format','yyyyMMdd_HHmmss_SSS'))]);
  try, p4.export_result(result,out); status.Value={['Kaydedildi: ' out]}; catch err, uialert(fig,err.message,'Kayit hatasi'); end
 end
 function showGuide
  uialert(fig,sprintf('40 egitim goruntusu hazir.\nMASKE_ADIMLARI_TR.md dosyasini izleyin.\nMaskeleri ekip elle cizer ve ikinci kisi kontrol eder.\nBu uygulamanin aday maskelerini referans diye kullanmayin.'),'Maske calismasi');
 end
end
function names=featureNames
names=cell(28,1); k=0;
for region=["Tam","Sol yari","Sag yari"]
 for distance=1:2
  for metric=["Kontrast","Homojenlik","Enerji","Korelasyon"]
   k=k+1; names{k}=char(region+" / d="+distance+" / "+metric);
  end
 end
end
names(25:28)={'Ortalama';'Standart sapma';'Yuzdelik 10';'Yuzdelik 90'};
end
