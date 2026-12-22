function [bundle,m,grid]=roi_svm_v6(X,V,trainClass,valClass,classes)
mu=mean(X); sd=std(X); keep=sd>0; assert(any(keep));
X=(X(:,keep)-mu(keep))./sd(keep); V=(V(:,keep)-mu(keep))./sd(keep);
y=categorical(trainClass,classes,classes); counts=countcats(y); assert(all(counts>0)); w=zeros(numel(y),1);
for k=1:3, w(trainClass==classes(k))=numel(y)/(3*counts(k)); end
best=-inf; grid=table;
for C=[.1 1 10]
 for scale=[1 sqrt(sum(keep)) 2*sqrt(sum(keep))]
  learner=templateSVM('KernelFunction','gaussian','BoxConstraint',C,'KernelScale',scale,'Standardize',false);
  model=fitcecoc(X,y,'Learners',learner,'Coding','onevsone','Weights',w,'ClassNames',categorical(classes,classes,classes));
  pred=predict(model,V); mm=p3.metrics(valClass,string(pred),classes);
  grid=[grid;table(C,scale,mm.MacroF1,'VariableNames',{'C','Scale','MacroF1'})]; %#ok<AGROW>
  if mm.MacroF1>best, best=mm.MacroF1; selected=model; m=mm; end
 end
end
bundle=struct('Model',selected,'Classes',classes,'Mu',mu,'SD',sd,'Keep',keep,'Method','learned_roi','Architecture','GLCM_SVM');
end
