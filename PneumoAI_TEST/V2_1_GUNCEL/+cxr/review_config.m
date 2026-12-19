function c=review_config(path,sourceMax)
c=jsondecode(fileread(path));
names={'DHashMax','PHashMax','SSIMMinimum','NCCMinimum'};
assert(all(isfield(c,names)),'cxr:Config','Missing configuration field.');
validateattributes(c.DHashMax,{'numeric'},{'scalar','integer','>=',0,'<=',64});
validateattributes(c.PHashMax,{'numeric'},{'scalar','integer','>=',0,'<=',64});
validateattributes(c.SSIMMinimum,{'numeric'},{'scalar','finite','>=',0,'<=',1});
validateattributes(c.NCCMinimum,{'numeric'},{'scalar','finite','>=',-1,'<=',1});
assert(c.DHashMax<=sourceMax,'cxr:CandidateCoverage', ...
    'Requested dHash threshold exceeds the source candidate coverage (%g). Regenerate candidates first.',sourceMax);
end
