function verify_release(dataDir,modelPath,outDir)
% Verify raw-image inference against held-out predictions; no retraining.
root=fileparts(mfilename('fullpath')); addpath(root);
shared=fullfile(fileparts(root),'ortak');
if nargin<1, dataDir=fullfile(shared,'preprocessed_v1'); end
if nargin<2, modelPath=fullfile(shared,'model_v2','model.mat'); end
if nargin<3, outDir=fullfile(shared,'release_check'); end
assert(~isfolder(outDir),'Pneumo:OutputExists','Release-check folder already exists.');
mkdir(outDir);
d=load(modelPath,'bundle'); bundle=d.bundle;
manifest=readtable(fullfile(dataDir,'manifest.csv'),'TextType','string');
pred=readtable(fullfile(fileparts(modelPath),'test_predictions.csv'),'TextType','string');
indices=[];
for cls=["normal","pneumonia"]
    rows=find(manifest.Split=="test" & manifest.Class==cls);
    indices=[indices;rows(1:3)]; %#ok<AGROW>
end
for i=indices.'
    result=analyze_image(manifest.SourcePath(i),bundle);
    expected=pred.PneumoniaScore(pred.ID==manifest.ID(i));
    assert(isscalar(expected) && abs(result.PneumoniaScore-expected)<1e-10, ...
        'Pneumo:InferenceMismatch','Raw-image inference differs from held-out evaluation.');
end
fig=PneumoAI_App(modelPath,'on'); clean=onCleanup(@() delete(fig));
api=fig.UserData; api.Confirm.Value=true;
api.LoadImage(manifest.SourcePath(indices(1))); drawnow;
result=api.GetResult();
export_result(result,fullfile(outDir,'sample_research_report.json'));
exportapp(fig,fullfile(outDir,'application_preview.png'));
api.ClearImage(); assert(isempty(api.GetResult()));
report=struct('raw_image_matches_test_prediction',6,'desktop_load_clear_export',true, ...
    'model_version',bundle.Version,'selected_variant',bundle.SelectedVariant);
pneumo.write_json(fullfile(outDir,'verification.json'),report);
fprintf('Release check passed: six real test images + desktop workflow.\n');
end
