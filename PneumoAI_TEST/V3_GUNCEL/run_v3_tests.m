function run_v3_tests(out)
% Real CPU training on synthetic images tests software, not pneumonia accuracy.
assert(nargin==1 && ~isfolder(out) && ~isfile(out),'p3:Exists','Pass a new evidence folder.');
mkdir(out);
classes=["Normal","Bacterial","Viral"];
m=p3.metrics(classes,["Normal","Normal","Viral"],classes);
assert(isequal(m.Confusion,[1 0 0;1 0 0;0 0 1]));
assert(abs(m.MacroF1-5/9)<1e-12 && abs(m.Accuracy-2/3)<1e-12);
fprintf('PASS metrics\n');
Y=dlarray(single([.8 .1;.1 .7;.1 .2]),'CB'); targets=single([1 0;0 1;0 0]);
loss=crossentropy(Y,targets,single([1 2 3]),WeightsFormat="C");
assert(abs(double(extractdata(loss))-(-log(.8)-2*log(.7))/2)<1e-6,'Weighted loss mismatch.');
cfg=p3.config("pilot","cpu"); assert(~cfg.TestEvaluation && cfg.TrainingCapPerClass==12);
expectError(@() p3.config("invalid","cpu"),'p3:Mode');
expectError(@() p3.metrics("Unknown","Normal",classes),'p3:Class');
expectError(@() p3.new_output(fullfile(out,'unsafe'),string(out)),'p3:UnsafeOutput');
expectError(@() p3.new_output(out,string(tempdir)+"unused_source"),'p3:Exists');
rng(42,'twister'); root=fullfile(out,'synthetic_v2'); mkdir(root);
paths=strings(36,3); labels=strings(36,1); split=strings(36,1); original=strings(36,1);
k=0;
for sp=["train","validation","test"]
    for c=1:3
        for n=1:4
            k=k+1; a=uint8(randi([0 12],60,90));
            a(:,(c-1)*25+5:(c-1)*25+12)=230;
            raw=fullfile(root,sprintf('source_%03d.png',k)); imwrite(a,raw);
            original(k)=string(raw); labels(k)=classes(c); split(k)=sp;
            variants=cxr.preprocess(cxr.read_image(raw),224);
            for m=1:3
                paths(k,m)=fullfile(root,sprintf('processed_%03d_%d.png',k,m));
                imwrite(uint16(round(variants(:,:,m)*65535)),paths(k,m));
            end
        end
    end
end
x=p3.read_png(paths(1,1)); assert(isa(x,'single') && isequal(size(x),[224 224 3]) && max(x,[],'all')<=255);
for m=1:3
    methods=["baseline","clahe","clahe_gaussian"];
    assert(isequal(p3.raw_input(original(1),methods(m)),p3.read_png(paths(1,m))), ...
        'Training/raw inference preprocessing differs.');
end
expectError(@() p3.read_png(original(1)),'p3:Image');
T=table(original,labels,split,'VariableNames',{'Path','Class','Split'});
writetable(T,fullfile(root,'manifest_processed.csv'));
d=struct('Table',T,'Paths',paths,'V2Root',string(root),'Classes',classes, ...
    'ManifestSHA256',p3.file_hash(fullfile(root,'manifest_processed.csv')), ...
    'V21SummarySHA256',"synthetic-test-only",'DedupTestPaths',original(split=="test"));
code=string(fileparts(mfilename('fullpath')));
cfg.MaxEpochs=1; cfg.MiniBatchSize=4; cfg.Architectures="synthetic_tiny";
cfg.InitialLearnRate=.01; cfg.Augmentation=true;
% Corrupt test PNGs: pilot must not decode any test image pixels.
test=find(split=="test");
for i=test', for m=1:3, p3.put(paths(i,m),'not a PNG'); end; end
pilot=fullfile(out,'pilot_fixture'); mkdir(pilot);
r=p3.execute(d,pilot,cfg,code,@tinyNetwork);
assert(r.TestImagesEvaluated==0 && ~r.ReleaseEligible && r.ModelTrained);
assert(~isfile(fullfile(pilot,'test_predictions.csv')));
assert(isequal(categories(p3.datastore(paths(1:12,1),labels(1:12),classes).Labels),cellstr(classes')));
% Restore test data and exercise full engine with two candidates, tiny networks.
for i=test'
    variants=cxr.preprocess(cxr.read_image(original(i)),224);
    for m=1:3, imwrite(uint16(round(variants(:,:,m)*65535)),paths(i,m)); end
end
cfg=p3.config("full","cpu"); cfg.MaxEpochs=1; cfg.MiniBatchSize=4; cfg.InitialLearnRate=.01;
cfg.Architectures="synthetic_tiny"; cfg.Methods=["baseline","clahe"]; cfg.Augmentation=true;
full=fullfile(out,'full_fixture'); mkdir(full); r=p3.execute(d,full,cfg,code,@tinyNetwork);
assert(r.TestImagesEvaluated==12 && r.CandidateCount==2 && r.ReleaseEligible);
loaded=load(fullfile(full,'selected_model.mat'),'bundle'); b=loaded.bundle;
% This fixture is explicitly marked synthetic, never a clinical release model.
b.Mode="synthetic-test"; b.ReleaseEligible=false; bundle=b;
save(fullfile(out,'synthetic_test_model.mat'),'bundle','-v7.3');
prediction=predict_v3(fullfile(out,'synthetic_test_model.mat'),original(test(1)));
assert(isequal(prediction.Classes,classes) && abs(sum(prediction.Scores)-1)<1e-5 && ~prediction.ReleaseEligible);
method=["baseline","clahe","clahe_gaussian"]==b.Method;
ds=p3.datastore(paths(test,method),labels(test),classes);
[~,~,scores]=p3.score(b.Net,ds,classes,4,"cpu");
assert(max(abs(prediction.Scores-scores(1,:)))<1e-5,'Reload/single-image inference mismatch.');
% Confirm result ranking uses only the recorded validation scores.
R=readtable(fullfile(full,'candidate_results.csv'),'TextType','string','Delimiter',',', ...
    'ReadVariableNames',true,'VariableNamingRule','preserve','Encoding','UTF-8');
selection=jsondecode(fileread(fullfile(full,'selection_locked.json')));
assert(abs(selection.ValidationMacroF1-max(R.ValidationMacroF1))<1e-12);
p3.put(fullfile(out,'test_summary.json'),struct('Passed',true,'SyntheticTrainingPerformed',true, ...
    'PneumoniaModelTrained',false,'RealResNetTrainingTested',false,'FullEngineCandidates',2, ...
    'PilotTestPixelsRead',0,'ClassOrderVerified',true,'RawAndPNGInputsEqual',true, ...
    'ReloadPredictionTolerance',1e-5));
fprintf('PASS V3: metrics, class order, raw/PNG equivalence, real synthetic CPU training, validation selection, pilot test isolation, save/reload prediction.\n');
end
function net=tinyNetwork(~)
layers=[imageInputLayer([224 224 3],Normalization="none")
    averagePooling2dLayer(8,Stride=8)
    convolution2dLayer(3,4,Padding="same")
    reluLayer
    fullyConnectedLayer(3)
    softmaxLayer];
net=dlnetwork(layers);
end
function expectError(f,id)
try
    f();
catch err
    assert(strcmp(err.identifier,id),'Expected %s, got %s',id,err.identifier); return;
end
error('p3:Test','Expected failure %s',id);
end
