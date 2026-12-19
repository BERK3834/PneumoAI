function result = run_project(dataDir, outputDir)
% RUN_PROJECT Kaggle three-class audit. Defaults are relative to this file.
homeDir = fileparts(mfilename('fullpath'));
if nargin < 1 || strlength(string(dataDir)) == 0, dataDir = fullfile(homeDir,'dataset'); end
if nargin < 2 || strlength(string(outputDir)) == 0
    outputDir = fullfile(homeDir,'outputs',['run_' char(datetime('now','Format','yyyyMMdd_HHmmss_SSS'))]);
end
result = cxr.pipeline(dataDir,outputDir,false);
end
