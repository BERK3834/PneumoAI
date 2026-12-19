function variants = preprocess(gray)
% Contrast and denoising operate on anatomy before zero padding.
assert(ismatrix(gray) && all(isfinite(gray(:))) && min(size(gray))>=2,'cxr:Input','Invalid or too-small grayscale input.');
gray = min(max(single(gray),0),1);
scale = 224/max(size(gray));
sz = max(1,round(size(gray)*scale));
a = imresize(gray,sz,'bilinear','Antialiasing',true);
tiles=min([8 8],max([2 2],floor(size(a)/2)));
b = adapthisteq(a,'NumTiles',tiles,'ClipLimit',0.01,'Distribution','uniform');
c = imgaussfilt(b,0.5,'Padding','replicate');
variants = zeros(224,224,3,'single');
row = floor((224-sz(1))/2)+1; col = floor((224-sz(2))/2)+1;
variants(row:row+sz(1)-1,col:col+sz(2)-1,1)=a;
variants(row:row+sz(1)-1,col:col+sz(2)-1,2)=b;
variants(row:row+sz(1)-1,col:col+sz(2)-1,3)=c;
variants=min(max(variants,0),1);
end
