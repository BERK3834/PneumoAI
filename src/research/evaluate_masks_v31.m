function r=evaluate_masks_v31(folder)
error('PneumoAI:FrozenRelease','Historical entry point retained for method provenance. This final release does not start training or repeat held-out evaluation.');
protocol=jsondecode(fileread(fullfile(folder,'mask_protocol.json')));
review=jsondecode(fileread(fullfile(folder,'reference_review.json')));
assert(p3.file_hash(fullfile(folder,'mask_manifest.csv'))==string(protocol.MaskListSHA256),'p31:Masks','Mask list changed.');
o=detectImportOptions(fullfile(folder,'mask_manifest.csv'),'TextType','string','Delimiter',','); T=readtable(fullfile(folder,'mask_manifest.csv'),o);
assert(height(T)==40 && sum(T.Role=="control")==20);
dice=zeros(40,1); iou=dice; retention=dice; fallback=false(40,1);
for i=1:40
 assert(p3.file_hash(T.Path(i))==T.SourceHash(i),'p31:Source','Source changed.');
 maskPath=fullfile(folder,'masks',T.ID(i)+".png");
 assert(p3.file_hash(maskPath)==string(review.MaskHashes{i}),'p31:MaskChanged','Reference changed since review.');
 g=cxr.read_image(T.Path(i)); ref=imread(maskPath)>0;
 assert(isequal(size(g),size(ref)) && any(ref(:)),'p31:Mask','Invalid reference mask.');
 [m,b,ok]=p31.segment(g); fallback(i)=~ok;
 if ok, dice(i)=2*nnz(m&ref)/(nnz(m)+nnz(ref)); iou(i)=nnz(m&ref)/nnz(m|ref); end
 retention(i)=nnz(ref(b(2):b(4),b(1):b(3)))/nnz(ref);
end
T.Dice=dice; T.IoU=iou; T.Retention=retention; T.Fallback=fallback;
ix=T.Role=="control"; classes=["Normal","Bacterial","Viral"]; per=zeros(1,3);
for j=1:3, per(j)=sum(fallback(ix & T.Class==classes(j))); end
r=struct('ManifestSHA256',protocol.ManifestSHA256,'MedianDice',median(dice(ix)), ...
 'RetentionPassCount',sum(retention(ix)>=.95),'FallbackPerClass',per, ...
 'Passed',median(dice(ix))>=.8 && sum(retention(ix)>=.95)>=18 && all(per<=1),'StudentReferences',true);
writetable(T,fullfile(folder,'mask_metrics.csv')); p3.put(fullfile(folder,'mask_evaluation.json'),r);
end
