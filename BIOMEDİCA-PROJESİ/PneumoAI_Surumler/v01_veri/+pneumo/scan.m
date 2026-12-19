function [audit, fingerprints] = scan(datasetDir)
files = dir(fullfile(datasetDir,'**','*'));
files = files(~[files.isdir]);
paths = string(fullfile({files.folder},{files.name})).';
paths = sort(paths);
n = numel(paths);
audit = table(paths,strings(n,1),strings(n,1),strings(n,1), ...
    strings(n,1),strings(n,1),strings(n,1),zeros(n,1),zeros(n,1), ...
    'VariableNames',{'SourcePath','RelativePath','OriginalSplit','Class', ...
    'Status','FileSHA256','PixelSHA256','Height','Width'});
audit.Message = strings(n,1);
fingerprints = false(n,64);
for i = 1:n
    if mod(i,100) == 0, fprintf('Audit: %d / %d\n',i,n); end
    rel = extractAfter(paths(i),strlength(string(datasetDir))+1);
    audit.RelativePath(i) = replace(rel,string(filesep),"/");
    [parent,~,ext] = fileparts(rel);
    if ~ismember(lower(string(ext)),[".jpg",".jpeg",".png",".bmp",".tif",".tiff"])
        audit.Status(i) = "ignored_non_image";
        continue;
    end
    parts = lower(split(replace(string(parent),"\","/"),"/"));
    splits = unique(parts(ismember(parts,["train","training","test","testing"])));
    classes = unique(parts(ismember(parts,["normal","pneumonia"])));
    if numel(splits) ~= 1 || numel(classes) ~= 1
        audit.Status(i) = "invalid_layout";
        audit.Message(i) = "Expected one train/training/test/testing and one Normal/Pneumonia directory.";
        continue;
    end
    if ismember(splits,["train","training"])
        audit.OriginalSplit(i) = "training";
    else
        audit.OriginalSplit(i) = "test";
    end
    audit.Class(i) = classes;
    try
        audit.FileSHA256(i) = pneumo.file_hash(paths(i));
        [gray,rgb] = pneumo.read_image(paths(i));
        audit.Height(i) = size(gray,1);
        audit.Width(i) = size(gray,2);
        % Canonical normalized RGB single pixels plus dimensions (MATLAB order).
        header = unicode2native(sprintf('%d,%d,3|',size(rgb,1),size(rgb,2)),'UTF-8');
        audit.PixelSHA256(i) = pneumo.hash_bytes([uint8(header(:)); typecast(rgb(:),'uint8')]);
        tiny = imresize(gray,[8 9]);
        bits = tiny(:,2:9) > tiny(:,1:8);
        fingerprints(i,:) = bits(:).';
        audit.Status(i) = "ok";
    catch err
        audit.Status(i) = "unreadable_or_unsupported";
        audit.Message(i) = string(err.identifier) + ": " + string(err.message);
    end
end
end
