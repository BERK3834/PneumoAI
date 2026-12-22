function loss=loss_v6(Y,T)
% Girişler SSCB, iki sınıf softmax ve one-hot etiket.
Y=stripdims(Y);T=stripdims(T);epsilon=single(1e-6);
ce=-mean(sum(T.*log(max(Y,epsilon)),3),'all');
p=Y(:,:,2,:);t=T(:,:,2,:);inter=sum(p.*t,[1 2]);denom=sum(p+t,[1 2]);dice=(2*inter+epsilon)./(denom+epsilon);
loss=ce+mean(1-dice,'all');
end
