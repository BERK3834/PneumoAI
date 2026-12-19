function [mask,box,ok]=segment(g)
sz=size(g); a=imresize(g,512/max(sz)); a=medfilt2(a,[3 3],'symmetric');
[h,w]=size(a); win=false(h,w); win(max(1,round(.05*h)):round(.95*h),max(1,round(.1*w)):round(.9*w))=true;
t=graythresh(a(win)); m=imclearborder(a<t); m=m & win;
m=imopen(m,strel('disk',2,0)); m=imclose(m,strel('disk',5,0));
m=imfill(m,'holes'); m=bwareaopen(m,max(1,round(.005*h*w)));
cc=bwconncomp(m); s=regionprops(cc,'Area','Centroid'); selected=[];
if ~isempty(s)
 [~,order]=sort([s.Area],'descend');
 for side=1:2
  for k=order
   x=s(k).Centroid(1);
   if (side==1 && x<w/2)||(side==2 && x>=w/2)
    selected(end+1)=k; %#ok<AGROW>
    break;
   end
  end
 end
end
m=false(h,w); for k=selected, m(cc.PixelIdxList{k})=true; end
fraction=nnz(m)/numel(m); ok=numel(selected)==2 && fraction>=.1 && fraction<=.7;
mask=imresize(m,sz,'nearest'); box=[1 1 sz(2) sz(1)];
if ok
 [y,x]=find(mask); dx=ceil(.05*(max(x)-min(x)+1)); dy=ceil(.05*(max(y)-min(y)+1));
 x1=max(1,min(x)-dx); x2=min(sz(2),max(x)+dx); y1=max(1,min(y)-dy); y2=min(sz(1),max(y)+dy);
 box=[x1 y1 x2 y2];
end
end
