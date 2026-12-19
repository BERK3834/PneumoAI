function bundle = train_version(dataDir, outputDir)
root = fileparts(mfilename('fullpath')); addpath(root);
shared = fullfile(fileparts(root),'ortak');
if nargin<1, dataDir = fullfile(shared,'preprocessed_v1'); end
if nargin<2, outputDir = fullfile(shared,'model_v2'); end
assert(~isfolder(outputDir),'Pneumo:OutputExists','Model directory already exists. Choose a new one.');
s = jsondecode(fileread(fullfile(dataDir,'summary.json')));
assert(strcmp(s.status,'complete'),'Pneumo:DataIncomplete','Preprocessing must complete first.');
manifest = readtable(fullfile(dataDir,'manifest.csv'),'TextType','string');
artifacts = readtable(fullfile(dataDir,'artifacts.csv'),'TextType','string');
train = manifest.Split == "training"; val = manifest.Split == "validation";
test = manifest.Split == "test"; y = manifest.Label;
assert(~any(test & train) && ~any(test & val));
assert(numel(unique(manifest.PixelSHA256)) == height(manifest));
variants = ["baseline","clahe","clahe_gaussian"];
models = cell(1,numel(variants)); validation = cell(1,numel(variants));
allX = cell(1,numel(variants));
for v=1:numel(variants)
    rows = artifacts(artifacts.Variant == variants(v),:);
    [found,index] = ismember(manifest.ID,rows.ID);
    assert(all(found),'Pneumo:MissingArtifact','Missing preprocessed images.');
    X = zeros(height(manifest),338);
    for i=1:height(manifest)
        d = load(fullfile(dataDir,rows.MatPath(index(i))),'image');
        X(i,:) = pneumo.features(d.image);
    end
    fprintf('Training variant: %s (%d train, %d validation)\n',variants(v),sum(train),sum(val));
    model = pneumo.fit_baseline(X(train,:),y(train),X(val,:),y(val));
    model.Variant = variants(v); model.PreprocessConfig = s.config;
    models{v}=model; allX{v}=X;
    validation{v}=pneumo.metrics(y(val),pneumo.score(model,X(val,:)));
end
% Choose variant using validation loss ONLY. Test labels never select a model.
losses = cellfun(@(m)m.log_loss,validation); [~,chosen] = min(losses);
bundle = struct('Version','v02.0','CreatedAt',char(datetime('now')), ...
    'Models',{models},'SelectedIndex',chosen,'ValidationMetrics',{validation}, ...
    'SelectedVariant',variants(chosen),'LabelNames',["Normal","Pneumonia"], ...
    'ClinicalUse',false,'CalibratedProbability',false);
model = models{chosen}; testScores = pneumo.score(model,allX{chosen}(test,:));
bundle.TestMetrics = pneumo.metrics(y(test),testScores);
bundle.ManifestSHA256 = pneumo.file_hash(fullfile(dataDir,'manifest.csv'));
bundle.DataSummary = s;
mkdir(outputDir);
save(fullfile(outputDir,'model.mat'),'bundle','-v7');
predictions = manifest(test,{'ID','Class','Label','Split'});
predictions.PneumoniaScore = testScores;
predictions.PredictedLabel = double(testScores >= 0.5);
writetable(predictions,fullfile(outputDir,'test_predictions.csv'));
report = rmfield(bundle,'Models');
pneumo.write_json(fullfile(outputDir,'metrics.json'),report);
curve = table(model.History(:,1),model.History(:,2),model.History(:,3), ...
    'VariableNames',{'Iteration','TrainingLogLoss','ValidationLogLoss'});
writetable(curve,fullfile(outputDir,'learning_curve.csv'));
fprintf('Selected on validation: %s\n',bundle.SelectedVariant);
disp(bundle.TestMetrics);
end
