function run_v21_tests(evidenceDir)
% Persistent evidence for V2.1 regressions; synthetic controls are not data.
assert(nargin==1,'cxr:Input','Pass a new folder for persistent test evidence.');
assert(~isfolder(evidenceDir) && ~isfile(evidenceDir),'cxr:Exists','Use a new evidence folder.');
mkdir(evidenceDir);
run_tests;
testDisk=fullfile(evidenceDir,'low_disk_must_not_exist');
expectError(@() cxr.check_disk(testDisk,5377,224,2*1024^3,0),'cxr:LowDisk');
assert(~isfolder(testDisk),'Disk preflight must not create output.');
d=cxr.check_disk(testDisk,5377,224,2*1024^3,20*1024^3);
assert(d.RequiredBytes>d.EstimatedOutputBytes && d.RequiredBytes<20*1024^3);
cfg=struct('DHashMax',4,'PHashMax',8,'SSIMMinimum',.9,'NCCMinimum',.9);
p=fullfile(evidenceDir,'test_config.json'); saveJSON(p,cfg);
c=cxr.review_config(p,5); assert(c.DHashMax==4);
cfg.DHashMax=6; saveJSON(p,cfg);
expectError(@() cxr.review_config(p,5),'cxr:CandidateCoverage');
cfg.DHashMax=-1; saveJSON(p,cfg);
failed=false;
try
    cxr.review_config(p,5);
catch
    failed=true;
end
assert(failed);
rng(42,'twister');
a=im2single(uint8(255*mat2gray(imgaussfilt(rand(180,240),3))));
imwrite(a,fullfile(evidenceDir,'jpeg_control.jpg'),'Quality',55);
jpeg=cxr.read_image(fullfile(evidenceDir,'jpeg_control.jpg'));
names=["identity","jpeg_55","resize_70_percent","rotate_3_degrees","contrast", ...
    "unrelated_random","constant_control","dhash_collision_control"];
inputs={a,jpeg,imresize(a,.7),imrotate(a,3,'bilinear','crop'),single(.1+.8*a), ...
    single(rand(size(a))),ones(size(a),'single')*.5,repmat(single(linspace(0,1,240)),180,1)};
rows=zeros(numel(names),5);
for k=1:numel(names)
    b=inputs{k}; base=a;
    if k==7, base=ones(size(a),'single')*.5; end
    if k==8, base=inputs{k}.^3; end
    s=cxr.similarity(base,b);
    rows(k,:)=[s.DHashDistance,s.PHashDistance,s.SSIM,s.NCC,s.NCCDefined];
end
assert(rows(1,1)==0 && rows(1,2)==0 && abs(rows(1,3)-1)<1e-6 && abs(rows(1,4)-1)<1e-6);
assert(all(isfinite(rows(:,1:3)),'all') && all(rows(:,1:2)>=0 & rows(:,1:2)<=64,'all'));
assert(rows(7,5)==0 && isnan(rows(7,4)),'Zero variance NCC must be explicitly undefined.');
assert(rows(8,1)==0 && rows(8,3)<.9,'dHash equality alone cannot confirm identity.');
assert(rows(2,3)>rows(6,3),'JPEG control should be closer than independent random pixels.');
R=array2table(rows,'VariableNames',{'DHashDistance','PHashDistance','SSIM','NCC','NCCDefined'});
R.Transformation=names'; R.PassesExploratoryRule=R.DHashDistance<=5 & R.PHashDistance<=8 & R.SSIM>=.9 & R.NCC>=.9;
writetable(R,fullfile(evidenceDir,'transformation_controls.csv'));
saveJSON(fullfile(evidenceDir,'test_summary.json'),struct('Passed',true,'TrainingPerformed',false, ...
    'Controls',numel(names),'Limit','Synthetic regression controls; not clinical sensitivity/specificity or dataset accuracy.'));
fprintf('PASS V2.1: frozen inputs, changed-source rejection, no-overwrite, disk guard, candidate coverage, transformations, undefined NCC, dHash collision.\n');
end
function expectError(f,id)
try
    f();
catch e
    assert(strcmp(e.identifier,id),'Expected %s; got %s',id,e.identifier); return;
end
error('cxr:Test','Expected failure: %s',id);
end
function saveJSON(p,value)
fid=fopen(p,'w','n','UTF-8'); assert(fid>0); c=onCleanup(@() fclose(fid));
fprintf(fid,'%s',jsonencode(value,PrettyPrint=true));
end
