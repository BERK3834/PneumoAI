function result=predict_v3(modelFile,imagePath)
% Single-image inference contract for the forthcoming V4 desktop application.
loaded=load(modelFile,'bundle'); b=loaded.bundle;
code=string(fileparts(mfilename('fullpath')));
assert(b.PreprocessSHA256==p3.file_hash(fullfile(code,'+cxr','preprocess.m')) && ...
    b.ReadImageSHA256==p3.file_hash(fullfile(code,'+cxr','read_image.m')), ...
    'p3:PreprocessVersion','Model preprocessing code differs from this package.');
x=p3.raw_input(imagePath,b.Method);
y=predict(b.Net,dlarray(x,'SSCB')); scores=extractdata(y);
if isa(scores,'gpuArray'), scores=gather(scores); end
scores=double(scores(:)');
assert(numel(scores)==3 && all(isfinite(scores)) && abs(sum(scores)-1)<1e-4,'p3:Scores','Invalid scores.');
[~,ix]=max(scores);
result=struct('PredictedClass',b.Classes(ix),'Classes',b.Classes,'Scores',scores, ...
    'Architecture',b.Architecture,'Method',b.Method,'TrainingMode',b.Mode, ...
    'ReleaseEligible',b.ReleaseEligible,'ClinicalProbability',false);
if ~b.ReleaseEligible
    warning('p3:PilotModel','This is a pilot/test model; not a completed full experiment.');
end
disp(result);
end
