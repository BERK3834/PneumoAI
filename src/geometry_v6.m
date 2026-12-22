function [x,m,meta]=geometry_v6(g,mask)
% Aynı geometriyi görüntü ve etikete uygular.
if ndims(g)==3,g=rgb2gray(g);end
g=im2single(g);assert(ismatrix(g)&&all(isfinite(g),'all'));
assert(isequal(size(mask),size(g)),'v6:Size','Görüntü ve maske boyutu farklı.');
sz=size(g);target=max(1,round(sz*256/max(sz)));a=imresize(g,target,'bilinear','Antialiasing',true);b=imresize(logical(mask),target,'nearest');
row=floor((256-target(1))/2)+1;col=floor((256-target(2))/2)+1;
z=zeros(256,256,'single');m=false(256);z(row:row+target(1)-1,col:col+target(2)-1)=a;m(row:row+target(1)-1,col:col+target(2)-1)=b;
x=repmat(z*255,1,1,3);meta=struct('OriginalSize',sz,'ResizedSize',target,'Row',row,'Column',col);
end
