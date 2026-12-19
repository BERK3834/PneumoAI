function r=roc(labels,scores,classes)
r=struct('Classes',classes,'AUC',nan(1,numel(classes)),'Curves',{{}});
for k=1:numel(classes)
 y=string(labels)==classes(k); v=scores(:,k); assert(all(isfinite(v)));
 if ~any(y)||all(y), r.Curves{k}=[]; continue; end
 [v,ix]=sort(v,'descend'); y=y(ix); ends=[find(diff(v)~=0);numel(v)];
 tp=cumsum(y); fp=cumsum(~y); t=[0;tp(ends)/sum(y)]; f=[0;fp(ends)/sum(~y)];
 r.AUC(k)=trapz(f,t); r.Curves{k}=[f t];
end
r.MacroAUC=mean(r.AUC);
end
