function [variants, info] = preprocess(gray,targetSize)
% Contrast and denoising operate on anatomy before zero padding.
if nargin<2, targetSize=224; end
validateattributes(targetSize,{'numeric'},{'scalar','integer','>=',16,'<=',2048});
assert(ismatrix(gray) && all(isfinite(gray(:))) && min(size(gray))>=2,'cxr:Input','Invalid or too-small grayscale input.');
gray = min(max(single(gray),0),1);
scale = targetSize/max(size(gray));
sz = max(1,round(size(gray)*scale));
assert(min(sz)>=4,'cxr:TooThinForCLAHE','Resized image is too thin for CLAHE; inspect aspect ratio or increase target size.');
a = imresize(gray,sz,'bilinear','Antialiasing',true);
tiles=min([8 8],max([2 2],floor(size(a)/2)));
b = adapthisteq(a,'NumTiles',tiles,'ClipLimit',0.01,'Distribution','uniform');
c = imgaussfilt(b,0.5,'Padding','replicate');
variants = zeros(targetSize,targetSize,3,'single');
row = floor((targetSize-sz(1))/2)+1; col = floor((targetSize-sz(2))/2)+1;
variants(row:row+sz(1)-1,col:col+sz(2)-1,1)=a;
variants(row:row+sz(1)-1,col:col+sz(2)-1,2)=b;
variants(row:row+sz(1)-1,col:col+sz(2)-1,3)=c;
variants=min(max(variants,0),1);
info=struct('OriginalHeight',size(gray,1),'OriginalWidth',size(gray,2), ...
    'ResizedHeight',sz(1),'ResizedWidth',sz(2),'TargetSize',targetSize, ...
    'Top',row-1,'Bottom',targetSize-sz(1)-row+1, ...
    'Left',col-1,'Right',targetSize-sz(2)-col+1, ...
    'PaddingFraction',1-prod(sz)/targetSize^2,'Scale',scale);
end
