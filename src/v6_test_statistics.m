function [row,m]=v6_test_statistics(name,T)
classes=["Normal","Bacterial","Viral"];m=p3.metrics(T.Actual,T.Predicted,classes);
s=[T.NormalScore,T.BacterialScore,T.ViralScore];roc=p31.roc(T.Actual,s,classes);
rng(42,'twister'); boot=zeros(1000,1); n=height(T);
for j=1:1000, ix=randi(n,n,1); b=p3.metrics(T.Actual(ix),T.Predicted(ix),classes);boot(j)=b.MacroF1;end
ci=prctile(boot,[2.5 97.5]);
row=table(string(name),m.Accuracy,m.MacroF1,ci(1),ci(2),m.BalancedAccuracy,'VariableNames',{'Model','Accuracy','MacroF1','CI95_Low','CI95_High','BalancedAccuracy'});
for j=1:3
 prefix=char(classes(j)); row.([prefix '_P'])=m.Precision(j);row.([prefix '_R'])=m.Recall(j);row.([prefix '_F1'])=m.F1(j);row.([prefix '_AUC'])=roc.AUC(j);
end
m.ROC=roc;m.BootstrapCI95=ci;
end
