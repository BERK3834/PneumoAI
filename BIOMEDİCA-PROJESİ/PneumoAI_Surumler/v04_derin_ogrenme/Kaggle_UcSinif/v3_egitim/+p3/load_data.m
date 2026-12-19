function d=load_data(v2,v21)
v2=p3.canon(v2); v21=p3.canon(v21);
for p=[v2,v21]
    assert(isfolder(p) && startsWith(strtrim(string(fileread(fullfile(p,'STATUS.txt')))),"COMPLETED"), ...
        'p3:Incomplete','Completed V2/V2.1 folders required.');
end
T=readManifest(fullfile(v2,'manifest_processed.csv'));
F=readManifest(fullfile(v2,'manifest_input.csv'));
keys={'Path','Class','OriginalSplit','Split','Group','PixelHash','Status','DHash'};
assert(isequaln(T(:,keys),F(:,keys)),'p3:Manifest','V2 identity differs from frozen input.');
accepted=T.Status=="ok"; A=T(accepted,:); classes=["Normal","Bacterial","Viral"];
assert(~isempty(A) && all(ismember(A.Class,classes)) && all(ismember(A.Split,["train","validation","test"])), ...
    'p3:Class','Invalid accepted class or split.');
assert(numel(unique(A.Path))==height(A),'p3:Manifest','Repeated manifest path.');
assert(all(T.Status(T.OriginalSplit=="test")=="ok") && all(T.Split(T.OriginalSplit=="test")=="test"), ...
    'p3:Test','Original test must remain accepted.');
test=T(T.OriginalSplit=="test",:); [~,first]=unique(test.PixelHash,'stable'); dedup=test(sort(first),:);
expected={test,dedup}; files=["original_test_manifest.csv","deduplicated_test_manifest.csv"];
for k=1:2
    R=readManifest(fullfile(v21,files(k))); E=expected{k};
    assert(isequaln(R(:,keys),E(:,keys)),'p3:Test','V2.1 test identity mismatch.');
end
s=jsondecode(fileread(fullfile(v21,'summary.json')));
assert(s.Accepted==height(A) && s.SourcePixelHashesVerified==height(A) && s.SplitPreserved && ~s.ModelTrained, ...
    'p3:Audit','V2.1 summary mismatch.');
for pair=[1 2;1 3;2 3]'
    splits=["train","validation","test"]; a=A(A.Split==splits(pair(1)),:); b=A(A.Split==splits(pair(2)),:);
    assert(isempty(intersect(a.Group,b.Group)) && isempty(intersect(a.PixelHash,b.PixelHash)), ...
        'p3:Leakage','Accepted split group or exact hash overlap.');
end
columns=["BaselinePath","ClahePath","GaussianPath"];
paths=strings(height(A),3);
for m=1:3
    for i=1:height(A)
        p=p3.canon(fullfile(v2,A.(columns(m))(i)));
        assert(startsWith(lower(p),lower(v2)+filesep) && isfile(p),'p3:MissingImage','Missing/unsafe PNG path.');
        paths(i,m)=p;
    end
    assert(numel(unique(paths(:,m)))==height(A),'p3:Manifest','Repeated processed image path.');
end
counts=zeros(3,3); splits=["train","validation","test"];
for i=1:3
    for j=1:3, counts(i,j)=sum(A.Split==splits(i) & A.Class==classes(j)); end
end
assert(all(counts>0,'all'),'p3:Class','Each split must contain all three classes.');
d=struct('V2Root',v2,'V21Root',v21,'Table',A,'Paths',paths,'Classes',classes, ...
    'Counts',counts,'DedupTestPaths',dedup.Path, ...
    'ManifestSHA256',p3.file_hash(fullfile(v2,'manifest_processed.csv')), ...
    'V21SummarySHA256',p3.file_hash(fullfile(v21,'summary.json')));
end
function T=readManifest(path)
opts=detectImportOptions(path,'TextType','string','Delimiter',',','Encoding','UTF-8');
opts=setvartype(opts,{'Path','Class','OriginalSplit','Split','Group','PixelHash','Status','DHash'},'string');
T=readtable(path,opts);
end
