function layers = cnn_layers()
% Compact CNN trained from scratch; fixed before held-out evaluation.
layers = [
    imageInputLayer([224 224 1],'Normalization','none','Name','input')
    convolution2dLayer(5,16,'Stride',2,'Padding','same','Name','conv1')
    batchNormalizationLayer('Name','bn1')
    reluLayer('Name','relu1')
    maxPooling2dLayer(2,'Stride',2,'Name','pool1')
    convolution2dLayer(3,32,'Padding','same','Name','conv2')
    batchNormalizationLayer('Name','bn2')
    reluLayer('Name','relu2')
    maxPooling2dLayer(2,'Stride',2,'Name','pool2')
    convolution2dLayer(3,64,'Padding','same','Name','conv3')
    batchNormalizationLayer('Name','bn3')
    reluLayer('Name','relu3')
    maxPooling2dLayer(2,'Stride',2,'Name','pool3')
    convolution2dLayer(3,64,'Padding','same','Name','conv4')
    batchNormalizationLayer('Name','bn4')
    reluLayer('Name','features')
    globalAveragePooling2dLayer('Name','gap')
    dropoutLayer(0.2,'Name','dropout')
    fullyConnectedLayer(2,'Name','logits')
    softmaxLayer('Name','probabilities')];
end
