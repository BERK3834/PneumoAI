function [x,m]=augment_v6(x,m,meta)
% Eğitimde ortak geometri; yalnız görüntüde parlaklık/kontrast.
angle=-10+20*rand;scale=.9+.2*rand;shift=(-.1+.2*rand(1,2))*256;
a=x(:,:,1)/255;support=zeros(256,'single');support(meta.Row:meta.Row+meta.ResizedSize(1)-1,meta.Column:meta.Column+meta.ResizedSize(2)-1)=1;
a=imrotate(a,angle,'bilinear','crop');m=imrotate(m,angle,'nearest','crop');support=imrotate(support,angle,'nearest','crop');
a=rescaleCenter(a,scale,'bilinear');m=rescaleCenter(m,scale,'nearest');support=rescaleCenter(support,scale,'nearest');
a=imtranslate(a,shift,'linear','OutputView','same','FillValues',0);m=imtranslate(m,shift,'nearest','OutputView','same','FillValues',0);support=imtranslate(support,shift,'nearest','OutputView','same','FillValues',0);
contrast=.85+.3*rand;brightness=-.15+.3*rand;
a=min(1,max(0,(a-.5)*contrast+.5+brightness));a(support==0)=0;x=repmat(single(a)*255,1,1,3);m=logical(m);
end
function out=rescaleCenter(a,scale,method)
b=imresize(a,scale,method);out=zeros(size(a),'like',a);sz=size(b);
take=min([256 256],sz);src=floor((sz-take)/2)+1;dst=floor(([256 256]-take)/2)+1;
out(dst(1):dst(1)+take(1)-1,dst(2):dst(2)+take(2)-1)=b(src(1):src(1)+take(1)-1,src(2):src(2)+take(2)-1);
end
