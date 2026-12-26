function run_v4_tests
c=pf.config;T=pf.manifest('validation');assert(height(T)==948);
out=fullfile(c.output_root,['v61_ui_' char(datetime('now','Format','yyyyMMdd_HHmmss_SSS'))]);mkdir(out);
local=fullfile(c.Root,'config.local.json');hadLocal=isfile(local);original='';if hadLocal,original=fileread(local);L=jsondecode(original);else,L=struct;end
restoreConfig=onCleanup(@()restoreLocal(local,original,hadLocal)); %#ok<NASGU>
before=getpref('PneumoAI','Language','TR');restoreLanguage=onCleanup(@()setpref('PneumoAI','Language',before)); %#ok<NASGU>
delta=zeros(2,5);offlineDelta=zeros(2,5);fallbackChecked=false;gpuReplayDifference=NaN;
for ki=1:2
 key=["E","D"];key=key(ki);L.app_model=char(key);p3.put(local,L);assert(pf.app_model==key);
 b=p4.load_model(pf.model(key));
 if key=="E"
  V=readtable(fullfile(c.Root,'results','roi','validation_predictions.csv'),'TextType','string','Delimiter',',');
  ids=[find(V.Actual=="Normal",2);find(V.Actual=="Bacterial",2);find(V.Actual=="Viral",1)];
 else
  V=readtable(fullfile(c.Root,'results','validation_D_five_scores.csv'),'TextType','string','Delimiter',',');ids=(1:5)';
 end
 for j=1:5
  i=ids(j);
  if key=="E",path=string(fullfile(c.data_root,V.ProcessedPath(i)));else,path=T.Path(i);end
  row=find(strcmpi(replace(T.Path,'\','/'),replace(path,'\','/')));assert(isscalar(row));
  [~,pixels]=cxr.read_image(path);assert(cxr.hash_pixels(pixels)==T.PixelHash(row));
  r=p5.analyze_user(b,path,false);expected=[V.NormalScore(i),V.BacterialScore(i),V.ViralScore(i)];
  delta(ki,j)=max(abs(r.Scores-expected));
  if key=="E"
   [a,~,meta]=roi_input_v6(path,T.PixelHash(row));assert(isequal(r.Processed,a)&&isequal(r.CropBox,meta.Box));x=repmat(a*255,1,1,3);inputs(:,:,:,j)=x;recorded(j,:)=expected; %#ok<AGROW>
  else,x=p31.input(path,"baseline");assert(delta(ki,j)<=1e-6);end
  offline=double(extractdata(predict(b.Net,dlarray(x,'SSCB'))));offlineDelta(ki,j)=max(abs(offline(:)-r.Scores(:)));assert(offlineDelta(ki,j)<=1e-6);
 end
 for lang=["TR","EN"]
  f=pneumo_app([],'off',char(lang));closeFigure=onCleanup(@()closeIfValid(f)); %#ok<NASGU>
  f.UserData.RunImage(path);f.UserData.EnsureHeat();r=f.UserData.Result;assert(r.ModelKey==key&&r.HeatmapStatus=="completed");
  assert(max(abs(r.Scores-offline(:)'))<=1e-6);f.UserData.SetLanguage(char(lang));
  box=r.CropBox;inside=false(size(r.Original));inside(box(2):box(4),box(1):box(3))=true;
  assert(all(isfinite(r.Heatmap(inside)))&&all(isnan(r.Heatmap(~inside))));
  d=p5.describe(key,r,lang);ui=findall(f,'Type','uilabel');assert(any(arrayfun(@(h)strcmp(h.Text,d.Note),ui)));
  dest=fullfile(out,key+'_'+lang);p4.export_result(r,dest,char(lang));J=jsondecode(fileread(fullfile(dest,'prediction.json')));
  assert(strcmp(J.ModelKey,key)&&isequal(J.CropBox(:),box(:))&&strcmp(J.Language,lang));
  html=fileread(fullfile(dest,'SONUC_RAPORU.html'));assert(contains(html,d.ModelName)&&contains(html,d.Crop));
  if key=="E"&&lang=="TR",drawnow;exportapp(f,fullfile(out,'app_E_TR.png'));end
  clear closeFigure
 end
 if key=="E"
  if ~isempty(ver('parallel'))&&gpuDeviceCount>0
   % Diagnostic replay uses the recorded batch size; never changes app inference.
   batch=inputs(:,:,:,mod(0:15,5)+1);replay=gather(minibatchpredict(b.Net,batch,MiniBatchSize=16,ExecutionEnvironment="gpu"));gpuReplayDifference=max(abs(double(replay(1:5,:))-recorded),[],'all');assert(gpuReplayDifference<=1e-6);
  end
  % Force invalid-mask geometry without changing the locked segmenter.
  g=single(reshape(linspace(0,1,120*200),120,200));blank=fullfile(out,'fallback.png');imwrite(uint16(round(g*65535)),blank);g=cxr.read_image(blank);
  [x,~,fm,meta]=p4.prepare_roi(g,false(size(g)),[20 20 80 80],false);ref=p31.input(blank,"enhanced");assert(isequal(x,ref)&&meta.Fallback&&isequal(meta.Box,[1 1 200 120]));
  assert(nnz(fm)==prod(meta.ResizedSize));s1=extractdata(predict(b.Net,dlarray(x,'SSCB')));s2=extractdata(predict(b.Net,dlarray(ref,'SSCB')));assert(max(abs(s1-s2),[],'all')<=1e-6);
  r.Metadata=meta;r.CropBox=meta.Box;for lang=["TR","EN"],d=p5.describe('E',r,lang);s=p5.strings(lang);assert(strcmp(d.Note,s.roiFallback));end
  [~,~,~,meta]=p4.prepare_roi(g,true(size(g)),[30 20 150 90],true);cam=p4.map_cam(ones(224),meta,size(g));assert(all(abs(cam(20:90,30:150)-1)<1e-12,'all')&&nnz(isfinite(cam))==121*71);fallbackChecked=true;
  emptyPath=fullfile(out,'empty_lung.png');imwrite(zeros(120,200,'uint8'),emptyPath);rr=p5.analyze_user(b,emptyPath,false);assert(rr.Metadata.Fallback&&~rr.MaskUsedForPrediction&&isequal(rr.CropBox,[1 1 200 120]));
  p4.export_result(rr,fullfile(out,'fallback_export'),'TR');
 end
end
savedPass=all(delta<=1e-6,'all');
p3.put(fullfile(out,'summary.json'),struct('Passed',savedPass,'FunctionalTestsPassed',true,'SavedScoreTolerance',1e-6,'SavedScoreParityPassed',savedPass,'EMaximumScoreDifference',max(delta(1,:)),'DMaximumScoreDifference',max(delta(2,:)), ...
 'AppOfflineMaximumDifference',max(offlineDelta,[],'all'),'GPURecordedBatchReplayMaximumDifference',gpuReplayDifference,'ESavedDifferences',delta(1,:), ...
 'ValidationImagesPerModel',5,'TestImages',0,'TrainingPerformed',false,'Fallback',fallbackChecked,'GradCAMMapping',true,'TR_EN',true,'Export',true,'DConfig',true,'ManualClicks',false,'OtherScreenSizes',false));
p3.put(fullfile(c.output_root,'latest_v61_ui.json'),struct('Folder',out,'Passed',savedPass));disp('PASS V6.1 functional checks: E/D app-offline scores, config switch, fallback, mapped Grad-CAM, TR/EN, exports.');
assert(savedPass,'p4:SavedScoreParity','CPU single-image E vs saved GPU batch-16 validation scores exceeds 1e-6; see summary.json. No tolerance or model was changed.');
end
function restoreLocal(path,original,existed)
if existed,f=fopen(path,'w','n','UTF-8');cl=onCleanup(@()fclose(f));fwrite(f,original,'char');else,delete(path);end
end
function closeIfValid(f)
if isvalid(f),close(f);end
end
