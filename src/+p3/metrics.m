function m=metrics(actual,predicted,classes)
actual=string(actual(:)); predicted=string(predicted(:)); classes=string(classes(:));
assert(numel(actual)==numel(predicted) && ~isempty(actual),'p3:Metrics','Empty or mismatched labels.');
[a,ia]=ismember(actual,classes); [b,ib]=ismember(predicted,classes);
assert(all(a & b),'p3:Class','Unknown class.');
C=accumarray([ia ib],1,[numel(classes) numel(classes)]);
tp=diag(C); support=sum(C,2); predictedCount=sum(C,1)';
precision=tp./max(predictedCount,1); recall=tp./max(support,1);
f1=2*tp./max(support+predictedCount,1);
m=struct('Classes',classes','Confusion',C,'Accuracy',sum(tp)/sum(C,'all'), ...
    'MacroF1',mean(f1),'BalancedAccuracy',mean(recall), ...
    'Precision',precision','Recall',recall','F1',f1','Support',support', ...
    'ZeroDenominatorPolicy','Zero; all fixed classes remain in macro average');
end
