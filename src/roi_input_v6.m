function [a,mask,meta]=roi_input_v6(path,expected)
[g,decoded]=cxr.read_image(path);
assert(cxr.hash_pixels(decoded)==string(expected),'v6:Source','Source pixels changed.');
[mask,b,ok]=segment_learned_v6(g);
if ~ok, b=[1 1 size(g,2) size(g,1)]; mask=true(size(g)); end
g=g(b(2):b(4),b(1):b(3)); mask=mask(b(2):b(4),b(1):b(3));
sz=max(1,round(size(g)*224/max(size(g)))); assert(min(sz)>=4);
g=imresize(g,sz,'bilinear','Antialiasing',true);
g=medfilt2(g,[3 3],'symmetric');
g=adapthisteq(g,'NumTiles',min([8 8],max([2 2],floor(sz/2))),'NBins',256,'ClipLimit',.01,'Distribution','uniform');
m=imresize(mask,sz,'nearest'); a=zeros(224,224,'single'); mask=false(224);
r=floor((224-sz(1))/2)+1; c=floor((224-sz(2))/2)+1;
a(r:r+sz(1)-1,c:c+sz(2)-1)=g; mask(r:r+sz(1)-1,c:c+sz(2)-1)=m;
meta=struct('Fallback',~ok,'Box',b);
end
