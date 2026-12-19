function cfg = pneumo_config()
% PNEUMO_CONFIG Default reproducible preprocessing configuration.
root = fileparts(mfilename('fullpath'));
cfg.DatasetDir = fullfile(root, 'dataset');
cfg.OutputDir = fullfile(root, 'outputs');
cfg.Variants = ["baseline", "clahe"];
cfg.TargetSize = [224 224];
cfg.ValidationFraction = 0.20;
cfg.Seed = 42;
cfg.ClipLimit = 0.01;
cfg.NumTiles = [8 8];
cfg.GaussianSigma = 0.5;
cfg.ExamplesPerClass = 2;
cfg.NearDuplicateDistance = 4; % 64-bit dHash candidates, never auto-delete
end
