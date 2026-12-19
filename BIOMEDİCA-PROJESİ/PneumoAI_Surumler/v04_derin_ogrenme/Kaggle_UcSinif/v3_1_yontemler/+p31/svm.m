function [bundle,m]=svm(tr,va,c)
X=extract(tr); V=extract(va); mu=mean(X); sd=std(X); keep=sd>0;
assert(any(keep),'p31:Features','All features constant.'); X=(X(:,keep)-mu(keep))./sd(keep); V=(V(:,keep)-mu(keep))./sd(keep);
y=categorical(tr.Class,c.Classes,c.Classes); counts=countcats(y); w=zeros(height(tr),1);
for k=1:3, w(tr.Class==c.Classes(k))=height(tr)/(3*counts(k)); end
best=-inf; selected=[];
for C=[.1 1 10]
 for scale=[1 sqrt(sum(keep)) 2*sqrt(sum(keep))]
  learner=templateSVM('KernelFunction','gaussian','BoxConstraint',C,'KernelScale',scale,'Standardize',false);
  model=fitcecoc(X,y,'Learners',learner,'Coding','onevsone','Weights',w,'ClassNames',categorical(c.Classes,c.Classes,c.Classes));
  [pred,s]=predict(model,V); mm=p3.metrics(va.Class,string(pred),c.Classes);
  if mm.MacroF1>best, best=mm.MacroF1; selected=model; m=mm; bestScores=s; end
 end
end
[~,order]=ismember(c.Classes,string(selected.ClassNames)); bestScores=bestScores(:,order);
m.ROC=p31.roc(va.Class,bestScores,c.Classes);
bundle=struct('Model',selected,'Classes',c.Classes,'Mu',mu,'SD',sd,'Keep',keep,'Method','enhanced','Architecture','GLCM_SVM');
end
function X=extract(T)
X=zeros(height(T),28); for i=1:height(T)
 if ismember('PixelHash',T.Properties.VariableNames), [~,a]=p31.input(T.Path(i),"enhanced",T.PixelHash(i));
 else, [~,a]=p31.input(T.Path(i),"enhanced"); end
 X(i,:)=p31.features(a);
end
end
