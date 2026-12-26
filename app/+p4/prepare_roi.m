function [x,a,fmask,meta]=prepare_roi(g,mask,box,ok)
% Same locked preprocessing used by E's one-time evaluation.
[x,a,fmask]=v6_test_inputs(g,mask,box,ok);
if ~ok,box=[1 1 size(g,2) size(g,1)];end
sz=max(1,round([box(4)-box(2)+1,box(3)-box(1)+1]*224/max([box(4)-box(2)+1,box(3)-box(1)+1])));
meta=struct('Fallback',~ok,'Box',box,'ResizedSize',sz,'Row',floor((224-sz(1))/2)+1,'Column',floor((224-sz(2))/2)+1,'BoxConvention','[x1 y1 x2 y2], inclusive, 1-based original coordinates');
end
