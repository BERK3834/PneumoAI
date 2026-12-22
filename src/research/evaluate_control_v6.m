function out=evaluate_control_v6(runDir)
error('PneumoAI:FrozenRelease','Historical entry point retained for method provenance. This final release does not start training or repeat held-out evaluation.');
root=fileparts(mfilename('fullpath'));addpath(root);runDir=string(runDir);
model=fullfile(runDir,'seg_model_v6.mat');paramsFile=fullfile(runDir,'seg_params_v6.json');
assert(strcmpi(p3.file_hash(model),strtrim(fileread(model+".sha256"))));
assert(strcmpi(p3.file_hash(paramsFile),strtrim(fileread(paramsFile+".sha256"))));
p=jsondecode(fileread(paramsFile));assert(strcmpi(p.ModelSHA256,p3.file_hash(model)));
list=fullfile(root,'new_control_list.csv');assert(strcmpi(p3.file_hash(list),p.NewControlListSHA256));
T=readtable(list,'TextType','string','Delimiter',',','VariableNamingRule','preserve');assert(height(T)==20);
L=load(model,'bundle');bundle=L.bundle;keys=fieldnames(bundle.CodeLock);
for k=1:numel(keys),item=bundle.CodeLock.(keys{k});assert(strcmpi(p3.file_hash(fullfile(root,item.File)),item.SHA256));end
for i=1:20
 assert(strcmpi(p3.file_hash(T.Path(i)),T.SourceHash(i)));
 f=fullfile(root,'mask_work_v6','new_control','masks',T.ID(i)+".png");
 rec=jsondecode(fileread(fullfile(root,'mask_work_v6','new_control','records',T.ID(i)+".json")));
 assert(strcmpi(p3.file_hash(f),rec.MaskSHA256));
end
out=fullfile(runDir,'control_evaluation');assert(~isfolder(out),'v6:Once','Kontrol değerlendirmesi daha önce başlatılmış. Tekrar çalıştırmayın.');mkdir(out);
p3.put(fullfile(out,'status.json'),struct('Status','STARTED','ModelSHA256',p.ModelSHA256));
net=dlupdate(@gpuArray,bundle.Net);
try
 T=measure(T,"new_control",true);writetable(T,fullfile(out,'new_control_metrics.csv'));
 classes=["Normal","Bacterial","Viral"];per=zeros(1,3);for c=1:3,per(c)=sum(T.Fallback(T.Class==classes(c)));end
 retained=sum(T.Retention>=.95 & ~T.Fallback);
 gate=struct('MedianDice',median(T.Dice),'MeanDice',mean(T.Dice),'MedianIoU',median(T.IoU),'RetentionPassCount',retained,'FallbackPerClass',per,'Classes',classes,'Passed',median(T.Dice)>=.80&&retained>=18&&all(per<=1),'StudentReferences',true,'IndependentReviewVerified',false,'ModelSHA256',p.ModelSHA256,'NewControlOnly',true);
 p3.put(fullfile(out,'mask_gate.json'),gate);disp(gate);
 old=readtable(fullfile(root,'mask_work','mask_manifest.csv'),'TextType','string','Delimiter',',');old=old(old.Role=="control",:);
 old=measure(old,"old_control",false);writetable(old,fullfile(out,'old_control_historical_metrics.csv'));
 p3.put(fullfile(out,'historical_only.json'),struct('MedianDice',median(old.Dice),'MedianIoU',median(old.IoU),'UsedForGate',false,'PreviouslyExposed',true));
 p3.put(fullfile(out,'status.json'),struct('Status','COMPLETED','Passed',gate.Passed,'TrainingPerformed',false));
 fprintf('V6 CONTROL COMPLETED. No ROI training started.\n%s\n',out);
catch err
 p3.put(fullfile(out,'status.json'),struct('Status','FAILED_DO_NOT_RERUN','Error',err.message));rethrow(err);
end
 function Q=measure(Q,tag,isNew)
  n=height(Q);Q.Dice=zeros(n,1);Q.IoU=zeros(n,1);Q.Retention=zeros(n,1);Q.Fallback=false(n,1);
  for j=1:n
   if isNew,f=fullfile(root,'mask_work_v6','new_control','masks',Q.ID(j)+".png");else,f=fullfile(root,'mask_work','masks',Q.ID(j)+".png");end
   ref=imread(f)>0;g=imread(Q.Path(j));[x,~,meta]=geometry_v6(g,ref);
   prediction=predict(net,dlarray(gpuArray(x),'SSCB'));prediction=gather(extractdata(prediction));
   [m,box,ok]=postprocess_seg_v6(prediction(:,:,2),meta);
   Q.Dice(j)=2*nnz(m&ref)/max(1,nnz(m)+nnz(ref));Q.IoU(j)=nnz(m&ref)/max(1,nnz(m|ref));Q.Retention(j)=nnz(ref(box(2):box(4),box(1):box(3)))/max(1,nnz(ref));Q.Fallback(j)=~ok;
   if ndims(g)==3,g=rgb2gray(g);end
   rgb=repmat(im2single(g),1,1,3);a=bwperim(ref);b=bwperim(m);
   for channel=1:3,v=rgb(:,:,channel);v(a)=single(channel==2);v(b)=single(channel==1);rgb(:,:,channel)=v;end
   imwrite(rgb,fullfile(out,"seg_gallery_"+tag+"_"+Q.ID(j)+".png"));
  end
 end
end
