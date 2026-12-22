function path=model(key)
c=pf.config;M=jsondecode(fileread(fullfile(c.Root,'models','manifest.json')));
assert(isfield(M,key),'PneumoAI:Model','Unknown model key.');entry=M.(key);path=fullfile(c.model_dir,entry.File);
assert(isfile(path),'PneumoAI:MissingModel','Missing %s. Download the GitHub Release asset and set model_dir in config.json.',entry.File);
assert(strcmpi(p3.file_hash(path),entry.SHA256),'PneumoAI:ModelHash','Model hash mismatch: %s',entry.File);
end
