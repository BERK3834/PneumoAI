function e=environment(architectures)
v=ver; names=string({v.Name});
e=struct('MatlabVersion',version,'DeepLearningInstalled',any(names=="Deep Learning Toolbox"), ...
    'ImageProcessingInstalled',any(names=="Image Processing Toolbox"), ...
    'ParallelComputingInstalled',any(names=="Parallel Computing Toolbox"), ...
    'GPUAvailable',false,'GPUStatus',"not_checked_toolbox_missing",'Networks',struct([]),'TrainingPerformed',false);
if e.ParallelComputingInstalled
    try
        e.AvailableGPUCount=gpuDeviceCount('available'); e.GPUAvailable=e.AvailableGPUCount>0;
        e.GPUStatus="checked";
    catch err
        e.GPUError=string(err.message);
        e.GPUStatus="check_failed";
    end
end
for k=1:numel(architectures)
    name=string(architectures(k)); loaded=false; message=""; id="";
    try
        net=imagePretrainedNetwork(name,NumClasses=3);
        assert(isequal(net.Layers(1).InputSize,[224 224 3]),'p3:InputSize','Unexpected model input size.');
        loaded=true;
        clear net;
    catch err
        message=string(err.message); id=string(err.identifier);
    end
    entry=struct('Name',name,'PretrainedWeightsLoaded',loaded,'ErrorIdentifier',id,'Message',message);
    if k==1, e.Networks=entry; else, e.Networks(k)=entry; end
end
e.CPUReady=e.DeepLearningInstalled && e.ImageProcessingInstalled && all([e.Networks.PretrainedWeightsLoaded]);
e.GPUReady=e.CPUReady && e.GPUAvailable;
end
