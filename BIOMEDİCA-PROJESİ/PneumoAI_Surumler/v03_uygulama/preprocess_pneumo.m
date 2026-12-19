function summary = preprocess_pneumo(cfg)
% PREPROCESS_PNEUMO Audit, stratified split, and image preprocessing.
% Never mutates sources or reuses an existing output directory.
if nargin == 0, cfg = pneumo_config(); end
% Keep verLessThan for R2021a compatibility (newer release API is unavailable there).
assert(~verLessThan('matlab','9.10'),'Pneumo:Version','MATLAB R2021a or later required.'); %#ok<VERLESSMATLAB>
assert(license('test','image_toolbox') && exist('adapthisteq','file') == 2, ...
    'Pneumo:Toolbox','Image Processing Toolbox required.');
assert(usejava('jvm'),'Pneumo:JVM','MATLAB JVM is required for SHA-256.');
cfg.DatasetDir = char(java.io.File(char(cfg.DatasetDir)).getCanonicalPath());
cfg.OutputDir = char(java.io.File(char(cfg.OutputDir)).getCanonicalPath());
assert(isfolder(cfg.DatasetDir),'Pneumo:Dataset','Dataset directory not found.');
ds = lower(string(cfg.DatasetDir)); out = lower(string(cfg.OutputDir));
assert(~(ds == out || startsWith(out,ds+filesep) || startsWith(ds,out+filesep)), ...
    'Pneumo:Overlap','Dataset and output paths must be separate, non-nested directories.');
assert(~isfolder(cfg.OutputDir) && ~isfile(cfg.OutputDir), ...
    'Pneumo:OutputExists','Output already exists. Choose a new OutputDir; no files were overwritten.');
cfg.Variants = string(cfg.Variants(:)).';
assert(~isempty(cfg.Variants) && all(ismember(cfg.Variants,["baseline","clahe","clahe_gaussian"])) ...
    && numel(unique(cfg.Variants)) == numel(cfg.Variants),'Pneumo:Variant','Invalid or repeated variants.');
validateattributes(cfg.TargetSize,{'numeric'},{'row','numel',2,'integer','positive','finite'});
validateattributes(cfg.ValidationFraction,{'numeric'},{'scalar','>',0,'<',1});
validateattributes(cfg.Seed,{'numeric'},{'scalar','integer','nonnegative','<=',2^32-1});
validateattributes(cfg.ClipLimit,{'numeric'},{'scalar','>=',0,'<=',1});
validateattributes(cfg.NumTiles,{'numeric'},{'row','numel',2,'integer','>=',2});
validateattributes(cfg.GaussianSigma,{'numeric'},{'scalar','positive','finite'});
validateattributes(cfg.ExamplesPerClass,{'numeric'},{'scalar','integer','nonnegative'});
validateattributes(cfg.NearDuplicateDistance,{'numeric'},{'scalar','integer','>=',0,'<=',64});
mkdir(cfg.OutputDir);
summary = struct('status','running','matlab_version',version, ...
    'created_at',char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), ...
    'config',cfg,'patient_independence','unknown; image-level split only');
pneumo.write_json(fullfile(cfg.OutputDir,'summary.json'),summary);
try
    summary = run_pipeline(cfg,summary);
catch err
    summary.status = 'failed';
    summary.error_identifier = err.identifier;
    summary.error_message = err.message;
    pneumo.write_json(fullfile(cfg.OutputDir,'summary.json'),summary);
    rethrow(err);
end
end

function summary = run_pipeline(cfg,summary)
[audit,fingerprints] = pneumo.scan(cfg.DatasetDir);
ok = find(audit.Status == "ok");
duplicates = table('Size',[0 5],'VariableTypes',repmat({'string'},1,5), ...
    'VariableNames',{'SourceA','SourceB','PixelSHA256','Kind','CrossOriginalSplit'});
if ~isempty(ok)
    [hashes,~,group] = unique(audit.PixelSHA256(ok));
    for g = 1:numel(hashes)
        members = ok(group == g);
        if numel(members) < 2, continue; end
        kind = "exact_duplicate";
        if numel(unique(audit.Class(members))) > 1, kind = "label_conflict"; end
        audit.Status(members) = kind;
        for j = 2:numel(members)
            a = members(1); b = members(j);
            duplicates(end+1,:) = {audit.RelativePath(a),audit.RelativePath(b),hashes(g),kind, ...
                string(audit.OriginalSplit(a) ~= audit.OriginalSplit(b))}; %#ok<AGROW>
        end
    end
end
writetable(audit,fullfile(cfg.OutputDir,'audit.csv'));
writetable(duplicates,fullfile(cfg.OutputDir,'duplicates.csv'));
assert(~isempty(ok),'Pneumo:EmptyDataset','No readable labeled images. See audit.csv and README.');
assert(all(ismember(audit.Status,["ok","ignored_non_image"])), ...
    'Pneumo:AuditBlocked','Corrupt, duplicate, conflicting or incorrectly located images found. See audit.csv. Sources unchanged.');
manifest = audit(ok,{'SourcePath','RelativePath','OriginalSplit','Class','FileSHA256','PixelSHA256','Height','Width'});
manifest.ID = compose("img_%06d",(1:height(manifest)).');
manifest.Label = double(manifest.Class == "pneumonia");
manifest.Split = manifest.OriginalSplit;
state = rng; cleanup = onCleanup(@() rng(state));
rng(cfg.Seed,'twister');
for cls = ["normal","pneumonia"]
    rows = find(manifest.OriginalSplit == "training" & manifest.Class == cls);
    assert(numel(rows) >= 2,'Pneumo:SmallClass','Each training class needs at least two images.');
    assert(any(manifest.OriginalSplit == "test" & manifest.Class == cls), ...
        'Pneumo:MissingTest','Each class must have original test images.');
    nval = min(numel(rows)-1,max(1,round(numel(rows)*cfg.ValidationFraction)));
    order = randperm(numel(rows));
    manifest.Split(rows(order(1:nval))) = "validation";
end
assert(all(manifest.Split(manifest.OriginalSplit == "test") == "test"));
writetable(manifest,fullfile(cfg.OutputDir,'manifest.csv'));
near = table('Size',[0 5],'VariableTypes',{'string','string','double','logical','logical'}, ...
    'VariableNames',{'IDA','IDB','HammingDistance','CrossFinalSplit','DifferentLabel'});
for i = 1:numel(ok)-1
    distances = sum(xor(fingerprints(ok(i),:),fingerprints(ok(i+1:end),:)),2);
    matches = find(distances <= cfg.NearDuplicateDistance);
    for k = matches.'
        j = i+k;
        near(end+1,:) = {manifest.ID(i),manifest.ID(j),distances(k), ...
            manifest.Split(i) ~= manifest.Split(j),manifest.Label(i) ~= manifest.Label(j)}; %#ok<AGROW>
    end
end
writetable(near,fullfile(cfg.OutputDir,'near_duplicate_candidates.csv'));
artifacts = table('Size',[0 9],'VariableTypes', ...
    {'string','string','string','string','string','double','double','double','double'}, ...
    'VariableNames',{'ID','Variant','Split','MatPath','PngPath','ResizedHeight','ResizedWidth','PadTop','PadLeft'});
exampleIndices = [];
for cls = ["normal","pneumonia"]
    rows = find(manifest.Split == "training" & manifest.Class == cls);
    exampleIndices = [exampleIndices; rows(1:min(numel(rows),cfg.ExamplesPerClass))]; %#ok<AGROW>
end
exampleDir = fullfile(cfg.OutputDir,'examples'); mkdir(exampleDir);
for i = 1:height(manifest)
    if mod(i,100) == 0, fprintf('Preprocessing: %d / %d\n',i,height(manifest)); end
    assert(pneumo.file_hash(manifest.SourcePath(i)) == manifest.FileSHA256(i), ...
        'Pneumo:SourceChanged','Source changed after audit. Start again with a new output directory.');
    gray = pneumo.read_image(manifest.SourcePath(i));
    if ismember(i,exampleIndices)
        imwrite(im2uint16(gray),fullfile(exampleDir,manifest.ID(i)+"_before.png"));
        panel = pneumo.transform(gray,"baseline",cfg);
    end
    for variant = cfg.Variants
        [image,geometry] = pneumo.transform(gray,variant,cfg);
        relative = fullfile(variant,manifest.Split(i),manifest.Class(i));
        folder = fullfile(cfg.OutputDir,relative);
        if ~isfolder(folder), mkdir(folder); end
        matPath = fullfile(relative,manifest.ID(i)+".mat");
        pngPath = fullfile(relative,manifest.ID(i)+".png");
        label = manifest.Label(i);
        metadata = table2struct(manifest(i,:));
        metadata.Variant = variant;
        save(fullfile(cfg.OutputDir,matPath),'image','label','metadata');
        imwrite(im2uint16(image),fullfile(cfg.OutputDir,pngPath));
        artifacts(end+1,:) = {manifest.ID(i),variant,manifest.Split(i),matPath,pngPath, ...
            geometry(1),geometry(2),geometry(3),geometry(4)}; %#ok<AGROW>
        if ismember(i,exampleIndices), panel = [panel image]; end %#ok<AGROW>
    end
    if ismember(i,exampleIndices)
        imwrite(im2uint16(panel),fullfile(exampleDir,manifest.ID(i)+"_comparison.png"));
    end
end
writetable(artifacts,fullfile(cfg.OutputDir,'artifacts.csv'));
summary.status = 'complete';
summary.discovered_files = height(audit);
summary.ignored_non_images = sum(audit.Status == "ignored_non_image");
summary.accepted_images = height(manifest);
summary.near_duplicate_pairs = height(near);
summary.near_duplicate_cross_split_pairs = sum(near.CrossFinalSplit);
summary.counts = struct();
for split = ["training","validation","test"]
    for cls = ["normal","pneumonia"]
        summary.counts.(char(split)).(char(cls)) = sum(manifest.Split == split & manifest.Class == cls);
    end
end
summary.original_counts = struct();
for split = ["training","test"]
    for cls = ["normal","pneumonia"]
        summary.original_counts.(char(split)).(char(cls)) = sum(manifest.OriginalSplit == split & manifest.Class == cls);
    end
end
summary.example_columns = ["baseline reference (resized/padded)", cfg.Variants];
summary.normalization = 'single [0,1], storage-type scaling; no dataset-fitted statistics';
summary.duplicate_policy = 'fail on exact duplicate, label conflict, corrupt or invalid image layout';
summary.split_note = 'Custom MATLAB stratified split; not the publisher benchmark_splits.csv';
summary.matlab_toolboxes = ver;
pneumo.write_json(fullfile(cfg.OutputDir,'summary.json'),summary);
fprintf('Completed: %d images. Output: %s\n',height(manifest),cfg.OutputDir);
end
