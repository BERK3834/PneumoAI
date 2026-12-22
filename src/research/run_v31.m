function result=run_v31(mode,out,c,device)
error('PneumoAI:FrozenRelease','Historical entry point retained for method provenance. This final release does not start training or repeat held-out evaluation.');
if nargin<3, c=p31.defaults; end
if nargin<4, device="gpu"; end
mode=string(mode); assert(ismember(mode,["check","prepare","pilot","full"]));
out=p3.new_output(out,[string(c.V2),string(c.V21),string(fileparts(mfilename('fullpath')))]);
mkdir(out); p3.put(fullfile(out,'STATUS.txt'),'RUNNING');
try
 d=p3.load_data(c.V2,c.V21);
 originalPaths=d.Table.Path;
 for i=1:height(d.Table)
  p=p3.canon(fullfile(c.Raw,d.Table.Path(i)));
  assert(startsWith(lower(p),lower(p3.canon(c.Raw))+filesep) && isfile(p),'p31:Raw','Missing/unsafe source.');
  d.Table.Path(i)=p;
 end
 for i=1:numel(d.DedupTestPaths), d.DedupTestPaths(i)=p3.canon(fullfile(c.Raw,d.DedupTestPaths(i))); end
 if mode=="prepare", result=prepare(d,out); return; end
 env=p3.environment(["resnet18","resnet50"]);
 env.StatisticsInstalled=~isempty(ver('stats')) && license('test','Statistics_Toolbox');
 env.FreeBytes=double(java.io.File(out).getUsableSpace());
 p3.put(fullfile(out,'environment.json'),env);
 if mode=="check"
  result=env; p3.put(fullfile(out,'STATUS.txt'),'COMPLETED: check only'); disp(env); return;
 end
 assert(env.FreeBytes>=5*1024^3,'p31:Disk','At least 5 GiB free required; no training started.');
 assert(env.CPUReady,'p31:Setup','Pretrained networks required.');
 if mode=="full", assert(env.StatisticsInstalled,'p31:Setup','Statistics and Machine Learning Toolbox required for full SVM comparison.'); end
 assert(ismember(string(device),["cpu","gpu"]));
 if device=="gpu", assert(env.GPUReady,'p31:GPU','GPU unavailable.'); end
 tr=d.Table(d.Table.Split=="train",:); va=d.Table(d.Table.Split=="validation",:);
 if mode=="pilot"
  tr=tr(p3.select_rows(tr,"train",c.Classes,12,c.Seed),:);
  va=va(p3.select_rows(va,"validation",c.Classes,6,c.Seed+1),:); c.Epochs=2;
 end
 p3.put(fullfile(out,'config.json'),c); writetable(tr,fullfile(out,'training_rows.csv')); writetable(va,fullfile(out,'validation_rows.csv'));
 p3.put(fullfile(out,'input_identity.json'),struct('ManifestSHA256',d.ManifestSHA256,'RawRoot',c.Raw,'OriginalPathCount',numel(originalPaths)));
 hashes=p31.codehash; candidates=table;
 % SVM is a comparison; final desktop deep model is selected among B-E.
 if env.StatisticsInstalled
  [bundle,metric]=p31.svm(tr,va,c); bundle.CodeHash=hashes; bundle.Version='3.1'; bundle.Mode=mode;
  save(fullfile(out,'svm_model.mat'),'bundle','-v7.3'); p3.put(fullfile(out,'svm_validation.json'),metric);
 else
  warning('p31:SVMNotTested','Pilot only: SVM skipped because Statistics Toolbox is unavailable. Full run requires it.');
 end
 arch=["resnet18","resnet50","resnet50"]; methods=["enhanced","enhanced","baseline"];
 if strlength(string(c.Masks))>0
  gate=evaluate_masks_v31(c.Masks);
  assert(gate.ManifestSHA256==d.ManifestSHA256,'p31:MaskIdentity','Mask manifest differs from dataset.');
  p3.put(fullfile(out,'mask_gate.json'),gate);
  if gate.Passed, arch(end+1)="resnet50"; methods(end+1)="roi"; end
 end
 for k=1:numel(arch)
  fprintf('V3.1 candidate %d/%d | %s | %s\n',k,numel(arch),arch(k),methods(k));
  rng(c.Seed,'twister'); net=imagePretrainedNetwork(arch(k),NumClasses=3);
  train=p31.ds(tr,methods(k),c.Classes); validation=p31.ds(va,methods(k),c.Classes);
  counts=countcats(train.Labels); weights=single(sum(counts)./(3*counts));
  augmenter=imageDataAugmenter('RandRotation',[-5 5],'RandXTranslation',[-10 10],'RandYTranslation',[-10 10],'RandScale',[.95 1.05]);
  input=augmentedImageDatastore([224 224],train,'DataAugmentation',augmenter);
  opts=trainingOptions('adam','InitialLearnRate',1e-4,'MaxEpochs',c.Epochs,'MiniBatchSize',c.Batch, ...
   'Shuffle','every-epoch','ValidationData',validation,'ValidationFrequency',max(1,ceil(height(tr)/c.Batch)), ...
   'Metrics',fScoreMetric(Name="macroF1",AverageType="macro"),'ObjectiveMetricName','macroF1', ...
   'OutputNetwork','best-validation','ExecutionEnvironment',device,'Plots','none','Verbose',true);
  [net,info]=trainnet(input,net,@(Y,T)crossentropy(Y,T,weights,WeightsFormat="C"),opts);
  [m,rows,scores]=p3.score(net,validation,c.Classes,c.Batch,device);
  bundle=struct('Version','3.1','Net',net,'Classes',c.Classes,'Method',methods(k),'Architecture',arch(k), ...
   'CodeHash',hashes,'Config',c,'Mode',mode,'ManifestSHA256',d.ManifestSHA256);
  folder=fullfile(out,arch(k)+"_"+methods(k)); mkdir(folder); model=fullfile(folder,'model.mat');
  save(model,'bundle','info','-v7.3'); p3.put(fullfile(folder,'validation.json'),m);
  p3.put(fullfile(folder,'roc.json'),p31.roc(va.Class,scores,c.Classes)); writetable(rows,fullfile(folder,'predictions.csv'));
  row=table(arch(k),methods(k),m.MacroF1,m.BalancedAccuracy,string(model),'VariableNames',{'Architecture','Method','MacroF1','BalancedAccuracy','Model'});
  candidates=[candidates;row]; %#ok<AGROW>
  writetable(candidates,fullfile(out,'candidates.csv')); clear net info bundle;
 end
 [~,ix]=sortrows([-candidates.MacroF1,-candidates.BalancedAccuracy,(1:height(candidates))']);
 copyfile(candidates.Model(ix(1)),fullfile(out,'selected_model.mat'));
 p3.put(fullfile(out,'selection_locked.json'),struct('Candidate',table2struct(candidates(ix(1),:)),'BeforeTest',true,'HistoricalTestExposure',true));
 n=0;
 if mode=="full"
  loaded=load(fullfile(out,'selected_model.mat'),'bundle'); b=loaded.bundle;
  te=d.Table(d.Table.Split=="test",:); ds=p31.ds(te,b.Method,c.Classes);
  [m,rows,scores]=p3.score(b.Net,ds,c.Classes,c.Batch,device);
  p3.put(fullfile(out,'test_metrics.json'),m); writetable(rows,fullfile(out,'test_predictions.csv'));
  p3.put(fullfile(out,'test_roc.json'),p31.roc(te.Class,scores,c.Classes));
  keep=ismember(te.Path,d.DedupTestPaths); p3.put(fullfile(out,'deduplicated_test_metrics.json'),p3.metrics(rows.Actual(keep),rows.Predicted(keep),c.Classes)); n=height(te);
 end
 assert(isequal(hashes,p31.codehash),'p31:CodeChanged','Preprocessing changed during training.');
 result=struct('Version','3.1','Mode',mode,'DeepCandidates',height(candidates),'TestImages',n,'MaskRequiredForROI',true,'SVMCompleted',env.StatisticsInstalled,'ClinicalValidation',false);
 p3.put(fullfile(out,'summary.json'),result); p31.report(out,result,candidates); p3.put(fullfile(out,'STATUS.txt'),'COMPLETED'); disp(result);
catch err
 p3.put(fullfile(out,'STATUS.txt'),"FAILED: "+string(err.message)); rethrow(err);
end
end
function r=prepare(d,out)
T=d.Table(d.Table.Split=="train",:); rng(42,'twister'); selected=[]; used=strings(0,1);
for j=1:3
 ix=find(T.Class==d.Classes(j)); ix=ix(randperm(numel(ix))); n=0; target=13+(j==3);
 for k=ix'
  if ismember(T.Group(k),used), continue; end
  selected(end+1)=k; used(end+1)=T.Group(k); n=n+1; %#ok<AGROW>
  if n==target, break; end
 end
 assert(n==target,'p31:Masks','Insufficient independent filename groups.');
end
M=T(selected,{'Path','Class','Group'}); M.ID=compose('mask_%03d',(1:40)'); M.Role=repmat("development",40,1);
start=1; for j=1:3, n=13+(j==3); a=6+(j<3); M.Role(start+a:start+n-1)="control"; start=start+n; end
M.SourceHash=strings(40,1); for i=1:40, M.SourceHash(i)=p3.file_hash(M.Path(i)); end
writetable(M,fullfile(out,'mask_manifest.csv')); mkdir(fullfile(out,'masks'));
r=struct('ManifestSHA256',d.ManifestSHA256,'MaskListSHA256',p3.file_hash(fullfile(out,'mask_manifest.csv')),'Count',40,'ManualMasksCreated',false);
p3.put(fullfile(out,'mask_protocol.json'),r); p3.put(fullfile(out,'STATUS.txt'),'COMPLETED: mask list; manual annotation pending');
end
