function result=run_v2(datasetRoot,v1Output,v11Output,outputDir,targetSize)
% Export from the frozen V1 split after V1.1 review, without repartitioning.
if nargin<5, targetSize=224; end
validateattributes(targetSize,{'numeric'},{'scalar','integer','>=',16,'<=',2048});
root=canonical(datasetRoot); v1=canonical(v1Output); v11=canonical(v11Output); out=canonical(outputDir);
for source=[root,v1,v11]
    assert(isfolder(source),'cxr:MissingData','Input folder missing.');
    assert(~strcmpi(source,out) && ~startsWith(lower(out),lower(source)+filesep) ...
        && ~startsWith(lower(source),lower(out)+filesep),'cxr:UnsafeOutput','Input and output folders must be separate.');
end
assert(~isfolder(out) && ~isfile(out),'cxr:Exists','Choose a NEW output folder.');
for folder=[v1,v11]
    assert(startsWith(strtrim(string(fileread(fullfile(folder,'STATUS.txt')))),"COMPLETED"),'cxr:Incomplete','Input audit incomplete.');
end
options=detectImportOptions(fullfile(v1,'manifest.csv'),'TextType','string');
options=setvartype(options,{'Path','OriginalSplit','Class','Group','PixelHash','Status', ...
    'Note','QualityFlag','DHash','Split','FilenameGroup'},'string');
T=readtable(fullfile(v1,'manifest.csv'),options);
Q=readtable(fullfile(v11,'image_quality.csv'),'TextType','string');
assert(isequaln(T(:,{'Path','Class','Split','Status'}),Q(:,{'Path','Class','Split','Status'})),'cxr:AuditMismatch','V1 and V1.1 rows/splits differ.');
test=readtable(fullfile(v11,'original_test_manifest.csv'),'TextType','string');
% CSV import may infer all-empty optional columns as numeric instead of text.
% Compare the fields that define identity and frozen membership explicitly.
for key=["Path","OriginalSplit","Class","Group","PixelHash","Status","Split"]
    assert(isequaln(string(T.(key)(T.OriginalSplit=="test")),string(test.(key))), ...
        'cxr:TestMismatch','Original test identity/membership differs: %s',key);
end
valid=find(T.Status=="ok");
assert(~isempty(valid) && all(ismember(T.Split(valid),["train","validation","test"])),'cxr:Split','Invalid split.');
for pair=[1 2;1 3;2 3]'
    sp=["train","validation","test"];
    a=T(T.Split==sp(pair(1)),:); b=T(T.Split==sp(pair(2)),:);
    assert(isempty(intersect(a.Group,b.Group)) && isempty(intersect(a.PixelHash,b.PixelHash)),'cxr:Overlap','Accepted split overlaps.');
end
disk=cxr.check_disk(out,numel(valid),targetSize);
mkdir(out); write(fullfile(out,'STATUS.txt'),'RUNNING');
try
    write(fullfile(out,'disk_preflight.json'),jsonencode(disk,PrettyPrint=true));
    copyfile(fullfile(v1,'manifest.csv'),fullfile(out,'manifest_input.csv'));
    copyfile(fullfile(v11,'summary.json'),fullfile(out,'v1_1_summary.json'));
    cfg=struct('TargetSize',targetSize,'Interpolation','bilinear antialias', ...
        'Padding','center zero after filters','Normalization','im2single fixed bit-depth scaling', ...
        'CLAHEClipLimit',0.01,'CLAHETiles','max 8x8, limited by resized dimensions', ...
        'GaussianSigma',0.5,'Storage','uint16 PNG','SplitPolicy','frozen V1 manifest', ...
        'DatasetRoot',root,'V1Output',v1,'V11Output',v11,'MatlabVersion',version, ...
        'RunDate',string(datetime('now')));
    write(fullfile(out,'configuration.json'),jsonencode(cfg,PrettyPrint=true));
    methods=["baseline","clahe","clahe_gaussian"]; paths=strings(height(T),3);
    geometry=zeros(numel(valid),11); examples=zeros(1,3); classes=["Normal","Bacterial","Viral"];
    maxError=0;
    for k=1:numel(valid)
        if mod(k-1,100)==0, cxr.check_disk(out,numel(valid)-k+1,targetSize); end
        i=valid(k); src=canonical(fullfile(root,T.Path(i)));
        assert(startsWith(lower(src),lower(root)+filesep),'cxr:Path','Manifest path escapes dataset.');
        [a,rgb]=cxr.read_image(src);
        assert(cxr.hash_pixels(rgb)==T.PixelHash(i),'cxr:SourceChanged','Pixels changed since V1: %s',T.Path(i));
        [variants,g]=cxr.preprocess(a,targetSize);
        geometry(k,:)=[g.OriginalHeight,g.OriginalWidth,g.ResizedHeight,g.ResizedWidth, ...
            g.TargetSize,g.Top,g.Bottom,g.Left,g.Right,g.PaddingFraction,g.Scale];
        for m=1:3
            relative=fullfile('images',methods(m),T.Split(i),T.Class(i),sprintf('%06d.png',i));
            dst=fullfile(out,relative); if ~isfolder(fileparts(dst)), mkdir(fileparts(dst)); end
            encoded=uint16(round(variants(:,:,m)*65535)); imwrite(encoded,dst);
            reloaded=imread(dst);
            assert(isa(reloaded,'uint16') && isequal(encoded,reloaded),'cxr:RoundTrip','PNG round-trip mismatch.');
            err=max(abs(im2single(reloaded)-variants(:,:,m)),[],'all'); maxError=max(maxError,double(err));
            assert(err<=1/65535,'cxr:Quantization','PNG normalization error exceeded bound.');
            paths(i,m)=relative;
        end
        c=find(classes==T.Class(i));
        if T.Split(i)=="train" && examples(c)<1
            examples(c)=examples(c)+1;
            f=figure('Visible','off','Position',[100 100 1400 400]); cleanup=onCleanup(@() close(f));
            subplot(1,4,1); imshow(a); title('Original');
            for m=1:3, subplot(1,4,m+1); imshow(variants(:,:,m)); title(methods(m),'Interpreter','none'); end
            exportgraphics(f,fullfile(out,"example_"+classes(c)+".png")); clear cleanup;
        end
        if mod(k,250)==0, fprintf('V2 %d / %d | PNG round-trip verified\n',k,numel(valid)); end
    end
    T.BaselinePath=paths(:,1); T.ClahePath=paths(:,2); T.GaussianPath=paths(:,3);
    writetable(T,fullfile(out,'manifest_processed.csv'));
    G=array2table(geometry,'VariableNames',{'OriginalHeight','OriginalWidth','ResizedHeight','ResizedWidth', ...
        'TargetSize','PadTop','PadBottom','PadLeft','PadRight','PaddingFraction','Scale'});
    G=[T(valid,{'Path','Class','Split'}),G]; writetable(G,fullfile(out,'resize_padding.csv'));
    C=groupsummary(G,'Class','mean','PaddingFraction'); writetable(C,fullfile(out,'padding_by_class.csv'));
    writetable(T(T.OriginalSplit=="test",:),fullfile(out,'original_test_manifest_processed.csv'));
    dedup=readtable(fullfile(v11,'deduplicated_test_manifest.csv'),'TextType','string');
    [found,idx]=ismember(dedup.Path,T.Path);
    assert(all(found) && all(T.Split(idx)=="test"),'cxr:TestMismatch','Deduplicated test list mismatch.');
    writetable(T(idx,:),fullfile(out,'deduplicated_test_manifest_processed.csv'));
    result=struct('Accepted',numel(valid),'GeneratedPNGs',numel(valid)*3,'TargetSize',targetSize, ...
        'OriginalTest',height(test),'AdditionalDeduplicatedTest',height(dedup), ...
        'SplitPreserved',true,'SourcePixelHashesVerified',numel(valid), ...
        'AllPNGRoundTripsVerified',true,'MaxNormalizationError',maxError,'ModelTrained',false, ...
        'ReviewRequired',true,'Methods',methods);
    write(fullfile(out,'summary.json'),jsonencode(result,PrettyPrint=true));
    write(fullfile(out,'STATUS.txt'),'COMPLETED: preprocessing verified; review warnings remain; no model trained.');
    fprintf('V2 COMPLETED | %d sources | %d PNGs\nOutput: %s\n',numel(valid),numel(valid)*3,out);
catch err
    write(fullfile(out,'STATUS.txt'),"FAILED: "+string(err.identifier)+" "+string(err.message)); rethrow(err);
end
end
function p=canonical(p)
p=string(char(java.io.File(char(p)).getCanonicalPath()));
end
function write(path,value)
fid=fopen(path,'w','n','UTF-8'); assert(fid>0,'cxr:Write','Cannot write.');
cleanup=onCleanup(@() fclose(fid)); fprintf(fid,'%s\n',char(value));
end
