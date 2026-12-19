function score = predict_image(model,image)
if isfield(model,'Network')
    scores = minibatchpredict(model.Network,single(image),'ExecutionEnvironment','cpu');
    assert(size(scores,2)==2,'Pneumo:Classes','Expected Normal/Pneumonia output order.');
    score = double(scores(:,2));
else
    score = pneumo.score(model,pneumo.features(image));
end
end
