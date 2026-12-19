function run_tests()
% Synthetic integration tests; never reads/writes the user's real dataset.
[lab,grp]=cxr.label('PNEUMONIA','person447_virus_921_1.jpeg');
assert(lab=="Viral" && grp=="person_447",'Numeric filename suffix must be recognized');
[lab,~]=cxr.label('PNEUMONIA','person447_virus_921_extra.jpeg');
assert(lab=="",'Arbitrary suffix must not be accepted');
[lab,~]=cxr.label('NORMAL','IM-101-1.png'); assert(lab=="Normal");
[lab,~]=cxr.label('NORMAL','NORMAL2-IM-101-1.jpeg'); assert(lab=="Normal");
[lab,~]=cxr.label('NORMAL','IM-101-1_extra.jpeg'); assert(lab=="");
base=string(tempname); mkdir(base); cleanup=onCleanup(@() rmdir(base,'s'));
root=fullfile(base,'dataset','chest_xray'); rng(17,'twister');
for sp=["train","val","test"]
    mkdir(fullfile(root,sp,'NORMAL')); mkdir(fullfile(root,sp,'PNEUMONIA'));
    count=12; offset=0;
    if sp=="test", count=3; offset=1000; elseif sp=="val", count=1; offset=2000; end
    for c=1:3
        for j=1:count
            id=offset+c*100+j; a=uint8(randi([0 255],[40+j,60+j]));
            [folder,name]=sampleName(c,id,j);
            imwrite(a,fullfile(root,sp,folder,name));
        end
    end
end
% Decoded duplicate with a new filename and different encoding.
a=imread(fullfile(root,'train','NORMAL','IM-101-1.png'));
imwrite(repmat(a,1,1,3),fullfile(root,'train','NORMAL','IM-999-1.png'));
imwrite(uint8(randi([0 255],[45 73])),fullfile(root,'train','NORMAL','IM-999-2.png'));
testFile=fullfile(root,'test','NORMAL','IM-1101-1.png');
copyfile(testFile,fullfile(root,'test','NORMAL','IM-9000-1.png'));
copyfile(testFile,fullfile(root,'train','NORMAL','IM-9001-1.png'));
imwrite(uint8(randi([0 255],[50 70])),fullfile(root,'train','NORMAL','IM-1102-7.png'));
imwrite(a,fullfile(root,'train','PNEUMONIA','unknown.png'));
bad=fullfile(root,'train','PNEUMONIA','person8000_virus_1.png');
fid=fopen(bad,'w'); fprintf(fid,'not an image'); fclose(fid);
before=cxr.hash_pixels(repmat(imread(testFile),1,1,3));
out1=fullfile(base,'v1'); r1=cxr.pipeline(fullfile(base,'dataset'),out1,false);
T=readtable(fullfile(out1,'manifest.csv'),'TextType','string');
assert(all(sum(r1.Counts,1)>0));
assert(sum(T.Split=="test")==10,'Original test membership changed');
assert(sum(T.Status=="duplicate_development")==1);
assert(sum(T.Status=="duplicate_of_test")==1);
assert(sum(T.Status=="filename_group_overlaps_test")==1);
assert(sum(T.Status=="unknown_label_or_id")==1);
assert(sum(T.Status=="unreadable_or_unsupported")==1);
assert(T.Group(endsWith(T.Path,'IM-101-1.png'))==T.Group(endsWith(T.Path,'IM-999-2.png')));
for pair=[1 2;1 3;2 3]'
    sp=["train","validation","test"];
    assert(isempty(intersect(T.Group(T.Split==sp(pair(1))),T.Group(T.Split==sp(pair(2))))));
    assert(isempty(intersect(T.PixelHash(T.Split==sp(pair(1))),T.PixelHash(T.Split==sp(pair(2))))));
end
out2=fullfile(base,'v2'); cxr.pipeline(root,out2,true);
U=readtable(fullfile(out2,'manifest_processed.csv'),'TextType','string');
assert(isequal(T.Split,U.Split),'v1/v2 split mismatch');
for i=find(U.Status=="ok")'
    for col=["BaselinePath","ClahePath","GaussianPath"]
        b=imread(fullfile(out2,U.(col)(i)));
        assert(isa(b,'uint16') && isequal(size(b),[224 224]));
        f=im2single(b); assert(all(isfinite(f(:))) && min(f(:))>=0 && max(f(:))<=1);
    end
end
v=cxr.preprocess(ones(50,100,'single')*0.5);
assert(all(v(1:56,:,1)==0,'all') && all(v(169:end,:,1)==0,'all'));
assert(max(abs(v(57:168,:,1)-0.5),[],'all')<1e-5);
assert(before==cxr.hash_pixels(repmat(imread(testFile),1,1,3)));
% Synthetic V1.1 fixture exercises frozen-audit V2; not a real quality audit.
review=fullfile(base,'review_fixture'); mkdir(review);
writetable(T(:,{'Path','Class','Split','Status'}),fullfile(review,'image_quality.csv'));
tt=T(T.OriginalSplit=="test",:); writetable(tt,fullfile(review,'original_test_manifest.csv'));
[~,first]=unique(tt.PixelHash,'stable'); writetable(tt(sort(first),:),fullfile(review,'deduplicated_test_manifest.csv'));
fid=fopen(fullfile(review,'STATUS.txt'),'w'); fprintf(fid,'COMPLETED synthetic fixture'); fclose(fid);
fid=fopen(fullfile(review,'summary.json'),'w'); fprintf(fid,'{"SyntheticFixture":true}'); fclose(fid);
frozen=fullfile(base,'frozen_v2'); rr=run_v2(root,out1,review,frozen,64);
assert(rr.GeneratedPNGs==3*sum(T.Status=="ok") && rr.OriginalTest==10 && rr.AdditionalDeduplicatedTest==9);
F=readtable(fullfile(frozen,'manifest_processed.csv'),'TextType','string');
assert(isequal(T.Split,F.Split));
v21=fullfile(base,'v21'); result21=run_v21(root,out1,review,frozen,v21);
assert(result21.Accepted==r1.Accepted && result21.GeneratedPNGs==0 && result21.SplitPreserved);
assert(result21.SourcePixelHashesVerified==r1.Accepted && result21.OriginalTest==10);
assert(~result21.ModelTrained && ~result21.DetailedEvaluationCapped);
expectError(@() run_v21(root,out1,review,frozen,v21),'cxr:Exists');
expectError(@() run_v21(root,out1,review,frozen,fullfile(root,'unsafe')),'cxr:UnsafeOutput');
% Changed source pixels are rejected even when V2 already exists.
savedTest=imread(testFile); imwrite(uint8(255-savedTest),testFile);
expectError(@() run_v21(root,out1,review,frozen,fullfile(base,'changed_source')),'cxr:SourceChanged');
imwrite(savedTest,testFile);
small=cxr.preprocess(single([0 1;1 0]),32); assert(isequal(size(small),[32 32 3]));
[~,geom]=cxr.preprocess(ones(25,50,'single')/2,64); assert(geom.PaddingFraction==0.5);
expectError(@() cxr.preprocess(ones(2,2000,'single'),224),'cxr:TooThinForCLAHE');
expectError(@() run_v2(root,out1,review,frozen,64),'cxr:Exists');
assert(before==cxr.hash_pixels(repmat(imread(testFile),1,1,3)));
expectError(@() cxr.pipeline(root,out1,false),'cxr:Exists');
expectError(@() cxr.pipeline(root,fullfile(root,'output'),false),'cxr:UnsafeOutput');
emptyDir=fullfile(base,'empty'); mkdir(emptyDir);
expectError(@() cxr.pipeline(emptyDir,fullfile(base,'emptyOut'),false),'cxr:Root');
% Multiple extracted copies must not be silently combined or picked at random.
other=fullfile(base,'dataset','second_copy');
for sp=["train","test"]
    for folder=["NORMAL","PNEUMONIA"]
        mkdir(fullfile(other,sp,folder));
    end
end
expectError(@() cxr.pipeline(fullfile(base,'dataset'),fullfile(base,'ambiguousOut'),false),'cxr:Root');
% A conflicting test label must stop, preserving audit and FAILED marker.
copyfile(testFile,fullfile(root,'test','PNEUMONIA','person9999_virus_1.png'));
failed=fullfile(base,'conflict');
expectError(@() cxr.pipeline(root,failed,false),'cxr:TestReview');
assert(contains(fileread(fullfile(failed,'STATUS.txt')),'FAILED'));
delete(fullfile(root,'test','PNEUMONIA','person9999_virus_1.png'));
imwrite(a,fullfile(root,'test','PNEUMONIA','unrecognized.png'));
expectError(@() cxr.pipeline(root,fullfile(base,'unknownTest'),false),'cxr:TestReview');
fprintf('PASS: synthetic audit, three labels, deterministic grouped splits, duplicate/conflict/corrupt handling, original test preservation, v2 PNG round-trip, padding, source protection, failure guards.\n');
end
function [folder,name]=sampleName(c,id,j)
if c==1
    folder='NORMAL'; name=sprintf('IM-%d-%d.png',id,j);
elseif c==2
    folder='PNEUMONIA'; name=sprintf('person%d_bacteria_%d.png',id,j);
else
    folder='PNEUMONIA'; name=sprintf('person%d_virus_%d.png',id,j);
end
end
function expectError(f,id)
try
    f();
catch err
    assert(strcmp(err.identifier,id),'Unexpected error: %s',err.identifier);
    return;
end
error('Expected error did not occur: %s',id);
end
