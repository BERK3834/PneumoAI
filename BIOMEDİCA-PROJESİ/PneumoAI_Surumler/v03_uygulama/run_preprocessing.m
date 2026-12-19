% Veri setini dataset klasorune acin, sonra bu scripti calistirin.
projectRoot = fileparts(mfilename('fullpath'));
addpath(projectRoot);
cfg = pneumo_config();
% cfg.Variants = ["baseline", "clahe", "clahe_gaussian"];
summary = preprocess_pneumo(cfg);
disp(summary);
