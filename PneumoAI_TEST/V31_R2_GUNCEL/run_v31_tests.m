function run_v31_tests
folder=tempname; mkdir(folder); cleanup=onCleanup(@()rmdir(folder,'s'));
im=uint8(repmat(linspace(0,255,160),96,1)); path=fullfile(folder,'image.png'); imwrite(im,path);
for method=["baseline","enhanced","roi"]
 [x,a]=p31.input(path,method); assert(isequal(size(x),[224 224 3]) && all(isfinite(x),'all'));
 f=p31.features(a); assert(numel(f)==28 && all(isfinite(f)));
 assert(isequal(x,p31.input(path,method)));
end
[~,box,ok]=p31.segment(zeros(80,100,'single')); assert(~ok && isequal(box,[1 1 100 80]));
r=p31.roc(["A";"B"],[1 0;0 1],["A","B"]); assert(all(r.AUC==1));
r=p31.roc(["A";"B"],ones(2),["A","B"]); assert(all(r.AUC==.5));
r=p31.roc(["A";"A"],ones(2),["A","B"]); assert(all(isnan(r.AUC)));
imageDataAugmenter('RandScale',[.95 1.05]);
maskdir=fullfile(folder,'review'); mkdir(maskdir); mkdir(fullfile(maskdir,'masks'));
zeroPath=fullfile(folder,'zero.png'); imwrite(zeros(32,40,'uint8'),zeroPath);
T=table(repmat(string(zeroPath),40,1),repmat("Normal",40,1),compose('mask_%03d',(1:40)'), ...
 [repmat("development",20,1);repmat("control",20,1)],repmat(p3.file_hash(zeroPath),40,1), ...
 'VariableNames',{'Path','Class','ID','Role','SourceHash'});
writetable(T,fullfile(maskdir,'mask_manifest.csv'));
p3.put(fullfile(maskdir,'mask_protocol.json'),struct('ManifestSHA256','synthetic','MaskListSHA256',p3.file_hash(fullfile(maskdir,'mask_manifest.csv'))));
for i=1:40, imwrite(ones(32,40,'uint8')*255,fullfile(maskdir,'masks',T.ID(i)+".png")); end
approve_masks_v31(maskdir,'synthetic annotator','synthetic reviewer');
gate=evaluate_masks_v31(maskdir); assert(~gate.Passed && gate.MedianDice==0);
fprintf('PASS synthetic mask failure gate; no real reference annotation.\n');
if exist('perfcurve','file')
 rng(42); y=rand(30,1)>.5; s=rand(30,1); [~,~,~,auc]=perfcurve(y,s,true);
 % MATLAB string(logical) can be "1"/"0"; use explicit labels.
 labels=repmat("N",30,1); labels(y)="P"; r=p31.roc(labels,s,"P"); assert(abs(r.AUC-auc)<1e-12);
end
fprintf('PASS V3.1: preprocessing, features, deterministic fallback, ROC ties/perfect/missing class. No real training.\n');
if exist('fitcecoc','file') && license('test','Statistics_Toolbox')
 c=p31.defaults; paths=strings(18,1); labels=paths; rng(7);
 for i=1:18
  k=ceil(i/6); paths(i)=string(fullfile(folder,sprintf('f%d.png',i))); labels(i)=c.Classes(k);
  a=uint8(min(255,max(0,40*k+20*randn(32,40)))); imwrite(a,paths(i));
 end
 T=table(paths,labels,'VariableNames',{'Path','Class'}); tr=T(mod((1:18)',6)>1,:); va=T(mod((1:18)',6)<=1,:);
 [bundle,m]=p31.svm(tr,va,c); assert(isfinite(m.MacroF1));
 bundle.CodeHash=p31.codehash; bundle.Mode="synthetic-test"; save(fullfile(folder,'model.mat'),'bundle');
 p=predict_v31(fullfile(folder,'model.mat'),paths(1)); assert(numel(p.Scores)==3);
 fprintf('PASS V3.1 synthetic SVM fit/save/reload/predict.\n');
else
 fprintf('SKIP SVM integration: Statistics toolbox unavailable.\n');
end
end
