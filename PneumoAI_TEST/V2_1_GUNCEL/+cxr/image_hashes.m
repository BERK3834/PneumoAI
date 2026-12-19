function h=image_hashes(a)
% Match V1 dHash and V1.1 pHash definitions, including interpolation.
d=imresize(a,[8 9]); h.D=reshape(d(:,2:end)>d(:,1:end-1),1,[]);
p=dct2(imresize(a,[32 32],'bilinear','Antialiasing',true));
p=p(1:8,1:8); h.P=reshape(p(:)>median(p(2:end)),1,[]);
end
