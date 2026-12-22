function approve_masks_v31(folder,annotator,reviewer)
error('PneumoAI:FrozenRelease','Historical entry point retained for method provenance. This final release does not start training or repeat held-out evaluation.');
% Call only after two people have completed manual reference review.
assert(strlength(string(annotator))>1 && strlength(string(reviewer))>1 && string(annotator)~=string(reviewer),'p31:Review','Two distinct reviewer names required.');
o=detectImportOptions(fullfile(folder,'mask_manifest.csv'),'TextType','string','Delimiter',','); T=readtable(fullfile(folder,'mask_manifest.csv'),o);
hashes=strings(height(T),1);
for i=1:height(T), hashes(i)=p3.file_hash(fullfile(folder,'masks',T.ID(i)+".png")); end
assert(~isfile(fullfile(folder,'reference_review.json')),'p31:Review','Review already exists; keep locked references.');
p3.put(fullfile(folder,'reference_review.json'),struct('Annotator',string(annotator),'Reviewer',string(reviewer),'MaskHashes',hashes,'StudentReferences',true));
end
