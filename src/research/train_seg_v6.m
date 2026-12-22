function out=train_seg_v6(approval)
error('PneumoAI:FrozenRelease','Historical entry point retained for method provenance. This final release does not start training or repeat held-out evaluation.');
% Kontrol kümesini okumaz. Onay olmadan optimizasyon başlamaz.
if nargin<1 || string(approval)~="EGITIMI_ONAYLIYORUM"
 error('v6:Approval','Önce süre tahminini inceleyip eğitimi açıkça onaylayın.');
end
root=fileparts(mfilename('fullpath'));addpath(root);run_v6_preparation_tests;
bench=jsondecode(fileread(fullfile(root,'results_v6','benchmark.json')));
assert(strcmp(bench.Status,'BENCHMARK_PASSED_AWAITING_APPROVAL'));
folder=fullfile(root,'training_v6');plan=jsondecode(fileread(fullfile(folder,'training_plan.json')));
assert(plan.Epochs==50&&plan.MiniBatchSize==4&&plan.DevelopmentCount==20);
locks=jsondecode(fileread(fullfile(folder,'execution_code_lock.json')));fields=fieldnames(locks);
for k=1:numel(fields)
 item=locks.(fields{k});assert(strcmpi(p3.file_hash(fullfile(root,item.File)),item.SHA256),'v6:Code','Eğitim kodu kilitle uyuşmuyor.');
end
T=readtable(fullfile(folder,'development_locked.csv'),'TextType','string','Delimiter',',');
X=zeros(256,256,3,20,'single');M=false(256,256,20);meta=cell(20,1);references=cell(20,1);
for i=1:20
 references{i}=imread(T.MaskPath(i))>0;[X(:,:,:,i),M(:,:,i),meta{i}]=geometry_v6(imread(T.Path(i)),references{i});
end
out=fullfile(root,'results_v6',"segmentation_run_"+string(datetime('now','Format','yyyyMMdd_HHmmss_SSS')));assert(~isfolder(out));mkdir(out);mkdir(fullfile(out,'oof_masks'));
copyfile(fullfile(folder,'training_plan.json'),fullfile(out,'training_plan.json'));copyfile(fullfile(folder,'development_locked.csv'),fullfile(out,'development_locked.csv'));copyfile(fullfile(folder,'execution_code_lock.json'),fullfile(out,'execution_code_lock.json'));
p3.put(fullfile(out,'status.json'),struct('Status','RUNNING','ControlRead',false));
try
 Dice=zeros(20,1);IoU=Dice;Retention=Dice;Fallback=false(20,1);
 for fold=1:5
  fprintf('V6 fold %d/5 | 16 training / 4 holdout\n',fold);
  net=fit(T.Fold~=fold,"fold_"+string(fold));holdout=find(T.Fold==fold);
  for i=holdout'
   prob=predict(net,dlarray(gpuArray(X(:,:,:,i)),'SSCB'));prob=gather(extractdata(prob));
   [mask,box,ok]=postprocess_seg_v6(prob(:,:,2),meta{i});ref=references{i};
   Dice(i)=2*nnz(mask&ref)/max(1,nnz(mask)+nnz(ref));IoU(i)=nnz(mask&ref)/max(1,nnz(mask|ref));
   Retention(i)=nnz(ref(box(2):box(4),box(1):box(3)))/nnz(ref);Fallback(i)=~ok;
   imwrite(uint8(mask)*255,fullfile(out,'oof_masks',T.ID(i)+".png"));
  end
 end
 cv=T(:,{'ID','Class','Group','Fold'});cv.Dice=Dice;cv.IoU=IoU;cv.Retention=Retention;cv.Fallback=Fallback;writetable(cv,fullfile(out,'development_oof.csv'));
 summary=struct('Images',20,'Folds',5,'MedianDice',median(Dice),'MeanDice',mean(Dice),'MedianIoU',median(IoU),'FallbackCount',sum(Fallback),'StudentReferences',true,'ControlEvaluated',false,'Policy','All out-of-fold results retained; fixed 50 epochs, no parameter reselection');
 p3.put(fullfile(out,'development_cv.json'),summary);
 fprintf('V6 final fit | all 20 development images\n');net=fit(true(20,1),"final");net=dlupdate(@gather,net);
 bundle=struct('Net',net,'Classes',["background","lung"],'Plan',plan,'DevelopmentCV',summary,'InputNormalization',bench.InputNormalization,'CodeLock',locks,'Approval',string(approval),'NewControlEvaluated',false);
 save(fullfile(out,'seg_model_v6.mat'),'bundle','-v7.3');
 params=struct('Architecture','DeepLabv3+','Backbone','ResNet-18','InputSize',[256 256 3],'ClassOrder',["background","lung"],'Threshold',.5,'Postprocess',plan.Postprocess,'Gate',plan.Gate,'Epochs',50,'Seed',42,'DevelopmentManifestSHA256',plan.DevelopmentManifestSHA256,'NewControlListSHA256',plan.NewControlListSHA256,'ModelSHA256',p3.file_hash(fullfile(out,'seg_model_v6.mat')),'ControlEvaluated',false);
 p3.put(fullfile(out,'seg_params_v6.json'),params);
 writeHash(fullfile(out,'seg_model_v6.mat'));writeHash(fullfile(out,'seg_params_v6.json'));
 p3.put(fullfile(out,'status.json'),struct('Status','TRAINED_AND_LOCKED_CONTROL_NOT_EVALUATED','ControlRead',false,'Output',out));
 fprintf('V6 training completed and locked. Control evaluation NOT performed.\n%s\n',out);
catch err
 p3.put(fullfile(out,'status.json'),struct('Status','FAILED','Error',err.message,'Identifier',err.identifier,'ControlRead',false));rethrow(err);
end
 function net=fit(index,name)
  rng(plan.Seed);net=deeplabv3plus([256 256],2,'resnet18');net=dlupdate(@gpuArray,net);
  average=[];averageSq=[];iteration=0;rows=find(index);history=zeros(plan.Epochs,3);timer=tic;
  for epoch=1:plan.Epochs
   order=rows(randperm(numel(rows)));epochLoss=0;batches=0;
   for start=1:4:numel(order)
    batch=order(start:min(start+3,numel(order)));xb=zeros(256,256,3,numel(batch),'single');yb=zeros(256,256,2,numel(batch),'single');
    for j=1:numel(batch)
     rowIndex=batch(j);[xb(:,:,:,j),batchMask]=augment_v6(X(:,:,:,rowIndex),M(:,:,rowIndex),meta{rowIndex});yb(:,:,1,j)=~batchMask;yb(:,:,2,j)=batchMask;
    end
    [loss,grad,state]=dlfeval(@gradients,net,dlarray(gpuArray(xb),'SSCB'),dlarray(gpuArray(yb),'SSCB'));
    assert(isfinite(double(gather(extractdata(loss)))),'v6:Loss','Sonlu olmayan eğitim kaybı.');net.State=state;iteration=iteration+1;
    [net,average,averageSq]=adamupdate(net,grad,average,averageSq,iteration,plan.InitialLearnRate);
    epochLoss=epochLoss+double(gather(extractdata(loss)));batches=batches+1;
   end
   history(epoch,:)=[epoch epochLoss/batches toc(timer)];
   if epoch==1||mod(epoch,10)==0,fprintf('%s epoch %d/50 | loss %.4f | %.1f s\n',name,epoch,history(epoch,2),history(epoch,3));end
  end
  writetable(array2table(history,'VariableNames',{'Epoch','MeanTrainingLoss','ElapsedSeconds'}),fullfile(out,name+"_training.csv"));
 end
end
function [loss,grad,state]=gradients(net,x,t)
[y,state]=forward(net,x);loss=loss_v6(y,t);grad=dlgradient(loss,net.Learnables);
end
function writeHash(path)
f=fopen(path+".sha256",'w');assert(f>=0);cleanup=onCleanup(@()fclose(f));fprintf(f,'%s\n',p3.file_hash(path));
end
