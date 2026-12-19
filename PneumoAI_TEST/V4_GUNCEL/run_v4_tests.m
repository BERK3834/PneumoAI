function run_v4_tests(out)
root=fileparts(mfilename('fullpath')); assert(~isfolder(out),'p4:Exists','Use a new output folder.'); mkdir(out);
path=fullfile(root,'models','selected_model.mat'); b=p4.load_model(path);
pilot='C:/Users/ASUS/Documents/ChatGPT/BIOMEDICA-PROJESI'; %#ok<NASGU>
% Select a validation image from the trained model configuration's raw root.
T=readtable(fullfile(b.Config.V2,'manifest_processed.csv'),'TextType','string','Delimiter',',');
row=find(T.Status=="ok" & T.Split=="validation",1); image=fullfile(b.Config.Raw,T.Path(row));
r=p4.analyze(b,image,true); assert(r.HeatmapStatus=="completed",char(r.HeatmapStatus));
assert(isequal(size(r.Original),size(r.Heatmap)) && all(isfinite(r.Heatmap),'all'));
x=p31.input(image,b.Method); scores=double(gather(extractdata(predict(b.Net,dlarray(x,'SSCB'))))); scores=scores(:)';
assert(max(abs(scores-r.Scores))<1e-6 && ~r.MaskUsedForPrediction);
p4.export_result(r,fullfile(out,'sample_export'));
s=jsondecode(fileread(fullfile(out,'sample_export','prediction.json'))); assert(abs(sum(s.Scores)-1)<1e-4);
assert(isfile(fullfile(out,'sample_export','gradcam_overlay.png')));
try, p4.export_result(r,fullfile(out,'sample_export')); error('test:Expected','Expected overwrite rejection');
catch err, assert(strcmp(err.identifier,'p4:Exists')); end
bad=fullfile(out,'broken.png'); fid=fopen(bad,'w'); fprintf(fid,'broken image'); fclose(fid);
failed=false; try,p4.analyze(b,bad,false);catch,failed=true;end;assert(failed);
invalid=b; invalid.CodeHash="invalid"; failed=false;try,p4.analyze(invalid,image,false);catch err,failed=strcmp(err.identifier,'p4:Hash');end;assert(failed);
fig=pneumo_app(path,'off'); assert(strcmp(fig.Visible,'off')); close(fig);
p3.put(fullfile(out,'summary.json'),struct('Passed',true,'ModelSHA256',b.ModelSHA256, ...
 'PredictionEquality',true,'GradCAM',true,'Export',true,'BadImageRejected',true,'HashMismatchRejected',true, ...
 'HiddenUIConstruction',true,'ManualInteractionTested',false,'ReferenceMasksCompleted',false));
fprintf('PASS V4: real model prediction, Grad-CAM mapping, export, guards and hidden UI construction.\n');
end
