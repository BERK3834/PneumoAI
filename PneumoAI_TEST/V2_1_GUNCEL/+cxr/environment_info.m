function e=environment_info()
% Inventory only: no training, installation, download or GPU reset.
e=struct('MatlabVersion',version,'Computer',computer,'Toolboxes',ver, ...
    'DeepLearningLicense',logical(license('test','Neural_Network_Toolbox')), ...
    'ParallelComputingLicense',logical(license('test','Distrib_Computing_Toolbox')), ...
    'ImageProcessingLicense',logical(license('test','Image_Toolbox')), ...
    'Resnet18Function',string(which('resnet18')), ...
    'ImagePretrainedNetworkFunction',string(which('imagePretrainedNetwork')), ...
    'ModelWeightsLoaded',false,'ModelTrained',false);
names=string({e.Toolboxes.Name});
e.DeepLearningInstalled=any(names=="Deep Learning Toolbox");
e.ParallelComputingInstalled=any(names=="Parallel Computing Toolbox");
e.ImageProcessingInstalled=any(names=="Image Processing Toolbox");
try
    addons=matlab.addons.installedAddons;
    e.ResnetAddons=table2struct(addons(contains(lower(string(addons.Name)),'resnet'),:));
catch err
    e.AddonInventoryError=string(err.identifier);
end
try
    [~,systemMemory]=memory;
    e.PhysicalMemoryBytes=systemMemory.PhysicalMemory.Total;
    e.AvailableMemoryBytes=systemMemory.PhysicalMemory.Available;
catch err
    e.MemoryInventoryError=string(err.identifier);
end
e.AvailableGPUCount=NaN; e.GPUs=struct([]); e.GPUInventoryStatus="not_checked";
if ~e.ParallelComputingInstalled
    e.GPUInventoryStatus="unavailable_parallel_toolbox";
elseif e.ParallelComputingLicense && exist('gpuDeviceCount','file')
    try
        e.AvailableGPUCount=gpuDeviceCount('available');
        e.DetectedGPUCount=gpuDeviceCount('all');
        e.GPUInventoryStatus="checked";
    catch err
        e.GPUInventoryError=string(err.identifier);
        e.GPUInventoryStatus="failed";
    end
end
e.Limitation="License presence and installed files do not prove a training run or loaded pretrained weights.";
end
