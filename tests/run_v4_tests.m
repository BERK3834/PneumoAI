function run_v4_tests
c=pf.config;T=pf.manifest('validation');assert(height(T)==948);
assert(isfolder(c.data_root),'PneumoAI:Data','Set data_root in config.json to the extracted chest_xray directory.');
out=fullfile(c.output_root,['ui_test_' char(datetime('now','Format','yyyyMMdd_HHmmss_SSS'))]);mkdir(out);
b=p4.load_model(pf.model('D'));expected=readtable(fullfile(c.Root,'results','validation_D_five_scores.csv'),'TextType','string','Delimiter',',');
delta=zeros(5,1);
for i=1:5
 [~,pixels]=cxr.read_image(T.Path(i));assert(cxr.hash_pixels(pixels)==T.PixelHash(i));r=p5.analyze_user(b,T.Path(i),false);
 e=[expected.NormalScore(i),expected.BacterialScore(i),expected.ViralScore(i)];delta(i)=max(abs(r.Scores-e));assert(delta(i)<=1e-6);
 [m,~,~]=segment_learned_v6(r.Original);assert(isequal(m,r.Mask)&&~r.MaskUsedForPrediction);
end
before=getpref('PneumoAI','Language','TR');restore=onCleanup(@()setpref('PneumoAI','Language',before)); %#ok<NASGU>
for lang=["TR","EN"]
 f=pneumo_app([],'off',char(lang));closeFigure=onCleanup(@()closeIfValid(f)); %#ok<NASGU>
 f.UserData.RunImage(T.Path(1));f.UserData.EnsureHeat();r=f.UserData.Result;assert(r.HeatmapStatus=="completed");
 f.UserData.SetLanguage(char(lang));tabs=findall(f,'Type','uitab');wanted=string(p5.strings(lang).lung);
 for k=1:numel(tabs),if string(tabs(k).Title)==wanted,tabs(k).Parent.SelectedTab=tabs(k);end,end
 drawnow;exportapp(f,fullfile(out,'app_'+lower(lang)+'.png'));
 p4.export_result(r,fullfile(out,'export_'+lower(lang)),char(lang));j=jsondecode(fileread(fullfile(out,'export_'+lower(lang),'prediction.json')));assert(max(abs(j.Scores(:)-r.Scores(:)))<1e-6);
 assert(strcmp(j.Language,lang));clear closeFigure
end
p3.put(fullfile(out,'summary.json'),struct('Passed',true,'MaximumScoreDifference',max(delta),'ValidationImages',5,'TestImages',0,'GradCAM',true,'Export',true,'TR_EN',true,'ManualClicks',false,'OtherScreenSizes',false));
p3.put(fullfile(c.output_root,'latest_ui.json'),struct('Folder',out,'Passed',true));disp('PASS FINAL UI: five saved-score matches, DeepLab display, Grad-CAM, TR/EN and export.');
end
function closeIfValid(f)
if isvalid(f),close(f);end
end
