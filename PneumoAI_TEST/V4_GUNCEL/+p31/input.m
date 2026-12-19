function [rgb,a,meta]=input(path,method,expected)
[g,decoded]=cxr.read_image(path);
if nargin>2, assert(cxr.hash_pixels(decoded)==string(expected),'p31:SourceChanged','Raw pixels differ from frozen audit.'); end
meta=struct('Fallback',false,'Box',[1 1 size(g,2) size(g,1)]);
if method=="roi"
 [~,b,ok]=p31.segment(g); meta.Fallback=~ok; meta.Box=b;
 g=g(b(2):b(4),b(1):b(3));
end
sz=max(1,round(size(g)*224/max(size(g)))); assert(min(sz)>=4,'p31:Thin','Image too thin.');
a=imresize(g,sz,'bilinear','Antialiasing',true);
if method~="baseline"
 a=medfilt2(a,[3 3],'symmetric');
 a=adapthisteq(a,'NumTiles',min([8 8],max([2 2],floor(sz/2))),'NBins',256,'ClipLimit',.01,'Distribution','uniform');
end
z=zeros(224,224,'single'); r=floor((224-sz(1))/2)+1; c=floor((224-sz(2))/2)+1;
z(r:r+sz(1)-1,c:c+sz(2)-1)=a; rgb=repmat(z*255,1,1,3);
end
