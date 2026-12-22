function [mask,box,ok]=segment_learned_v6(g)
c=pf.config;folder=fullfile(c.Root,'results','segmentation');
p=jsondecode(fileread(fullfile(folder,'seg_params_v6.json')));gate=jsondecode(fileread(fullfile(folder,'mask_gate.json')));
assert(gate.Passed&&strcmpi(gate.ModelSHA256,p.ModelSHA256),'PneumoAI:Gate','Segmentation gate is not valid.');
assert(strcmpi(p3.file_hash(fullfile(folder,'seg_params_v6.json')),strtrim(fileread(fullfile(folder,'seg_params_v6.json.sha256')))));
persistent net modelHash
if isempty(net)||~strcmpi(modelHash,p.ModelSHA256)
 L=load(pf.model('SEG'),'bundle');net=L.bundle.Net;modelHash=p.ModelSHA256;
end
locks=jsondecode(fileread(fullfile(folder,'execution_code_lock.json')));fields=fieldnames(locks);
for i=1:numel(fields)
 item=locks.(fields{i});if ismember(string(item.File),["geometry_v6.m","postprocess_seg_v6.m"]),assert(strcmpi(p3.file_hash(fullfile(c.SourceDir,item.File)),item.SHA256));end
end
[x,~,meta]=geometry_v6(g,false(size(g,1),size(g,2)));prediction=predict(net,dlarray(x,'SSCB'));prediction=gather(extractdata(prediction));[mask,box,ok]=postprocess_seg_v6(prediction(:,:,2),meta);
end
