function result=run_v21(datasetRoot,v1Output,v11Output,v2Output,outputDir,configurationPath)
% V2.1: complete candidate audit using frozen V2 data; never train or exclude.
if nargin<6, configurationPath=fullfile(fileparts(mfilename('fullpath')),'configuration.json'); end
root=canon(datasetRoot); v1=canon(v1Output); v11=canon(v11Output);
v2=canon(v2Output); out=canon(outputDir);
for source=[root,v1,v11,v2,string(fileparts(mfilename('fullpath')))]
    assert(isfolder(source),'cxr:Input','Input folder missing: %s',source);
    assert(~strcmpi(out,source) && ~startsWith(lower(out),lower(source)+filesep) && ...
        ~startsWith(lower(source),lower(out)+filesep),'cxr:UnsafeOutput','Output must be separate from inputs/code.');
end
assert(~isfolder(out) && ~isfile(out),'cxr:Exists','Choose a NEW output folder.');
for source=[v1,v11,v2]
    assert(startsWith(strtrim(string(fileread(fullfile(source,'STATUS.txt')))),"COMPLETED"), ...
        'cxr:Incomplete','Input is incomplete: %s',source);
end
sourceConfig=jsondecode(fileread(fullfile(v1,'config.json')));
cfg=cxr.review_config(configurationPath,sourceConfig.NearDuplicateThreshold);
T=manifest(fullfile(v1,'manifest.csv'));
U=manifest(fullfile(v2,'manifest_processed.csv'));
F=manifest(fullfile(v2,'manifest_input.csv'));
keys={'Path','Class','OriginalSplit','Split','Group','PixelHash','Status','DHash'};
assert(isequaln(T(:,keys),U(:,keys)) && isequaln(T(:,keys),F(:,keys)), ...
    'cxr:AuditMismatch','V1/V2 frozen identity or split differs.');
Q=readtable(fullfile(v11,'image_quality.csv'),'TextType','string');
assert(isequaln(T(:,{'Path','Class','Split','Status'}),Q(:,{'Path','Class','Split','Status'})), ...
    'cxr:AuditMismatch','V1.1 row identity differs.');
valid=find(T.Status=="ok");
assert(~isempty(valid) && all(ismember(T.Split(valid),["train","validation","test"])), ...
    'cxr:Split','Invalid accepted split.');
assert(all(T.Split(T.OriginalSplit=="test")=="test") && all(T.Status(T.OriginalSplit=="test")=="ok"), ...
    'cxr:Test','Original test changed.');
for pair=[1 2;1 3;2 3]'
    sp=["train","validation","test"];
    a=T(T.Status=="ok" & T.Split==sp(pair(1)),:); b=T(T.Status=="ok" & T.Split==sp(pair(2)),:);
    assert(isempty(intersect(a.Group,b.Group)) && isempty(intersect(a.PixelHash,b.PixelHash)), ...
        'cxr:Overlap','Accepted split overlap.');
end
test=T(T.OriginalSplit=="test",:); [~,first]=unique(test.PixelHash,'stable'); dedup=test(sort(first),:);
% Legacy V1.1 CSV exports inferred numeric dHash and lost precision. Identity
% uses SHA-256, not that damaged optional field. V1/V2 dHash stays strict above.
identityKeys=setdiff(keys,{'DHash'},'stable');
compareTest(test,fullfile(v11,'original_test_manifest.csv'),identityKeys);
compareTest(test,fullfile(v2,'original_test_manifest_processed.csv'),keys);
compareTest(dedup,fullfile(v11,'deduplicated_test_manifest.csv'),identityKeys);
compareTest(dedup,fullfile(v2,'deduplicated_test_manifest_processed.csv'),keys);
% No PNG rewrite: verify referenced file presence, not a new pixel round-trip.
for col=["BaselinePath","ClahePath","GaussianPath"]
    for i=valid'
        p=canon(fullfile(v2,U.(col)(i)));
        assert(startsWith(lower(p),lower(v2)+filesep) && isfile(p), ...
            'cxr:MissingPNG','Missing/unsafe V2 PNG: %s',p);
    end
end
disk=cxr.check_disk(out,0,224);
mkdir(out); put(fullfile(out,'STATUS.txt'),'RUNNING');
try
    cfg.SourceCoverage=sourceConfig.NearDuplicateThreshold;
    cfg.DatasetRoot=root; cfg.V1Output=v1; cfg.V11Output=v11; cfg.V2Output=v2;
    cfg.ScoreInterpolation='bilinear antialias to 224x224; no registration';
    put(fullfile(out,'configuration.json'),jsonencode(cfg,PrettyPrint=true));
    put(fullfile(out,'disk_preflight.json'),jsonencode(disk,PrettyPrint=true));
    writetable(test,fullfile(out,'original_test_manifest.csv'));
    writetable(dedup,fullfile(out,'deduplicated_test_manifest.csv'));
    P=false(height(T),64); D=false(height(T),64);
    for k=1:numel(valid)
        i=valid(k); a=readVerified(i); h=cxr.image_hashes(a); P(i,:)=h.P; D(i,:)=h.D;
        assert(string(char('0'+h.D))==T.DHash(i),'cxr:HashMismatch','dHash differs from frozen V1.');
        if mod(k,500)==0, fprintf('V2.1 source audit %d / %d\n',k,numel(valid)); end
    end
    % Rebuild the shortlist from verified current pixels. DHashMax now works.
    rowA=zeros(0,1); rowB=zeros(0,1); dh=zeros(0,1); ph=zeros(0,1); coarse=0; exact=0;
    for k=1:numel(valid)-1
        i=valid(k); rest=valid(k+1:end); distances=sum(D(rest,:)~=D(i,:),2);
        candidates=rest(distances<=cfg.DHashMax); coarse=coarse+numel(candidates);
        same=T.PixelHash(candidates)==T.PixelHash(i); exact=exact+sum(same);
        candidates=candidates(~same); pd=sum(P(candidates,:)~=P(i,:),2);
        candidates=candidates(pd<=cfg.PHashMax); pd=pd(pd<=cfg.PHashMax);
        rowA=[rowA;repmat(i,numel(candidates),1)]; rowB=[rowB;candidates]; %#ok<AGROW>
        dh=[dh;sum(D(candidates,:)~=D(i,:),2)]; ph=[ph;pd]; %#ok<AGROW>
    end
    R=table(rowA,rowB,dh,ph,'VariableNames',{'RowA','RowB','DHashDistance','PHashDistance'});
    R.PathA=T.Path(rowA); R.PathB=T.Path(rowB);
    R.ClassA=T.Class(rowA); R.ClassB=T.Class(rowB);
    R.SplitA=T.Split(rowA); R.SplitB=T.Split(rowB); R.CrossSplit=R.SplitA~=R.SplitB;
    R.SSIM=nan(height(R),1); R.NCC=nan(height(R),1); R.NCCDefined=false(height(R),1);
    cache=cell(128,1); cacheIds=zeros(128,1); next=1;
    for j=1:height(R)
        a=thumbnail(rowA(j)); b=thumbnail(rowB(j)); scores=cxr.similarity(a,b);
        R.SSIM(j)=scores.SSIM; R.NCC(j)=scores.NCC; R.NCCDefined(j)=scores.NCCDefined;
        if mod(j,100)==0, fprintf('V2.1 detailed pairs %d / %d\n',j,height(R)); end
    end
    R.HighSimilarity=R.SSIM>=cfg.SSIMMinimum & R.NCC>=cfg.NCCMinimum;
    R.ManualReviewRequired=R.HighSimilarity | ~R.NCCDefined;
    R.HumanReviewed=false(height(R),1);
    writetable(R,fullfile(out,'detailed_pair_review.csv'));
    writetable(R(R.ManualReviewRequired,:),fullfile(out,'manual_review_candidates.csv'));
    % Top scores are inspection examples only, not confirmed duplicates.
    [~,order]=sort(R.SSIM,'descend'); count=min(10,numel(order));
    preview=R(order(1:count),:); preview.PreviewFile=strings(count,1);
    for k=1:count
        j=order(k); preview.PreviewFile(k)=sprintf('pair_%02d.png',k);
        imwrite([thumbnail(rowA(j)),zeros(224,4,'single'),thumbnail(rowB(j))], ...
            fullfile(out,preview.PreviewFile(k)));
    end
    writetable(preview,fullfile(out,'preview_index.csv'));
    environment=cxr.environment_info;
    put(fullfile(out,'environment.json'),jsonencode(environment,PrettyPrint=true));
    qualityCount=NaN;
    if ismember('QualityReviewRequired',Q.Properties.VariableNames), qualityCount=sum(Q.QualityReviewRequired); end
    result=struct('Version','2.1','RawRows',height(T),'Accepted',numel(valid), ...
        'SourcePixelHashesVerified',numel(valid),'ExistingPNGPathsChecked',3*numel(valid), ...
        'PNGPixelsRevalidated',false,'GeneratedPNGs',0,'OriginalTest',height(test), ...
        'AdditionalDeduplicatedTest',height(dedup),'SplitPreserved',true, ...
        'DHashCandidates',coarse,'ExactPairsExcludedFromNearScoring',exact, ...
        'PHashShortlisted',height(R),'DetailedPairsEvaluated',height(R), ...
        'DetailedEvaluationCapped',false,'HighSimilarityPairs',sum(R.HighSimilarity), ...
        'HighSimilarityCrossSplitPairs',sum(R.HighSimilarity & R.CrossSplit), ...
        'UndefinedNCCPairs',sum(~R.NCCDefined),'QualityReviewFlags',qualityCount, ...
        'AutomaticExclusions',0,'HumanPairsReviewed',0,'ReviewRequired',true,'ModelTrained',false);
    put(fullfile(out,'summary.json'),jsonencode(result,PrettyPrint=true));
    htmlReport(out,result,preview);
    put(fullfile(out,'STATUS.txt'),'COMPLETED: V2.1 automatic audit; human review remains; no training.');
    fprintf('V2.1 COMPLETED | %d sources verified | %d detailed pairs | %d review candidates\nOutput: %s\n', ...
        numel(valid),height(R),sum(R.ManualReviewRequired),out);
catch err
    put(fullfile(out,'STATUS.txt'),"FAILED: "+string(err.identifier)+" "+string(err.message)); rethrow(err);
end
    function a=readVerified(i)
        src=canon(fullfile(root,T.Path(i)));
        assert(startsWith(lower(src),lower(root)+filesep),'cxr:Path','Source escapes dataset.');
        [a,rgb]=cxr.read_image(src);
        assert(cxr.hash_pixels(rgb)==T.PixelHash(i),'cxr:SourceChanged','Source changed: %s',T.Path(i));
    end
    function a=thumbnail(i)
        hit=find(cacheIds==i,1);
        if isempty(hit)
            a=imresize(readVerified(i),[224 224],'bilinear','Antialiasing',true);
            cache{next}=a; cacheIds(next)=i; next=mod(next,128)+1;
        else
            a=cache{hit};
        end
    end
end
function T=manifest(path)
options=detectImportOptions(path,'TextType','string');
options=setvartype(options,{'Path','OriginalSplit','Class','Group','PixelHash','Status','DHash','Split'},'string');
T=readtable(path,options);
end
function compareTest(expected,path,keys)
actual=manifest(path);
assert(isequaln(expected(:,keys),actual(:,keys)),'cxr:TestMismatch','Frozen test differs: %s',path);
end
function p=canon(p)
p=string(char(java.io.File(char(p)).getCanonicalPath()));
end
function put(path,value)
fid=fopen(path,'w','n','UTF-8'); assert(fid>0,'cxr:Write','Cannot write file.');
clean=onCleanup(@() fclose(fid)); fprintf(fid,'%s\n',char(value));
end
function htmlReport(out,s,P)
h="<!doctype html><html lang='tr'><meta charset='UTF-8'><title>PneumoAI V2.1</title>"+ ...
    "<style>body{font:18px system-ui;max-width:1000px;margin:40px auto;background:#f4f7fa;color:#172c3c}pre{background:white;padding:24px}img{max-width:100%}section{margin:30px 0}</style>"+ ...
    "<h1>PneumoAI V2.1 kontrol raporu</h1><p>Otomatik denetim tamamlandı. Model eğitilmedi. "+ ...
    "Görüntüler ve bölünmeler değiştirilmedi; aday çiftler doğrulanmış kopya değildir.</p><pre>"+ ...
    string(jsonencode(s,PrettyPrint=true))+"</pre><h2>En yüksek SSIM skoruna sahip örnek çiftler</h2>"+ ...
    "<p>Görüntüler karşılaştırma için 224 kareye ölçeklendi; bu görünüm V2 eğitim ön işlemesi değildir. "+ ...
    "SSIM/NCC eşikleri keşifseldir. Sıfır aday, kopya bulunmadığını kanıtlamaz. Hasta kimliği doğrulanmadı.</p>";
for k=1:height(P)
    h=h+"<section><p>Satır "+P.RowA(k)+" / "+P.RowB(k)+" — SSIM "+round(P.SSIM(k),4)+ ...
        " — NCC "+round(P.NCC(k),4)+"</p><img src='"+P.PreviewFile(k)+"' alt='İnceleme çifti'></section>";
end
h=h+"<p>Ayrıntılar: detailed_pair_review.csv, preview_index.csv, environment.json. "+ ...
    "İnsan incelemesi yapılmadı; kalite bayrakları ve veri kaynağı sınırlamaları sürüyor.</p></html>";
put(fullfile(out,'V21_GORSEL_RAPOR.html'),h);
end
