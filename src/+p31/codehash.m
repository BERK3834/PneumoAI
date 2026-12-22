function h=codehash
root=fileparts(mfilename('fullpath')); names=["input.m","segment.m","features.m"];
h=strings(1,numel(names)); for i=1:numel(names), h(i)=p3.file_hash(fullfile(root,names(i))); end
h(end+1)=p3.file_hash(fullfile(fileparts(root),'+cxr','read_image.m'));
end
