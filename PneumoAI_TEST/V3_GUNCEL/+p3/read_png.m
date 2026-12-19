function x=read_png(path)
[a,map,alpha]=imread(path);
assert(isa(a,'uint16') && ismatrix(a) && isequal(size(a),[224 224]) && isempty(map) && isempty(alpha), ...
    'p3:Image','Expected a 224x224 grayscale uint16 V2 PNG: %s',path);
% Preserve bit depth, then map to pretrained network's [0,255] input scale.
x=repmat(im2single(a)*255,1,1,3);
end
