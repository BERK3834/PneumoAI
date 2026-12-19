function result=similarity(a,b)
% Fixed-size unregistered comparison. Scores are review signals, not identity.
validateattributes(a,{'single','double'},{'2d','nonempty','finite','>=',0,'<=',1});
validateattributes(b,{'single','double'},{'2d','nonempty','finite','>=',0,'<=',1});
ha=cxr.image_hashes(a); hb=cxr.image_hashes(b);
x=imresize(single(a),[224 224],'bilinear','Antialiasing',true);
y=imresize(single(b),[224 224],'bilinear','Antialiasing',true);
u=double(x(:)); v=double(y(:)); u=u-mean(u); v=v-mean(v);
den=sqrt(sum(u.^2)*sum(v.^2)); ncc=NaN;
if den>eps, ncc=sum(u.*v)/den; end
result=struct('DHashDistance',sum(ha.D~=hb.D),'PHashDistance',sum(ha.P~=hb.P), ...
    'SSIM',double(ssim(x,y)),'NCC',ncc,'NCCDefined',den>eps);
end
