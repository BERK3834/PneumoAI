function verify_statistics_v31(pilotFolder,out)
assert(~isempty(ver('stats')) && license('test','Statistics_Toolbox'),'p31:Stats','Statistics Toolbox is unavailable.');
run_v31_tests;
assert(~isfolder(out),'p31:Exists','Use a new output directory.'); mkdir(out);
tr=readRows(fullfile(pilotFolder,'training_rows.csv')); va=readRows(fullfile(pilotFolder,'validation_rows.csv'));
assert(all(tr.Split=="train") && all(va.Split=="validation"));
c=p31.defaults; [bundle,metrics]=p31.svm(tr,va,c);
bundle.CodeHash=p31.codehash; bundle.Version='3.1-r2'; bundle.Mode="pilot";
save(fullfile(out,'svm_model.mat'),'bundle','-v7.3');
r=predict_v31(fullfile(out,'svm_model.mat'),va.Path(1));
[~,a]=p31.input(va.Path(1),"enhanced",va.PixelHash(1)); x=p31.features(a);
x=(x(bundle.Keep)-bundle.Mu(bundle.Keep))./bundle.SD(bundle.Keep);
[~,scores]=predict(bundle.Model,x); [~,ix]=ismember(c.Classes,string(bundle.Model.ClassNames));
assert(max(abs(scores(ix)-r.Scores))<1e-10);
p3.put(fullfile(out,'validation_metrics.json'),metrics);
p3.put(fullfile(out,'summary.json'),struct('StatisticsInstalled',true,'SyntheticTestsPassed',true, ...
 'RealSVMPilotPassed',true,'TrainingRows',height(tr),'ValidationRows',height(va),'TestImages',0,'SavedPredictionVerified',true));
p3.put(fullfile(out,'STATUS.txt'),'COMPLETED: Statistics and SVM pilot verified; full experiment pending');
fprintf('PASS Statistics installation, synthetic tests, real SVM pilot and saved prediction.\n');
end
function T=readRows(p)
o=detectImportOptions(p,'Delimiter',',','TextType','string');
o=setvartype(o,{'Path','Class','Split','PixelHash'},'string'); T=readtable(p,o);
end
