function [net,info,seconds,weights]=fit(net,training,validation,cfg)
counts=countcats(training.Labels); assert(all(counts>0),'p3:Class','Training class missing.');
weights=single(sum(counts)./(numel(counts)*counts));
loss=@(Y,T) crossentropy(Y,T,weights,WeightsFormat="C");
trainInput=training;
if cfg.Augmentation
    augmenter=imageDataAugmenter('RandRotation',[-5 5],'RandXTranslation',[-4 4],'RandYTranslation',[-4 4]);
    trainInput=augmentedImageDatastore([224 224],training,'DataAugmentation',augmenter);
end
metric=fScoreMetric(Name="macroF1",AverageType="macro");
opts=trainingOptions('adam','InitialLearnRate',cfg.InitialLearnRate, ...
    'MaxEpochs',cfg.MaxEpochs,'MiniBatchSize',cfg.MiniBatchSize,'Shuffle','every-epoch', ...
    'ValidationData',validation,'ValidationFrequency',max(1,ceil(numel(training.Files)/cfg.MiniBatchSize)), ...
    'Metrics',metric,'ObjectiveMetricName','macroF1','OutputNetwork','best-validation', ...
    'ExecutionEnvironment',cfg.ExecutionEnvironment,'Plots','none','Verbose',true);
rng(cfg.Seed,'twister'); timer=tic;
[net,info]=trainnet(trainInput,net,loss,opts); seconds=toc(timer);
end
