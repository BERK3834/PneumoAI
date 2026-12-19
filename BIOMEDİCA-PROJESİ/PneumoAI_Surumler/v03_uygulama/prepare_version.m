function summary = prepare_version(datasetDir)
% Version 1: keep original test set and create train/validation artifacts.
root = fileparts(mfilename('fullpath')); addpath(root);
if nargin == 0
    datasetDir = fullfile(getenv('USERPROFILE'),'Desktop', ...
        'PneumoAI_Preprocessing_MATLAB','PneumoAI_MATLAB','dataset','v6');
end
cfg = pneumo_config();
cfg.DatasetDir = datasetDir;
cfg.OutputDir = fullfile(fileparts(root),'ortak','preprocessed_v1');
cfg.Variants = ["baseline","clahe","clahe_gaussian"];
summary = preprocess_pneumo(cfg);
end
