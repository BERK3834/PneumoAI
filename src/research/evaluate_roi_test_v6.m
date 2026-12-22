function evaluate_roi_test_v6
error('PneumoAI:FrozenRelease','Historical entry point retained for method provenance. This final release does not start training or repeat held-out evaluation.');
root=fileparts(mfilename('fullpath')); addpath(root);
run=fullfile(root,'results_v6','roi_run_20261222_181545_923'); old=fullfile(fileparts(root),'PneumoAI_V41','results');
out=fullfile(run,'test_once'); assert(~isfolder(out),'v6:Once','Test stage already started. Do not rerun; inspect saved status and predictions.');
lockfile=fullfile(run,'selection_locked.json'); lockhash=p3.file_hash(lockfile); stamp=dir(lockfile);lock=jsondecode(fileread(lockfile)); assert(strcmp(lock.Method,'baseline'));
assert(p3.file_hash(fullfile(root,'models','selected_model.mat'))==string(lock.ModelSHA256));
for f=["resnet50_roi_model.mat","svm_roi_model.mat"]
 assert(strcmpi(p3.file_hash(fullfile(run,f)),strtrim(fileread(fullfile(run,f+'.sha256')))));
end
code=jsondecode(fileread(fullfile(run,'code_lock.json'))); names=fieldnames(code);
for k=1:numel(names), file=strrep(names{k},'_m','.m');assert(p3.file_hash(fullfile(root,file))==string(code.(names{k})),'v6:Code','Training code changed.');end
D=readcsv(fullfile(old,'resnet50_baseline_predictions.csv'));assert(height(D)==624&&numel(unique(D.ProcessedPath))==624);
classes=["Normal","Bacterial","Viral"]; assert(isequal(arrayfun(@(s)sum(D.Actual==s),classes),[234 242 148]));
L=load(fullfile(run,'resnet50_roi_model.mat')); E=L.bundle;info=L.info;
L=load(fullfile(run,'svm_roi_model.mat'),'bundle'); S=L.bundle; L=load(fullfile(root,'models','selected_model.mat'),'bundle'); B=L.bundle;
assert(isequal(string(E.Classes),classes)&&isequal(string(S.Classes),classes));
assert(isequal(B.CodeHash,p31.codehash));
mkdir(out); p3.put(fullfile(out,'status.json'),struct('State','STARTED','SelectionSHA256',lockhash));
try
 history=info.TrainingHistory; chosen=history(history.Iteration==info.OutputNetworkIteration,:);
 grid=readcsv(fullfile(run,'svm_grid.csv')); [~,best]=max(grid.MacroF1);
 audit=struct('Selection',lock,'SelectionSHA256',lockhash,'SelectionTimestamp',stamp.date,'SavedIteration',info.OutputNetworkIteration,'SavedEpoch',chosen.Epoch,'SVMChosenSetting',table2struct(grid(best,:)),'FinalTrainingMacroF1',history.macroF1(end),'AttentionTarget','Ground-truth class for BOTH networks; positive gradCAM energy at 224x224 including padding in denominator','Bootstrap','1000 image-level paired resamples, seed42; percentile CI; patient dependence unverified');
 p3.put(fullfile(out,'training_check.json'),audit);writetable(info.ValidationHistory,fullfile(out,'E_validation_history.csv'));
 % D validation is read only to count the requested confusion; no selection changes.
 V=readcsv(fullfile(run,'validation_rows.csv')); valD=zeros(height(V),1);
 for i=1:height(V), if V.Class(i)~="Normal",continue;end
  x=p31.input(V.Path(i),"baseline",V.PixelHash(i)); [~,valD(i)]=max(score(B.Net,x));
 end
 valE=readcsv(fullfile(run,'validation_predictions.csv'));
 errorCounts=struct('ValidationNormalCount',sum(V.Class=="Normal"),'ValidationDNormalToViral',sum(valD==3),'ValidationENormalToViral',sum(valE.Actual=="Normal"&valE.Predicted=="Viral"),'TestNormalCount',234,'TestDNormalToViral',sum(D.Actual=="Normal"&D.Predicted=="Viral"));
 n=height(D); scoresE=zeros(n,3); scoresS=zeros(n,3); fallback=false(n,1); ratioD=nan(n,1);ratioE=nan(n,1); sourceHash=strings(n,1); camStatus=strings(n,1);
 rng(42,'twister'); errors=find(D.Actual=="Normal"&D.Predicted=="Viral"); sample=errors(randperm(numel(errors),min(12,numel(errors))));
 gallery=zeros(224*numel(sample),448,3,'uint8'); mkdir(fullfile(out,'items'));
 [found,order]=ismember(classes,string(S.Model.ClassNames)); assert(all(found));
 for i=1:n
  path=D.ProcessedPath(i); [g,pixels]=cxr.read_image(path);sourceHash(i)=cxr.hash_pixels(pixels);
  [mask,box,ok]=segment_learned_v6(g); fallback(i)=~ok;
  [x,a,m,attentionMask]=v6_test_inputs(g,mask,box,ok);
  scoresE(i,:)=score(E.Net,x); f=roi_features_v6(a,m);z=(f(S.Keep)-S.Mu(S.Keep))./S.SD(S.Keep);
  [~,s]=predict(S.Model,z); scoresS(i,:)=s(order);
  item=struct('Path',path,'PixelHash',sourceHash(i),'EScores',scoresE(i,:),'SVMscores',scoresS(i,:),'Fallback',fallback(i));
  p3.put(fullfile(out,'items',sprintf('%04d.json',i)),item);
  try
   target=find(classes==D.Actual(i)); xd=p31.input(path,"baseline",sourceHash(i));
   hd=max(0,double(gather(gradCAM(B.Net,xd,target,ExecutionEnvironment="gpu",OutputUpsampling="bicubic"))));
   he=max(0,double(gather(gradCAM(E.Net,x,target,ExecutionEnvironment="gpu",OutputUpsampling="bicubic"))));
   md=padmask(mask);ratioD(i)=energy(hd,md); ratioE(i)=energy(he,attentionMask);camStatus(i)="OK";
   k=find(sample==i);if ~isempty(k)
    [~,ep]=max(scoresE(i,:));tile=[overlay(xd,hd),overlay(x,he)];
    tile=insertText(tile,[4 4;228 4],{sprintf('%d D: Viral',k),char("E: "+classes(ep))},'FontSize',12,'TextColor','white','BoxColor','black','BoxOpacity',.7);
    gallery((k-1)*224+(1:224),:,:)=tile;
   end
  catch err,camStatus(i)=string(err.identifier)+": "+string(err.message);end
  if mod(i,25)==0,fprintf('V6 TEST %d / 624; predictions saved once.\n',i);end
 end
 TE=predictions(D,scoresE,classes); TS=predictions(D,scoresS,classes);
 writetable(TE,fullfile(out,'E_predictions.csv'));writetable(TS,fullfile(out,'A_ROI_predictions.csv'));
 detail=table(D.ProcessedPath,D.Actual,fallback,sourceHash,ratioD,ratioE,camStatus,'VariableNames',{'Path','Class','Fallback','PixelHash','D_Attention','E_Attention','CAMStatus'});writetable(detail,fullfile(out,'test_fallback_attention.csv'));
 fs=table(classes',arrayfun(@(s)sum(D.Actual==s&fallback),classes)',arrayfun(@(s)sum(D.Actual==s),classes)','VariableNames',{'Class','FallbackCount','Count'});fs.Rate=fs.FallbackCount./fs.Count;writetable(fs,fullfile(out,'test_fallback_by_class.csv'));
 errorCounts.TestENormalToViral=sum(TE.Actual=="Normal"&TE.Predicted=="Viral");p3.put(fullfile(out,'normal_to_viral.json'),errorCounts);
 imwrite(gallery,fullfile(out,'D_E_same_12_errors.png'));index=D(sample,:);index.EPrediction=TE.Predicted(sample);writetable(index,fullfile(out,'gallery_12_index.csv'));
 models={readcsv(fullfile(old,'svm_predictions.csv')),TS,readcsv(fullfile(old,'resnet18_enhanced_predictions.csv')),readcsv(fullfile(old,'resnet50_enhanced_predictions.csv')),D,TE};labels=["A","A-ROI","B","C","D","E"];summary=table;
 for k=1:6
  T=models{k};[yes,ix]=ismember(D.ProcessedPath,T.ProcessedPath);assert(all(yes)&&height(T)==624);T=T(ix,:); assert(isequal(T.Actual,D.Actual));models{k}=T;
  [row,metrics]=v6_test_statistics(labels(k),T);summary=[summary;row];p3.put(fullfile(out,char(labels(k)+"_metrics.json")),metrics); %#ok<AGROW>
 end
 writetable(summary,fullfile(out,'candidates_test_v6.csv'));
 stats=struct('D_E',v6_mcnemar(models{5},models{6}),'C_E',v6_mcnemar(models{4},models{6}),'A_AROI',v6_mcnemar(models{1},models{2}),'BootstrapRepeats',1000,'Seed',42,'Unit','image; not verified independent patients');p3.put(fullfile(out,'statistics_v6.json'),stats);
 attention=struct('Target','same ground-truth class','Denominator','all positive energy at network input including padding','ZeroEnergyPolicy','NaN excluded; counts reported','Interpretation','Descriptive attribution; crop geometry changes denominator; not localization proof');
 subsets={D.Actual==classes(1),D.Actual==classes(2),D.Actual==classes(3),D.Actual=="Normal"&D.Predicted=="Viral",TE.Actual=="Normal"&TE.Predicted=="Viral"}; keys={'Normal','Bacterial','Viral','DErrorSubset','EErrorSubset'};
 for k=1:numel(keys), ix=subsets{k};attention.(keys{k})=struct('Count',sum(ix),'DValid',sum(isfinite(ratioD(ix))),'EValid',sum(isfinite(ratioE(ix))),'DMean',mean(ratioD(ix),'omitnan'),'DMedian',median(ratioD(ix),'omitnan'),'EMean',mean(ratioE(ix),'omitnan'),'EMedian',median(ratioE(ix),'omitnan'));end
 attention.Failures=sum(camStatus~="OK");p3.put(fullfile(out,'attention.json'),attention);
 after=dir(lockfile);assert(p3.file_hash(lockfile)==lockhash&&after.datenum==stamp.datenum,'v6:Lock','Selection lock changed.');
 p3.put(fullfile(out,'status.json'),struct('State','COMPLETED','SelectionUnchanged',true,'AttentionFailures',attention.Failures));fprintf('V6 TEST COMPLETED: %s\n',out);
catch err
 p3.put(fullfile(out,'status.json'),struct('State','FAILED_DO_NOT_RESTART','Message',err.message,'SelectionUnchanged',p3.file_hash(lockfile)==lockhash));rethrow(err);
end
end
function T=readcsv(p)
T=readtable(p,'TextType','string','Delimiter',',','NumHeaderLines',0,'VariableNamingRule','preserve');
end
function s=score(net,x)
s=double(gather(extractdata(predict(net,dlarray(x,'SSCB')))));s=s(:)';assert(numel(s)==3&&all(isfinite(s))&&abs(sum(s)-1)<1e-4);
end
function T=predictions(D,s,c)
[~,ix]=max(s,[],2);T=table(D.ProcessedPath,D.Actual,reshape(c(ix),[],1),s(:,1),s(:,2),s(:,3),'VariableNames',D.Properties.VariableNames);
end
function m=padmask(mask)
sz=max(1,round(size(mask)*224/max(size(mask))));r=floor((224-sz(1))/2)+1;c=floor((224-sz(2))/2)+1;m=false(224);m(r:r+sz(1)-1,c:c+sz(2)-1)=imresize(mask,sz,'nearest');
end
function r=energy(h,m)
assert(isequal(size(h),size(m))&&all(isfinite(h),'all'));v=sum(h,'all');if v<=0,r=NaN;else,r=sum(h(m))/v;end
end
function o=overlay(x,h)
h=h/max(max(h,[],'all'),eps); colors=ind2rgb(uint8(round(h*255)),turbo(256));o=im2uint8(.65*double(x)/255+.35*colors);
end
