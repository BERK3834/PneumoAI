function [metrics,rows,scores,seconds]=score(net,ds,classes,batch,execution)
reset(ds); timer=tic;
scores=minibatchpredict(net,ds,MiniBatchSize=batch,ExecutionEnvironment=execution);
if isa(scores,'gpuArray'), scores=gather(scores); end
scores=double(scores); seconds=toc(timer);
assert(isequal(size(scores),[numel(ds.Files),numel(classes)]) && all(isfinite(scores),'all'), ...
    'p3:Scores','Invalid score dimensions/values.');
assert(all(scores>=-1e-6 & scores<=1+1e-6,'all') && all(abs(sum(scores,2)-1)<1e-4), ...
    'p3:Scores','Expected normalized class scores.');
[~,ix]=max(scores,[],2); predicted=reshape(classes(ix),[],1);
metrics=p3.metrics(string(ds.Labels),predicted,classes);
rows=table(string(ds.Files),string(ds.Labels),predicted,scores(:,1),scores(:,2),scores(:,3), ...
    'VariableNames',{'ProcessedPath','Actual','Predicted','NormalScore','BacterialScore','ViralScore'});
end
