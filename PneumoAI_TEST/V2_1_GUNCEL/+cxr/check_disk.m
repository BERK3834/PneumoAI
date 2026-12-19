function info=check_disk(outputPath,count,targetSize,reserveBytes,availableOverride)
% Conservative PNG capacity estimate, not a promise against concurrent usage.
if nargin<4, reserveBytes=2*1024^3; end
validateattributes(count,{'numeric'},{'scalar','integer','nonnegative','finite'});
validateattributes(targetSize,{'numeric'},{'scalar','integer','positive','finite'});
validateattributes(reserveBytes,{'numeric'},{'scalar','nonnegative','finite'});
parent=char(java.io.File(char(outputPath)).getCanonicalPath());
while ~isfolder(parent)
    next=fileparts(parent); assert(~strcmp(next,parent) && ~isempty(next),'cxr:Disk','Cannot locate output volume.'); parent=next;
end
available=double(java.io.File(parent).getUsableSpace());
if nargin>=5, available=availableOverride; end % Controlled low-disk unit tests only.
validateattributes(available,{'numeric'},{'scalar','nonnegative','finite'});
estimate=double(count)*3*(double(targetSize)^2*2*1.1+65536)+64*1024^2;
info=struct('AvailableBytes',available,'EstimatedOutputBytes',estimate, ...
    'ReserveBytes',reserveBytes,'RequiredBytes',estimate+reserveBytes,'VolumeParent',parent);
assert(available>=info.RequiredBytes,'cxr:LowDisk', ...
    'Disk space insufficient: %.2f GiB free; %.2f GiB required including reserve. No production started for this check.', ...
    available/1024^3,info.RequiredBytes/1024^3);
end
