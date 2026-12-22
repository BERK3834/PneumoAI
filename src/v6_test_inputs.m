function [x,a,fmask,attentionMask]=v6_test_inputs(g,mask,box,ok)
if ~ok, box=[1 1 size(g,2) size(g,1)]; end
g=g(box(2):box(4),box(1):box(3)); m=mask(box(2):box(4),box(1):box(3));
sz=max(1,round(size(g)*224/max(size(g)))); assert(min(sz)>=4);
b=imresize(g,sz,'bilinear','Antialiasing',true); b=medfilt2(b,[3 3],'symmetric');
b=adapthisteq(b,'NumTiles',min([8 8],max([2 2],floor(sz/2))),'NBins',256,'ClipLimit',.01,'Distribution','uniform');
a=zeros(224,224,'single'); attentionMask=false(224); fmask=false(224);
r=floor((224-sz(1))/2)+1; c=floor((224-sz(2))/2)+1;
a(r:r+sz(1)-1,c:c+sz(2)-1)=b;
attentionMask(r:r+sz(1)-1,c:c+sz(2)-1)=imresize(m,sz,'nearest');
if ok, fmask=attentionMask; else, fmask(r:r+sz(1)-1,c:c+sz(2)-1)=true; end
x=repmat(a*255,1,1,3);
end
