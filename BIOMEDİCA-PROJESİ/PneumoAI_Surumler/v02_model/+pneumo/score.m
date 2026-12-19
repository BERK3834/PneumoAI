function s = score(model, X)
Z = (double(X)-model.Mean)./model.Scale;
z = [ones(size(Z,1),1), Z]*model.Weights;
s = 1./(1+exp(-max(-40,min(40,z))));
end
