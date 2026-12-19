function model = fit_baseline(X,y,V,vy)
% Standardization fitted on training only; validation chooses iteration.
model.Mean = mean(X,1); model.Scale = max(std(X,0,1),1e-3);
A = [ones(size(X,1),1),(X-model.Mean)./model.Scale];
B = [ones(size(V,1),1),(V-model.Mean)./model.Scale];
lambda = 0.01;
direction = ones(size(A,2),1); direction = direction/norm(direction);
for k=1:40
    direction = A.'*(A*direction); direction = direction/norm(direction);
end
lipschitz = 0.25*norm(A*direction)^2/size(A,1)+lambda;
step = 0.9/lipschitz;
w = zeros(size(A,2),1); best = Inf; stale = 0;
history = zeros(0,3); bestIteration = 0; bestWeights = w;
for iter=1:1500
    s = 1./(1+exp(-max(-40,min(40,A*w))));
    penalty = w; penalty(1)=0;
    w = w-step*(A.'*(s-y)/size(A,1)+lambda*penalty);
    if mod(iter,10)==0
        vs = 1./(1+exp(-max(-40,min(40,B*w))));
        p = min(max(s,1e-9),1-1e-9); q = min(max(vs,1e-9),1-1e-9);
        trainLoss = -mean(y.*log(p)+(1-y).*log(1-p));
        valLoss = -mean(vy.*log(q)+(1-vy).*log(1-q));
        history(end+1,:) = [iter trainLoss valLoss]; %#ok<AGROW>
        if valLoss < best-1e-6
            best = valLoss; bestWeights = w; bestIteration = iter; stale = 0;
        else
            stale = stale+1;
        end
        if stale >= 20, break; end
    end
end
model.Weights = bestWeights; model.History = history;
model.BestIteration = bestIteration; model.Lambda = lambda;
model.Type = 'L2 regularized logistic regression on 338 image features';
end
