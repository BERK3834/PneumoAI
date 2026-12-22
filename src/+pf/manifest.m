function T=manifest(split)
c=pf.config;T=readtable(fullfile(c.Root,'results','manifests','frozen_manifest.csv'),'TextType','string','Delimiter',',','NumHeaderLines',0,'VariableNamingRule','preserve');
if nargin>0,T=T(T.Split==string(split),:);end
T.Path=string(fullfile(c.data_root,T.Path));
end
