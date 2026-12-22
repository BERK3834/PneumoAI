function out=run_roi_v6(approval)
error('PneumoAI:FrozenRelease','Historical entry point retained for method provenance. This final release does not start training or repeat held-out evaluation.');
% Training and validation only. Test evaluation is a separate stage.
assert(nargin==1&&strcmp(approval,'EGITIMI_ONAYLIYORUM'),'v6:Approval','Explicit training approval required.');
root=fileparts(mfilename('fullpath')); addpath(root);
c=jsondecode(fileread(fullfile(root,'roi_config_v6.json'))); classes=["Normal","Bacterial","Viral"];
assert(strcmpi(p3.file_hash(fullfile(c.PreviousRun,'training_rows.csv')),c.TrainSHA256));
assert(strcmpi(p3.file_hash(fullfile(c.PreviousRun,'validation_rows.csv')),c.ValidationSHA256));
assert(strcmpi(p3.file_hash(fullfile(c.PreviousRun,'candidates.csv')),c.CandidatesSHA256));
seg=fullfile(root,'results_v6','segmentation_run_20261221_223910_815');
gate=jsondecode(fileread(fullfile(seg,'control_evaluation','mask_gate.json'))); assert(gate.Passed);
tr=readtable(fullfile(c.PreviousRun,'training_rows.csv'),'TextType','string','Delimiter',',','NumHeaderLines',0,'VariableNamingRule','preserve');
va=readtable(fullfile(c.PreviousRun,'validation_rows.csv'),'TextType','string','Delimiter',',','NumHeaderLines',0,'VariableNamingRule','preserve');
assert(height(tr)==3805&&height(va)==948&&all(tr.Split=="train")&&all(va.Split=="validation"));
assert(isempty(intersect(tr.PixelHash,va.PixelHash)));
assert(gpuDeviceCount>0,'v6:GPU','GPU required for this configured run.');
disk=javaObject('java.io.File',root); assert(disk.getUsableSpace()>5*1024^3,'v6:Disk','At least 5 GB free space required.');
out=fullfile(root,'results_v6',char("roi_run_"+string(datetime('now','Format','yyyyMMdd_HHmmss_SSS')))); mkdir(out);
p3.put(fullfile(out,'status.json'),struct('State','PREPARING','TestEvaluated',false));
codeFiles={'run_roi_v6.m','roi_input_v6.m','roi_features_v6.m','roi_read_v6.m','roi_svm_v6.m','segment_learned_v6.m','geometry_v6.m','postprocess_seg_v6.m'};
codeLock=struct; for k=1:numel(codeFiles), codeLock.(matlab.lang.makeValidName(codeFiles{k}))=p3.file_hash(fullfile(root,codeFiles{k})); end
p3.put(fullfile(out,'code_lock.json'),codeLock);
p3.put(fullfile(out,'plan.json'),struct('Seed',42,'Batch',16,'Epochs',10,'LearnRate',1e-4,'SegmentationModelSHA256',gate.ModelSHA256,'TrainingRowsSHA256',p3.file_hash(fullfile(c.PreviousRun,'training_rows.csv')),'ValidationRowsSHA256',p3.file_hash(fullfile(c.PreviousRun,'validation_rows.csv')),'ControlIndependentReview',gate.IndependentReviewVerified,'TestEvaluated',false));
try
 [tr,X]=cache(tr,out,'train'); [va,V]=cache(va,out,'validation');
 writetable(tr,fullfile(out,'training_rows.csv')); writetable(va,fullfile(out,'validation_rows.csv'));
 fallback=table;
 for k=1:3
  fallback=[fallback;table(classes(k),sum(tr.Class==classes(k)&tr.Fallback),sum(tr.Class==classes(k)),sum(va.Class==classes(k)&va.Fallback),sum(va.Class==classes(k)),'VariableNames',{'Class','TrainingFallback','TrainingCount','ValidationFallback','ValidationCount'})]; %#ok<AGROW>
 end
 writetable(fallback,fullfile(out,'fallback_by_class.csv'));
 save(fullfile(out,'features.mat'),'X','V');
 fprintf('A-ROI: 9 SVM validation candidates.\n');
 rng(42,'twister'); [bundle,svmMetrics,grid]=roi_svm_v6(X,V,tr.Class,va.Class,classes);
 bundle.SegmentationModelSHA256=gate.ModelSHA256;
 y=categorical(tr.Class,classes,classes); counts=countcats(y);
 save(fullfile(out,'svm_roi_model.mat'),'bundle'); writetable(grid,fullfile(out,'svm_grid.csv')); p3.put(fullfile(out,'svm_validation.json'),svmMetrics);
 p3.put(fullfile(out,'svm_roi_model.mat.sha256'),p3.file_hash(fullfile(out,'svm_roi_model.mat')));
 fprintf('Run E: ResNet-50 learned ROI, 10 epochs, GPU.\n');
 rng(42,'twister'); net=imagePretrainedNetwork('resnet50',NumClasses=3);
 train=imageDatastore(cellstr(tr.CachePath),'FileExtensions','.mat','ReadFcn',@roi_read_v6,'Labels',y);
 val=imageDatastore(cellstr(va.CachePath),'FileExtensions','.mat','ReadFcn',@roi_read_v6,'Labels',categorical(va.Class,classes,classes));
 aug=imageDataAugmenter('RandRotation',[-5 5],'RandXTranslation',[-10 10],'RandYTranslation',[-10 10],'RandScale',[.95 1.05]);
 input=augmentedImageDatastore([224 224],train,'DataAugmentation',aug);
 weights=single(sum(counts)./(3*counts));
 options=trainingOptions('adam','InitialLearnRate',1e-4,'MaxEpochs',10,'MiniBatchSize',16,'Shuffle','every-epoch','ValidationData',val,'ValidationFrequency',ceil(height(tr)/16),'Metrics',fScoreMetric(Name="macroF1",AverageType="macro"),'ObjectiveMetricName','macroF1','OutputNetwork','best-validation','ExecutionEnvironment','gpu','Plots','none','Verbose',true);
 [net,info]=trainnet(input,net,@(Y,T)crossentropy(Y,T,weights,WeightsFormat="C"),options);
 [m,rows]=p3.score(net,val,classes,16,'gpu'); rows.ProcessedPath=va.Path;
 bundle=struct('Net',net,'Classes',classes,'Method','learned_roi','Architecture','resnet50','SegmentationModelSHA256',gate.ModelSHA256,'CodeLock',codeLock,'Mode','full');
 save(fullfile(out,'resnet50_roi_model.mat'),'bundle','info','-v7.3'); writetable(rows,fullfile(out,'validation_predictions.csv')); p3.put(fullfile(out,'validation_metrics.json'),m);
 p3.put(fullfile(out,'resnet50_roi_model.mat.sha256'),p3.file_hash(fullfile(out,'resnet50_roi_model.mat')));
 old=readtable(fullfile(c.PreviousRun,'candidates.csv'),'TextType','string','Delimiter',',','NumHeaderLines',0,'VariableNamingRule','preserve');
 old.ROI=false(height(old),1);
 old=[old;table("resnet50","learned_roi",m.MacroF1,m.BalancedAccuracy,string(fullfile(out,'resnet50_roi_model.mat')),true,'VariableNames',old.Properties.VariableNames)];
 old=sortrows(old,{'MacroF1','BalancedAccuracy','ROI'},{'descend','descend','ascend'});
 writetable(old,fullfile(out,'candidates_validation.csv'));
 for k=1:numel(codeFiles), assert(codeLock.(matlab.lang.makeValidName(codeFiles{k}))==p3.file_hash(fullfile(root,codeFiles{k}))); end
 p3.put(fullfile(out,'selection_locked.json'),struct('Model',old.Model(1),'Architecture',old.Architecture(1),'Method',old.Method(1),'ModelSHA256',p3.file_hash(old.Model(1)),'BeforeTest',true,'SelectionScope','CNN candidates; SVM remains comparison baseline','HistoricalTestExposure',true));
 p3.put(fullfile(out,'status.json'),struct('State','TRAINED_VALIDATION_LOCKED','TestEvaluated',false));
 fprintf('ROI TRAINING COMPLETED. Test not evaluated.\n%s\n',out);
catch err
 p3.put(fullfile(out,'status.json'),struct('State','FAILED','Message',err.message,'TestEvaluated',false)); rethrow(err);
end
end
function [T,F]=cache(T,out,name)
folder=fullfile(out,name); mkdir(folder); F=zeros(height(T),28); T.CachePath=strings(height(T),1); T.Fallback=false(height(T),1);
for i=1:height(T)
 [a,mask,meta]=roi_input_v6(T.Path(i),T.PixelHash(i)); F(i,:)=roi_features_v6(a,mask);
 T.CachePath(i)=string(fullfile(folder,sprintf('%06d.mat',i))); T.Fallback(i)=meta.Fallback;
 save(T.CachePath(i),'a','mask','meta');
 if mod(i,100)==0, fprintf('ROI cache %s %d / %d\n',name,i,height(T)); end
end
end
