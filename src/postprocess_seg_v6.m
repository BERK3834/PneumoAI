function [mask,box,ok]=postprocess_seg_v6(prob,meta)
% Dolguyu kaldır, özgün koordinata dön, sabit şekil kapısını uygula.
p=prob(meta.Row:meta.Row+meta.ResizedSize(1)-1,meta.Column:meta.Column+meta.ResizedSize(2)-1);
p=imresize(p,meta.OriginalSize,'bilinear');mask=p>.5;
cc=bwconncomp(mask);
if cc.NumObjects>2
 sizes=cellfun(@numel,cc.PixelIdxList);[~,order]=sort(sizes,'descend');mask(:)=false;
 for k=order(1:2),mask(cc.PixelIdxList{k})=true;end
end
mask=imfill(mask,'holes');cc=bwconncomp(mask);s=regionprops(cc,'Centroid');fraction=nnz(mask)/numel(mask);
sz=meta.OriginalSize;box=[1 1 sz(2) sz(1)];ok=false;
if numel(s)==2
 cx=arrayfun(@(x)x.Centroid(1),s);ok=any(cx<sz(2)/2)&&any(cx>=sz(2)/2)&&fraction>=.1&&fraction<=.7;
end
if ok
 [y,x]=find(mask);dx=ceil(.05*(max(x)-min(x)+1));dy=ceil(.05*(max(y)-min(y)+1));
 box=[max(1,min(x)-dx),max(1,min(y)-dy),min(sz(2),max(x)+dx),min(sz(1),max(y)+dy)];
end
end
