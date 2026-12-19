function [gray, rgb] = read_image(path)
% Hash canonical decoded pixels, preserving bit depth (8/16-bit accepted).
info = imfinfo(path);
assert(isscalar(info),'cxr:MultiFrame','Multi-frame image is not supported.');
[a,map,alpha] = imread(path);
assert(isempty(alpha),'cxr:Alpha','Alpha-channel images require manual review.');
assert(isempty(map),'cxr:Indexed','Indexed images require manual review.');
assert(isa(a,'uint8') || isa(a,'uint16'),'cxr:Type','Only uint8/uint16 images are supported.');
assert(size(a,1)>1 && size(a,2)>1,'cxr:Size','Image is too small.');
if ismatrix(a)
    rgb = repmat(a,1,1,3);
elseif ndims(a)==3 && size(a,3)==3
    rgb = a;
else
    error('cxr:Channels','Expected grayscale or RGB image.');
end
gray = im2single(rgb2gray(rgb));
end
