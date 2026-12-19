function m = metrics(y, score)
y = double(y(:)); score = double(score(:)); predicted = score >= 0.5;
tp = sum(y==1 & predicted); tn = sum(y==0 & ~predicted);
fp = sum(y==0 & predicted); fn = sum(y==1 & ~predicted);
m = struct('n',numel(y),'threshold',0.5,'tp',tp,'tn',tn,'fp',fp,'fn',fn);
m.accuracy = (tp+tn)/numel(y);
m.sensitivity = tp/max(1,tp+fn); m.specificity = tn/max(1,tn+fp);
m.balanced_accuracy = (m.sensitivity+m.specificity)/2;
m.precision = tp/max(1,tp+fp); m.f1 = 2*tp/max(1,2*tp+fp+fn);
p = min(max(score,1e-9),1-1e-9);
m.log_loss = -mean(y.*log(p)+(1-y).*log(1-p));
pos = score(y==1); neg = score(y==0);
if isempty(pos) || isempty(neg)
    m.auc = NaN;
else
    m.auc = mean(mean(double(pos > neg.') + 0.5*double(pos == neg.')));
end
end
