function b=load_model(path)
c=pf.config;M=jsondecode(fileread(fullfile(c.Root,'models','manifest.json')));hash=p3.file_hash(path);
if strcmpi(hash,M.E.SHA256),key="E";elseif strcmpi(hash,M.D.SHA256),key="D";else,error('p4:Model','Only the recorded D or E model is supported.');end
s=load(path,'bundle');assert(isfield(s,'bundle'),'p4:Model','Model bundle missing.');b=s.bundle;
assert(isfield(b,'Net')&&isa(b.Net,'dlnetwork')&&string(b.Mode)=="full",'p4:Model','A completed model is required.');
assert(isequal(string(b.Classes),["Normal","Bacterial","Viral"]),'p4:Classes','Class order mismatch.');
if key=="D"
 assert(string(b.Method)=="baseline"&&isequal(b.CodeHash,p31.codehash),'p4:Hash','D preprocessing differs from its training contract.');
else
 assert(string(b.Method)=="learned_roi"&&strcmpi(b.SegmentationModelSHA256,M.SEG.SHA256),'p4:Hash','E segmentation identity mismatch.');
 for name=["roi_input_v6","roi_features_v6","geometry_v6","postprocess_seg_v6"]
  assert(p3.file_hash(fullfile(c.SourceDir,name+".m"))==string(b.CodeLock.(name+"_m")),'p4:Hash','Locked E preprocessing changed.');
 end
end
b.ModelKey=key;b.ModelSHA256=hash;b.SegmentationModelSHA256=string(M.SEG.SHA256);
end
