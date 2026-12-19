function fig = PneumoAI_App(modelPath, visibility)
% PNEUMOAI_APP Local desktop research application. No cloud dependency.
root = fileparts(mfilename('fullpath')); addpath(root);
if nargin<1
    modelPath = fullfile(root,'model','model.mat');
    if ~isfile(modelPath), modelPath = fullfile(fileparts(root),'ortak','model_v2','model.mat'); end
end
if nargin<2, visibility = 'on'; end
assert(isfile(modelPath),'Pneumo:NoModel','Model not found. Run train_version first.');
data = load(modelPath,'bundle'); bundle = data.bundle;
latest = [];
fig = uifigure('Name','PneumoAI | Akciğer Görüntü Laboratuvarı', ...
    'Position',[70 60 1260 830],'Color',[0.95 0.97 0.98],'Visible',visibility);
layout = uigridlayout(fig,[4 1],'RowHeight',{70,55,'1x',36},'Padding',[20 12 20 12]);
header = uigridlayout(layout,[1 2],'ColumnWidth',{'1x',360},'BackgroundColor',[0.07 0.14 0.23]);
uilabel(header,'Text','PNEUMO AI   /   Görüntü Laboratuvarı','FontSize',25,'FontWeight','bold','FontColor',[1 1 1]);
uilabel(header,'Text','v03  •  Yerel analiz  •  Araştırma demosu','FontColor',[0.4 0.85 0.8],'HorizontalAlignment','right');
controls = uigridlayout(layout,[1 4],'ColumnWidth',{170,'1x',160,170});
loadButton = uibutton(controls,'Text','Röntgen yükle','FontWeight','bold', ...
    'BackgroundColor',[0.05 0.47 0.48],'FontColor',[1 1 1],'ButtonPushedFcn',@pickImage);
confirm = uicheckbox(controls,'Text','Yüklediğim görüntü bir göğüs röntgenidir (PA/AP).','Value',false);
exportButton = uibutton(controls,'Text','Raporu kaydet','Enable','off','ButtonPushedFcn',@saveReport);
uibutton(controls,'Text','Görüntüyü temizle','ButtonPushedFcn',@clearImage);
tabs = uitabgroup(layout);
analysisTab = uitab(tabs,'Title','01  Görüntü ve sonuç');
grid = uigridlayout(analysisTab,[3 2],'RowHeight',{'1x',55,140},'ColumnWidth',{'1x','1x'});
originalAxes = uiaxes(grid); title(originalAxes,'Yüklenen görüntü');
processedAxes = uiaxes(grid); title(processedAxes,'Modelin gördüğü görüntü');
decision = uilabel(grid,'Text','Bir göğüs röntgeni yükleyerek başlayın.','FontSize',17,'FontWeight','bold','WordWrap','on');
decision.Layout.Row = 2; decision.Layout.Column = [1 2];
detail = uitextarea(grid,'Editable','off','Value',{'Görüntüler bu bilgisayarda işlenir; internete gönderilmez.'; ...
    'Skorlar kalibre edilmiş hastalık olasılığı değildir. Bu demo tanı koymaz.'});
detail.Layout.Row = 3; detail.Layout.Column = [1 2];
labTab = uitab(tabs,'Title','02  Ön işleme atölyesi');
lab = uigridlayout(labTab,[2 3],'RowHeight',{'1x',130});
previewAxes = gobjects(1,3);
for i=1:3, previewAxes(i)=uiaxes(lab); end
labInfo = uitextarea(lab,'Editable','off','Value', ...
    {'Baseline / CLAHE / CLAHE + Gaussian aynı görüntü üzerinde karşılaştırılır.'; ...
     'Her varyantın kendi modeli vardır. Farklar yalnız filtre etkisi olarak yorumlanamaz.'});
labInfo.Layout.Row=2; labInfo.Layout.Column=[1 3];
explainTab = uitab(tabs,'Title','03  Karar deneyi');
explainGrid = uigridlayout(explainTab,[2 2],'RowHeight',{'1x',130});
heatAxes=uiaxes(explainGrid); barAxes=uiaxes(explainGrid);
explainText=uitextarea(explainGrid,'Editable','off','Value', ...
    {'Bölge kapatma deneyi: 4×4 bölgeler sırayla kapatılır; Pneumonia skorundaki değişim ölçülür.'; ...
    'Pozitif değer: bölge kapatılınca Pneumonia skoru azaldı. Bu bir lezyon haritası değildir.'; ...
    'Parlaklık deneyi: ±0.03 değişimle skorun teknik hassasiyeti ölçülür.'});
explainText.Layout.Row=2; explainText.Layout.Column=[1 2];
metricsTab=uitab(tabs,'Title','04  Model karnesi');
mg=uigridlayout(metricsTab,[2 2],'RowHeight',{'1x',150});
cmAxes=uiaxes(mg); learningAxes=uiaxes(mg);
m=bundle.TestMetrics;
imagesc(cmAxes,[m.tn m.fp;m.fn m.tp]); colorbar(cmAxes);
cmAxes.XTick=1:2; cmAxes.XTickLabel={'Normal','Pneumonia'};
cmAxes.YTick=1:2; cmAxes.YTickLabel={'Normal','Pneumonia'};
xlabel(cmAxes,'Model tahmini'); ylabel(cmAxes,'Veri seti etiketi'); title(cmAxes,'511 görüntülük ayrılmış test');
for r=1:2
    values=[m.tn m.fp;m.fn m.tp];
    for c=1:2, text(cmAxes,c,r,num2str(values(r,c)),'HorizontalAlignment','center','Color','white','FontWeight','bold'); end
end
model=bundle.Models{bundle.SelectedIndex};
plot(learningAxes,model.History(:,1),model.History(:,2:3),'LineWidth',1.5);
legend(learningAxes,{'Eğitim','Doğrulama'}); xlabel(learningAxes,'Adım'); ylabel(learningAxes,'Log loss'); title(learningAxes,'Öğrenme eğrisi');
metricText=uitextarea(mg,'Editable','off','Value',{ ...
    sprintf('Test doğruluğu: %.1f%% | Duyarlılık: %.1f%% | Özgüllük: %.1f%% | F1: %.3f | AUC: %.3f',100*m.accuracy,100*m.sensitivity,100*m.specificity,m.f1,m.auc); ...
    char("Seçilen varyant: "+bundle.SelectedVariant+". Seçim yalnız doğrulama kaybıyla yapıldı."); ...
    'Model: 338 görüntü özelliği + L2 lojistik regresyon. CNN veya transfer öğrenme değildir.'; ...
    'Hasta bağımsızlığı bilinmiyor; yakın kopyalar ve veri kaynağı yanlılığı başarıyı yükseltebilir.'});
metricText.Layout.Row=2; metricText.Layout.Column=[1 2];
learnTab=uitab(tabs,'Title','05  Zatürreyi anlayalım');
lg=uigridlayout(learnTab,[1 1]);
uitextarea(lg,'Editable','off','FontSize',16,'Value',{ ...
    'ZATÜRRE NEDİR?'; ...
    'Zatürre, çoğunlukla enfeksiyona bağlı akciğer iltihabıdır. Öksürük, ateş, nefes darlığı ve göğüs ağrısı görülebilir.'; ...
    ''; 'BU UYGULAMA NE SÖYLER?'; ...
    'Yüklediğiniz görüntünün eğitim verisindeki Normal ve Pneumonia sınıflarına benzerliğini model skoru olarak gösterir.'; ...
    'Röntgenden bakteri/virüs ayrımı, hastalığın şiddeti veya tedavi önerisi üretmez.'; ...
    ''; 'SONUÇ NASIL OKUNMALI?'; ...
    'Normal yönündeki sonuç hastalığı dışlamaz. Pneumonia yönündeki sonuç zatürre tanısı değildir.'; ...
    'Belirtileriniz varsa bir sağlık uzmanına başvurun. Belirgin nefes alma güçlüğünde acil yardım alın.'; ...
    ''; 'MODELİN SINIRI'; ...
    'Göğüs röntgeni dışındaki görüntüleri otomatik tanıyamaz. Telefonla çekilen film fotoğrafları, farklı cihazlar ve farklı hasta grupları güvenilirliği azaltabilir.'; ...
    'Teknik kalite eşikleri ve 0.40–0.60 kararsız aralığı araştırma amaçlı sezgisel kurallardır.'; ...
    ''; 'Bilgi kaynağı: NHS — https://www.nhs.uk/conditions/pneumonia/ (27.11.2026)'});
status=uilabel(layout,'Text','Hazır • Görüntü yalnız bellekte tutulur; kaydet komutu yalnız anonimleştirilmiş sayısal rapor üretir.');
fig.UserData=struct('LoadImage',@loadImage,'ClearImage',@clearImage, ...
    'GetResult',@getResult,'Confirm',confirm,'Export',@saveReport);

    function value = getResult()
        value = latest;
    end

    function pickImage(~,~)
        if ~confirm.Value
            uialert(fig,'Önce göğüs röntgeni onay kutusunu işaretleyin. Görüntü türünü otomatik doğrulayamıyoruz.','Görüntü türü'); return;
        end
        [name,folder]=uigetfile({'*.png;*.jpg;*.jpeg;*.tif;*.tiff;*.bmp','Görüntü dosyaları'});
        if isequal(name,0), return; end
        loadImage(fullfile(folder,name));
    end
    function loadImage(path)
        assert(confirm.Value,'Pneumo:Confirmation','Chest X-ray confirmation required.');
        latest=[]; exportButton.Enable='off'; loadButton.Enable='off';
        status.Text='Analiz ediliyor...'; drawnow;
        unlock=onCleanup(@() set(loadButton,'Enable','on'));
        try
            latest=analyze_image(path,bundle);
            imshow(latest.OriginalGray,'Parent',originalAxes); title(originalAxes,'Orijinal / grayscale');
            imshow(latest.Previews{bundle.SelectedIndex},'Parent',processedAxes); title(processedAxes,"Seçilen: "+bundle.SelectedVariant);
            decision.Text=latest.Decision;
            q=latest.Quality;
            lines=[string(sprintf('Pneumonia model skoru: %.1f / 100 | Normal: %.1f / 100',100*latest.PneumoniaScore,100*(1-latest.PneumoniaScore))); ...
                string(sprintf('Boyut: %d × %d | Parlaklık: %.3f | Kontrast: %.3f',q.width,q.height,q.brightness,q.contrast)); ...
                latest.Explanation;latest.InputLimitation;latest.Warnings(:)];
            detail.Value=cellstr(lines);
            for j=1:3
                imshow(latest.Previews{j},'Parent',previewAxes(j));
                title(previewAxes(j),sprintf('%s | skor %.1f',bundle.Models{j}.Variant,100*latest.VariantScores(j)),'Interpreter','none');
            end
            imagesc(heatAxes,latest.Occlusion); colorbar(heatAxes);
            title(heatAxes,'Bölge kapatılınca Pneumonia skor değişimi'); xlabel(heatAxes,'Görüntü sütunu'); ylabel(heatAxes,'Görüntü satırı');
            bar(barAxes,100*[latest.BrightnessScores(1),latest.PneumoniaScore,latest.BrightnessScores(2)]);
            barAxes.XTick=1:3; barAxes.XTickLabel={'Koyu −0.03','Orijinal','Açık +0.03'};
            ylim(barAxes,[0 100]); ylabel(barAxes,'Model skoru / 100'); title(barAxes,'Parlaklık hassasiyeti');
            exportButton.Enable='on'; status.Text='Analiz tamamlandı • Araştırma sonucu; tıbbi tanı değildir.';
        catch err
            clearImage(); status.Text="Analiz yapılamadı: "+string(err.message);
            if strcmp(visibility,'on'), uialert(fig,err.message,'Görüntü işlenemedi'); else, rethrow(err); end
        end
    end
    function clearImage(varargin)
        latest=[]; exportButton.Enable='off';
        cla(originalAxes); cla(processedAxes); cla(heatAxes); cla(barAxes);
        for j=1:3, cla(previewAxes(j)); end
        decision.Text='Bir göğüs röntgeni yükleyerek başlayın.';
        detail.Value={'Önceki görüntü ve sonuç bellekten temizlendi.'};
        status.Text='Hazır';
    end
    function saveReport(varargin)
        if isempty(latest), return; end
        [name,folder]=uiputfile('*.json','Araştırma raporunu kaydet','PneumoAI_sonuc.json');
        if isequal(name,0), return; end
        try
            export_result(latest,fullfile(folder,name)); status.Text='Rapor kaydedildi; görüntü ve kaynak dosya yolu rapora eklenmedi.';
        catch err
            uialert(fig,err.message,'Rapor kaydedilemedi');
        end
    end
end
