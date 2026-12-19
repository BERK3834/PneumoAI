function r=predict_v31(modelFile,imagePath)
s=load(modelFile,'bundle'); b=s.bundle;
assert(isequal(b.CodeHash,p31.codehash),'p31:Code','Preprocessing version mismatch.');
[x,a,meta]=p31.input(imagePath,string(b.Method));
if isfield(b,'Net')
 scores=double(gather(extractdata(predict(b.Net,dlarray(x,'SSCB'))))); scores=scores(:)';
else
 f=p31.features(a); f=(f(b.Keep)-b.Mu(b.Keep))./b.SD(b.Keep); [~,s]=predict(b.Model,f);
 [~,ix]=ismember(b.Classes,string(b.Model.ClassNames)); scores=s(ix);
end
[~,ix]=max(scores); r=struct('Class',b.Classes(ix),'Classes',b.Classes,'Scores',scores,'Metadata',meta,'Mode',b.Mode,'ClinicalProbability',false); disp(r);
end
