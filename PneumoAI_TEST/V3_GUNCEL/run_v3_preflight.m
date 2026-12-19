function result=run_v3_preflight(v2Output,v21Output,outputDir)
% Read-only data/environment inspection; no installation, training or downloads.
code=string(fileparts(mfilename('fullpath')));
out=p3.new_output(outputDir,[string(v2Output),string(v21Output),code]);
d=p3.load_data(v2Output,v21Output);
mkdir(out); p3.put(fullfile(out,'STATUS.txt'),'RUNNING');
try
    result=p3.environment(["resnet18","resnet50"]);
    result.Accepted=height(d.Table); result.Counts=d.Counts; result.Classes=d.Classes;
    result.CountRows=["train","validation","test"]; result.ExistingPNGPathsChecked=numel(d.Paths);
    result.ManifestSHA256=d.ManifestSHA256; result.V21SummarySHA256=d.V21SummarySHA256;
    result.OriginalTest=sum(d.Table.Split=="test"); result.DeduplicatedTest=numel(d.DedupTestPaths);
    result.PixelRevalidation=false;
    % Decode a training example from each preprocessing column only.
    ix=find(d.Table.Split=="train",1);
    for m=1:3, p3.read_png(d.Paths(ix,m)); end
    result.TrainingPNGFormatSamples=3;
    p3.put(fullfile(out,'preflight.json'),result);
    if result.GPUReady
        status='READY_GPU: pretrained weights loaded; no training performed.';
    elseif result.CPUReady
        status='READY_CPU_ONLY: GPU prerequisites missing; CPU training requires explicit cpu argument.';
    else
        status='SETUP_REQUIRED: inspect preflight.json and KURULUM_TR.md; no training performed.';
    end
    p3.put(fullfile(out,'STATUS.txt'),status);
    fprintf('V3 PREFLIGHT | %s\nOutput: %s\n',status,out);
catch err
    p3.put(fullfile(out,'STATUS.txt'),"FAILED: "+string(err.identifier)+" "+string(err.message)); rethrow(err);
end
end
