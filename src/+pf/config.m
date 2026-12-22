function c=config
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
c=jsondecode(fileread(fullfile(root,'config.json')));
local=fullfile(root,'config.local.json');
if isfile(local),L=jsondecode(fileread(local));for k=string(fieldnames(L))',c.(k)=L.(k);end,end
c.Root=root;c.SourceDir=fullfile(root,'src');
for key=["data_root","model_dir","output_root"]
 p=char(c.(key));assert(~isempty(p),'PneumoAI:Config','Set %s in config.json.',key);
 if ~isAbsolute(p),p=fullfile(root,p);end;c.(key)=p;
end
end
function yes=isAbsolute(p)
yes=startsWith(p,'/')||startsWith(p,'\')||~isempty(regexp(p,'^[A-Za-z]:','once'));
end
