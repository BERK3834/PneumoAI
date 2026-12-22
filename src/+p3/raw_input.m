function x=raw_input(path,method)
[a,~]=cxr.read_image(path); variants=cxr.preprocess(a,224);
methods=["baseline","clahe","clahe_gaussian"]; ix=find(methods==string(method));
assert(isscalar(ix),'p3:Method','Unknown preprocessing method.');
% Match the uint16 round-trip used by V2 training PNGs exactly.
a=im2single(uint16(round(variants(:,:,ix)*65535)))*255;
x=repmat(a,1,1,3);
end
