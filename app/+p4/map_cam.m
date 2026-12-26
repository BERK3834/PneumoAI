function mapped=map_cam(cam,meta,originalSize)
assert(isequal(size(cam),[224 224])&&all(isfinite(cam),'all'),'p4:CAM','Invalid activation map.');
sz=meta.ResizedSize;cam=cam(meta.Row:meta.Row+sz(1)-1,meta.Column:meta.Column+sz(2)-1);b=meta.Box;
assert(b(1)>=1&&b(2)>=1&&b(3)<=originalSize(2)&&b(4)<=originalSize(1));
mapped=nan(originalSize(1:2));mapped(b(2):b(4),b(1):b(3))=imresize(cam,[b(4)-b(2)+1,b(3)-b(1)+1],'bilinear');
end
