function b=load_model(path)
s=load(path,'bundle'); assert(isfield(s,'bundle'),'p4:Model','Model bundle bulunamadi.'); b=s.bundle;
assert(isfield(b,'Net') && isa(b.Net,'dlnetwork'),'p4:Model','Derin ag modeli gerekli.');
assert(string(b.Mode)=="full",'p4:Pilot','Pilot modeli son uygulamada kullanilamaz.');
assert(isequal(string(b.Classes),["Normal","Bacterial","Viral"]),'p4:Classes','Sinif sirasi uyusmuyor.');
assert(isequal(b.CodeHash,p31.codehash),'p4:Hash','On isleme kodu modelle uyusmuyor.');
assert(ismember(string(b.Method),["baseline","enhanced","roi"]),'p4:Method','Bilinmeyen on isleme.');
b.ModelSHA256=p3.file_hash(path);
end
