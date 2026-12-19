function tests = test_model_app
tests = functiontests(localfunctions);
end
function setupOnce(tc)
root=fileparts(fileparts(mfilename('fullpath'))); addpath(root);
tc.TestData.Temp=tempname; mkdir(tc.TestData.Temp);
old=rng; c=onCleanup(@() rng(old)); rng(8);
X=randn(80,338); y=double(X(:,1)+X(:,2)>0);
model=pneumo.fit_baseline(X(1:60,:),y(1:60),X(61:end,:),y(61:end));
cfg=jsondecode(jsonencode(pneumo_config())); % Same round trip as trained model metadata.
variants=["baseline","clahe","clahe_gaussian"];
models=cell(1,3);
for i=1:3
    model.Variant=variants(i); model.PreprocessConfig=cfg; models{i}=model;
end
bundle=struct('Version','SYNTHETIC_TEST_ONLY','Models',{models}, ...
    'SelectedIndex',1,'SelectedVariant',"baseline", ...
    'TestMetrics',pneumo.metrics(y,pneumo.score(model,X)));
tc.TestData.Bundle=bundle;
tc.TestData.Model=fullfile(tc.TestData.Temp,'model.mat');
save(tc.TestData.Model,'bundle');
tc.TestData.Image=fullfile(tc.TestData.Temp,'fixture.png');
imwrite(uint8(randi([0 255],130,180)),tc.TestData.Image);
tc.TestData.X=X; tc.TestData.y=y;
end
function teardownOnce(tc)
if isfolder(tc.TestData.Temp),rmdir(tc.TestData.Temp,'s');end
end
function testMetrics(tc)
m=pneumo.metrics([0;0;1;1],[0.1;0.2;0.8;0.9]);
verifyEqual(tc,m.accuracy,1); verifyEqual(tc,m.auc,1);
m=pneumo.metrics([0;1],[0.5;0.5]); verifyEqual(tc,m.auc,0.5);
end
function testConfigurationRoundTrip(tc)
cfg=pneumo_config(); roundTrip=jsondecode(jsonencode(cfg));
gray=im2single(imread(tc.TestData.Image));
for variant=["baseline","clahe","clahe_gaussian"]
    a=pneumo.transform(gray,variant,cfg); b=pneumo.transform(gray,variant,roundTrip);
    verifyEqual(tc,a,b);
end
end
function testTrainingOnlyStatistics(tc)
model=tc.TestData.Bundle.Models{1};
verifyEqual(tc,model.Mean,mean(tc.TestData.X(1:60,:),1),'AbsTol',1e-12);
verifySize(tc,model.Weights,[339 1]);
verifyGreaterThan(tc,model.BestIteration,0);
verifyTrue(tc,all(isfinite(model.Weights)));
end
function testInferenceAndExport(tc)
r=analyze_image(tc.TestData.Image,tc.TestData.Bundle);
verifySize(tc,r.Occlusion,[4 4]); verifySize(tc,r.VariantScores,[1 3]);
verifyGreaterThanOrEqual(tc,r.PneumoniaScore,0); verifyLessThanOrEqual(tc,r.PneumoniaScore,1);
verifySize(tc,r.Previews{1},[224 224]);
destination=fullfile(tc.TestData.Temp,'report.json'); export_result(r,destination);
report=jsondecode(fileread(destination));
verifyFalse(tc,isfield(report,'SourceFile'));verifyFalse(tc,isfield(report,'OriginalGray'));
verifyError(tc,@() export_result(r,destination),'Pneumo:OutputExists');
end
function testRejectUnusable(tc)
path=fullfile(tc.TestData.Temp,'constant.png'); imwrite(zeros(64,'uint8'),path);
verifyError(tc,@() analyze_image(path,tc.TestData.Bundle),'Pneumo:UnusableImage');
end
function testDesktopWorkflow(tc)
fig=PneumoAI_App(tc.TestData.Model,'off'); clean=onCleanup(@() delete(fig));
verifyEqual(tc,numel(findall(fig,'Type','uitab')),5);
api=fig.UserData;
verifyError(tc,@() api.LoadImage(tc.TestData.Image),'Pneumo:Confirmation');
api.Confirm.Value=true; api.LoadImage(tc.TestData.Image);
r=api.GetResult(); verifyEqual(tc,r.ModelVersion,'SYNTHETIC_TEST_ONLY');
api.ClearImage(); verifyEmpty(tc,api.GetResult());
end
