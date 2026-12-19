function result = pipeline(dataDir,outputDir,doPreprocess)
% Audit source files without moving/deleting them. No model training here.
assert(exist('adapthisteq','file')==2,'cxr:Toolbox','Image Processing Toolbox is required.');
dataDir=canonical(dataDir); outputDir=canonical(outputDir);
assert(isfolder(dataDir),'cxr:MissingData','Dataset directory does not exist: %s',dataDir);
assert(~strcmpi(dataDir,outputDir) && ~startsWith(lower(outputDir),lower(dataDir)+filesep) ...
    && ~startsWith(lower(dataDir),lower(outputDir)+filesep),'cxr:UnsafeOutput','Dataset and output must be separate directories.');
assert(~isfolder(outputDir) && ~isfile(outputDir),'cxr:Exists','Output already exists. Choose a NEW directory.');
root=findRoot(dataDir);
mkdir(outputDir);
settings=struct('Seed',42,'ValidationTarget',0.2,'ImageSize',[224 224], ...
    'Resize','bilinear_antialias','Pad','center_zero','Intensity','im2single fixed bit-depth scaling [0,1]', ...
    'CLAHEClipLimit',0.01,'CLAHETiles',[8 8],'GaussianSigma',0.5, ...
    'Storage','uint16 PNG; reload with im2single','PreprocessEnabled',doPreprocess, ...
    'OriginalValPolicy','pool with original train, then grouped validation', ...
    'NearDuplicateThreshold',5,'NearDuplicateMethod','64-bit dHash review only');
writeText(fullfile(outputDir,'config.json'),jsonencode(settings,PrettyPrint=true));
statusFile=fullfile(outputDir,'STATUS.txt');
writeText(statusFile,'RUNNING: incomplete until COMPLETED appears.');
try
    result=execute(root,outputDir,doPreprocess);
    writeText(statusFile,'COMPLETED: audit / preprocessing completed; no model trained.');
catch err
    writeText(statusFile,"FAILED: "+string(err.identifier)+newline+string(err.message));
    rethrow(err);
end
end

function result=execute(root,out,doPreprocess)
classes=["Normal","Bacterial","Viral"];
splits=["train","val","test"];
paths=strings(0,1); orig=strings(0,1); labels=strings(0,1); groups=strings(0,1);
for sp=splits
    for folder=["NORMAL","PNEUMONIA"]
        list=dir(fullfile(root,sp,folder,'**','*')); list=list(~[list.isdir]);
        for k=1:numel(list)
            [~,~,ext]=fileparts(list(k).name);
            if ~ismember(lower(string(ext)),[".jpg",".jpeg",".png"]), continue; end
            full=string(fullfile(list(k).folder,list(k).name));
            [lab,gr]=cxr.label(folder,list(k).name);
            paths(end+1,1)=extractAfter(full,strlength(root)+1); %#ok<AGROW>
            orig(end+1,1)=sp; labels(end+1,1)=lab; groups(end+1,1)=gr; %#ok<AGROW>
        end
    end
end
assert(~isempty(paths),'cxr:NoImages','No supported images found. Extract the ZIP first.');
[paths,order]=sort(paths); orig=orig(order); labels=labels(order); groups=groups(order);
n=numel(paths); hashes=strings(n,1); status=repmat("ok",n,1); note=strings(n,1);
width=zeros(n,1); height=zeros(n,1); quality=strings(n,1); nearHash=strings(n,1);
for i=1:n
    if labels(i)=="", status(i)="unknown_label_or_id"; continue; end
    try
        [a,rgb]=cxr.read_image(fullfile(root,paths(i)));
        height(i)=size(a,1); width(i)=size(a,2); hashes(i)=cxr.hash_pixels(rgb);
        small=imresize(a,[8 9]); bits=small(:,2:end)>small(:,1:end-1);
        nearHash(i)=string(char('0'+reshape(bits,1,[])));
        if max(a(:))-min(a(:))<0.01, quality(i)="low_dynamic_range"; end
    catch err
        status(i)="unreadable_or_unsupported"; note(i)=string(err.message);
    end
    if mod(i,250)==0, fprintf('Audit %d / %d\n',i,n); end
end
T=table(paths,orig,labels,groups,hashes,status,note,height,width,quality,nearHash, ...
    'VariableNames',{'Path','OriginalSplit','Class','Group','PixelHash','Status','Note','Height','Width','QualityFlag','DHash'});
T.Split=repmat("excluded",n,1);
T.FilenameGroup=T.Group;
dupA=zeros(0,1); dupB=zeros(0,1); dupConflict=false(0,1);
for h=unique(T.PixelHash(T.Status=="ok"))'
    idx=find(T.PixelHash==h);
    if numel(idx)<2, continue; end
    conflict=numel(unique(T.Class(idx)))>1;
    for j=2:numel(idx)
        dupA(end+1,1)=idx(1); dupB(end+1,1)=idx(j); dupConflict(end+1,1)=conflict; %#ok<AGROW>
    end
    if conflict
        T.Status(idx)="label_conflict";
    elseif any(T.OriginalSplit(idx)=="test")
        T.Status(idx(T.OriginalSplit(idx)~="test"))="duplicate_of_test";
        T.Note(idx(T.OriginalSplit(idx)=="test"))="test duplicate retained and reported";
    else
        T.Status(idx(2:end))="duplicate_development";
    end
end
% Exact duplicate links connect filename groups before partitioning.
% This also protects other images belonging to a duplicate-linked group.
known=find(T.Group~=""); [names,~,node]=unique(T.Group(known));
nodeOf=zeros(n,1); nodeOf(known)=node;
links=~dupConflict;
G=graph(nodeOf(dupA(links)),nodeOf(dupB(links)),[],numel(names));
components=conncomp(G);
for component=unique(components)
    nodes=find(components==component);
    members=known(ismember(node,nodes));
    T.Group(members)=names(nodes(1));
end
testGroups=unique(T.Group(T.OriginalSplit=="test" & T.Group~=""));
overlap=T.Status=="ok" & T.OriginalSplit~="test" & ismember(T.Group,testGroups);
T.Status(overlap)="filename_group_overlaps_test";
T.Split(T.Status=="ok" & T.OriginalSplit=="test")="test";
writetable(table(dupA,dupB,dupConflict,'VariableNames',{'RowA','RowB','LabelConflict'}),fullfile(out,'duplicates.csv'));
% Fail on damaged/unknown/conflicting test cases rather than silently changing test membership.
writetable(T,fullfile(out,'manifest.csv'));
assert(~any(T.OriginalSplit=="test" & T.Status~="ok"),'cxr:TestReview', ...
    'Test has unknown, damaged or label-conflicting images. Inspect manifest.csv; test was not silently reduced.');
dev=find(T.Status=="ok" & T.OriginalSplit~="test");
[g,~,gi]=unique(T.Group(dev)); counts=zeros(numel(g),3);
for c=1:3
    counts(:,c)=accumarray(gi,double(T.Class(dev)==classes(c)),[numel(g),1]);
end
assert(all(sum(counts>0,1)>=2),'cxr:TooSmall','Each class needs at least two development filename groups after audit.');
old=rng; cleanup=onCleanup(@() rng(old)); rng(42,'twister');
target=0.2*sum(counts,1); best=inf; chosen=[];
nv=max(1,min(numel(g)-1,round(0.2*numel(g))));
for trial=1:1000
    perm=randperm(numel(g)); selected=perm(1:nv); v=sum(counts(selected,:),1);
    if any(v==0) || any(v==sum(counts,1)), continue; end
    score=sum(((v-target)./max(target,1)).^2);
    if score<best, best=score; chosen=selected; end
end
assert(~isempty(chosen),'cxr:Split','Cannot construct three-class grouped validation split.');
T.Split(dev)="train"; T.Split(dev(ismember(gi,chosen)))="validation";
for c=classes
    assert(any(T.Split=="test" & T.Class==c),'cxr:MissingTestClass','Test must contain all three classes.');
end
writetable(T,fullfile(out,'manifest.csv'));
writetable(T(T.Status~="ok",:),fullfile(out,'excluded.csv'));
% dHash is only a review heuristic: never automatically remove its matches.
valid=find(T.Status=="ok"); aa=zeros(0,1); bb=zeros(0,1); dd=zeros(0,1);
B=char(T.DHash(valid));
for x=1:numel(valid)-1
    dist=sum(B(x+1:end,:)~=B(x,:),2);
    hits=find(dist<=5);
    aa=[aa;repmat(valid(x),numel(hits),1)]; bb=[bb;valid(x+hits)]; dd=[dd;dist(hits)]; %#ok<AGROW>
end
cross=T.Split(aa)~=T.Split(bb);
% Keep the coarse screening evidence, but distinguish confirmed exact matches.
exact=T.PixelHash(aa)==T.PixelHash(bb);
writetable(table(aa,bb,dd,cross,exact,'VariableNames',{'RowA','RowB','HammingDistance','CrossSplit','ExactPixelMatch'}),fullfile(out,'near_duplicate_candidates.csv'));
result=struct('DatasetRoot',root,'OutputDir',out,'Seed',42,'ValidationTarget',0.2, ...
    'RawImages',n,'Accepted',sum(T.Status=="ok"),'Excluded',sum(T.Status~="ok"), ...
    'NearDuplicateCandidates',numel(aa),'CrossSplitCandidates',sum(cross),'ModelTrained',false);
result.UnverifiedNearPairs=sum(~exact);
result.ExactPairsInNearScreen=sum(exact);
result.NearScreenMeaning="Coarse dHash candidate PAIRS, not confirmed duplicate images; no automatic exclusions";
result.GroupPolicy="Conservative shared filename number; not verified patient identity";
result.FilenameGroupExclusions=sum(T.Status=="filename_group_overlaps_test");
result.TestRowsWithDuplicateNote=sum(T.OriginalSplit=="test" & T.Note~="");
result.Classes=classes; result.Counts=zeros(3,3);
for s=1:3
    fs=["train","validation","test"];
    for c=1:3, result.Counts(s,c)=sum(T.Split==fs(s) & T.Class==classes(c)); end
end
result.CountRows=["train","validation","test"];
result.ActualValidationFraction=sum(T.Split=="validation")/numel(dev);
result.ReviewRequired=result.Excluded>0 || result.CrossSplitCandidates>0 || any(T.QualityFlag~="") || any(T.Note~="");
writeText(fullfile(out,'summary.json'),jsonencode(result,PrettyPrint=true));
f=figure('Visible','off'); chartCleanup=onCleanup(@() close(f));
bar(result.Counts); legend(classes,'Location','best'); xticklabels({'train','validation','test'});
ylabel('Image count'); title('Three-class split (no training results)');
exportgraphics(f,fullfile(out,'class_distribution.png')); clear chartCleanup;
if doPreprocess
    methods=["baseline","clahe","clahe_gaussian"];
    outputPaths=strings(n,3); exampleCount=zeros(1,3);
    for i=valid'
        [a,rgb]=cxr.read_image(fullfile(root,T.Path(i)));
        assert(cxr.hash_pixels(rgb)==T.PixelHash(i),'cxr:SourceChanged','Source changed after audit: %s',T.Path(i));
        variants=cxr.preprocess(a);
        for m=1:3
            relative=fullfile('images',methods(m),T.Split(i),T.Class(i),sprintf('%06d.png',i));
            dst=fullfile(out,relative); if ~isfolder(fileparts(dst)), mkdir(fileparts(dst)); end
            imwrite(uint16(round(variants(:,:,m)*65535)),dst);
            outputPaths(i,m)=relative;
        end
        c=find(classes==T.Class(i));
        % Showcase train only: do not select models from displayed test images.
        if T.Split(i)=="train" && exampleCount(c)<2
            exampleCount(c)=exampleCount(c)+1;
            f=figure('Visible','off','Position',[100 100 1200 350]); fc=onCleanup(@() close(f));
            subplot(1,4,1); imshow(a); title('Original');
            for m=1:3, subplot(1,4,m+1); imshow(variants(:,:,m)); title(methods(m),'Interpreter','none'); end
            exportgraphics(f,fullfile(out,sprintf('example_%s_%d.png',classes(c),exampleCount(c)))); clear fc;
        end
        if mod(i,250)==0, fprintf('Preprocess row %d / %d\n',i,n); end
    end
    T.BaselinePath=outputPaths(:,1); T.ClahePath=outputPaths(:,2); T.GaussianPath=outputPaths(:,3);
    writetable(T,fullfile(out,'manifest_processed.csv'));
end
writeText(fullfile(out,'RUN_REPORT_TR.md'),sprintf([ ...
    '# Gerçek çalıştırma raporu\n\nKaynak: %s\n\nGörüntü: %d; kabul: %d; dışlanan: %d.\n' ...
    'Doğrulama hedefi %%20, gerçekleşen oran: %.2f%%.\n' ...
    'Gruplar dosya adından türetilmiştir; doğrulanmış hasta kimliği değildir.\n' ...
    'Yakın kopya adayları: %d; bölünmeler arası: %d. Bunlar insan incelemesi gerektirir.\n' ...
    'İnceleme gerekli: %d. STATUS COMPLETED yalnız işlem tamamlandı demektir.\n' ...
    'Model eğitilmedi; doğruluk, F1 veya tanı sonucu üretilmedi.\n' ...
    'Sınıf ve split sayıları summary.json içinde, tekil kayıtlar manifest.csv içindedir.\n'], ...
    root,n,result.Accepted,result.Excluded,100*result.ActualValidationFraction,numel(aa),sum(cross),result.ReviewRequired));
fprintf('COMPLETED | Normal / Bacterial / Viral | %d images accepted\nOutput: %s\n',result.Accepted,out);
end

function root=findRoot(dataDir)
if isRoot(dataDir), root=dataDir; return; end
% A terminal directory name passed to dir lists its CONTENTS, not the
% directory entry. Enumerate entries with * and filter directory names.
d=dir(fullfile(dataDir,'**','*')); candidates=strings(0,1);
for k=1:numel(d)
    if d(k).isdir && strcmp(d(k).name,'train') && isRoot(string(d(k).folder))
        candidates(end+1)=string(d(k).folder); %#ok<AGROW>
    end
end
candidates=unique(candidates);
assert(isscalar(candidates),'cxr:Root','Expected ONE chest_xray root with train/test and NORMAL/PNEUMONIA. If multiple copies exist, pass the intended root directly to run_project. Found: %d',numel(candidates));
root=candidates(1);
end
function yes=isRoot(p)
yes=isfolder(fullfile(p,'train','NORMAL')) && isfolder(fullfile(p,'train','PNEUMONIA')) ...
    && isfolder(fullfile(p,'test','NORMAL')) && isfolder(fullfile(p,'test','PNEUMONIA'));
end
function p=canonical(p)
p=string(char(java.io.File(char(p)).getCanonicalPath()));
end
function writeText(p,s)
fid=fopen(p,'w','n','UTF-8'); assert(fid~=-1,'cxr:Write','Cannot write %s',p);
c=onCleanup(@() fclose(fid)); fprintf(fid,'%s\n',char(s));
end
