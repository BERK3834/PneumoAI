function ids=select_rows(T,split,classes,cap,seed)
ids=zeros(0,1); rng(seed,'twister');
for label=classes
    ix=find(T.Split==split & T.Class==label);
    assert(~isempty(ix),'p3:Class','Missing class in requested split.');
    if isfinite(cap), ix=ix(randperm(numel(ix),min(cap,numel(ix)))); end
    ids=[ids;ix]; %#ok<AGROW>
end
ids=sort(ids);
end
