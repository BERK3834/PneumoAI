function result=run_v3(v2Output,v21Output,outputDir,mode,execution)
% Pilot: no test image access. Full: validation selection, then locked test.
if nargin<4, mode="pilot"; end
if nargin<5, execution="gpu"; end
cfg=p3.config(string(mode),string(execution));
code=string(fileparts(mfilename('fullpath')));
out=p3.new_output(outputDir,[string(v2Output),string(v21Output),code]);
d=p3.load_data(v2Output,v21Output);
parent=char(fileparts(out));
while ~isfolder(parent)
    next=fileparts(parent);
    assert(~strcmp(next,parent) && ~isempty(next),'p3:Disk','Output volume is unavailable.');
    parent=next;
end
assert(double(java.io.File(parent).getUsableSpace())>=3*1024^3,'p3:Disk','Keep at least 3 GiB free for models and reports.');
mkdir(out); p3.put(fullfile(out,'STATUS.txt'),'RUNNING');
try
    env=p3.environment(cfg.Architectures); p3.put(fullfile(out,'environment.json'),env);
    assert(env.CPUReady,'p3:Setup','Pretrained weights/toolboxes missing. See environment.json and KURULUM_TR.md.');
    if execution=="gpu"
        assert(env.GPUReady,'p3:GPU','GPU not ready. Install/check Parallel Computing Toolbox or explicitly choose cpu (slow).');
    end
    result=p3.execute(d,out,cfg,code,@(name) imagePretrainedNetwork(name,NumClasses=3));
catch err
    p3.put(fullfile(out,'STATUS.txt'),"FAILED: "+string(err.identifier)+" "+string(err.message)); rethrow(err);
end
end
