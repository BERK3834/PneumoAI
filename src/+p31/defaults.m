function c=defaults
f=pf.config;c=struct('Version','3.1','Classes',["Normal","Bacterial","Viral"],'V2',fullfile(f.Root,'results','manifests'),'V21',fullfile(f.Root,'results','manifests'),'Raw',f.data_root,'Masks','','Seed',42,'Batch',16,'Epochs',10);
end
