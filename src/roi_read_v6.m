function rgb=roi_read_v6(path)
L=load(path,'a'); rgb=repmat(L.a*255,1,1,3);
end
