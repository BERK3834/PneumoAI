function annotate_masks_v31(folder)
error('PneumoAI:FrozenRelease','Historical entry point retained for method provenance. This final release does not start training or repeat held-out evaluation.');
% Run manually in MATLAB desktop, not -batch.
opts=detectImportOptions(fullfile(folder,'mask_manifest.csv'),'TextType','string','Delimiter',','); T=readtable(fullfile(folder,'mask_manifest.csv'),opts);
for i=1:height(T)
 path=fullfile(folder,'masks',T.ID(i)+".png"); if isfile(path), continue; end
 assert(p3.file_hash(T.Path(i))==T.SourceHash(i),'p31:Source','Source changed.');
 g=cxr.read_image(T.Path(i)); f=figure('Name',char(T.ID(i)+" | "+T.Role(i))); imshow(g);
 title('Iki akciger sinirini ayri ciz; her cokgeni cift tikla bitir.');
 a=drawpolygon; m=createMask(a); b=drawpolygon; m=m|createMask(b);
 answer=questdlg('Maskeyi kaydet?','Kontrol','Kaydet','Tekrar','Dur','Kaydet');
 if strcmp(answer,'Kaydet'), imwrite(uint8(m)*255,path); close(f);
 elseif strcmp(answer,'Tekrar'), close(f); error('p31:Retry','Restart to redraw this unsaved mask.');
 else, close(f); return; end
end
end
