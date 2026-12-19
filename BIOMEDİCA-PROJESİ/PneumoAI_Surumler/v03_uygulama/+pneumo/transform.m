function [image, geometry] = transform(gray, variant, cfg)
% CLAHE/filter only real image content; pad afterwards with exact zeros.
% JSON decodes numeric vectors as columns; normalize configuration shape.
cfg.TargetSize = reshape(cfg.TargetSize,1,[]);
cfg.NumTiles = reshape(cfg.NumTiles,1,[]);
scale = min(cfg.TargetSize ./ [size(gray,1) size(gray,2)]);
newSize = min(cfg.TargetSize, max([1 1],round([size(gray,1) size(gray,2)] * scale)));
content = imresize(gray,newSize,'bicubic','Antialiasing',true);
content = min(max(content,0),1); % bicubic interpolation can overshoot
switch string(variant)
    case "baseline"
    case {"clahe", "clahe_gaussian"}
        assert(all(newSize >= cfg.NumTiles), 'Pneumo:TinyImage', ...
            'Resized image is smaller than CLAHE tile grid.');
        content = adapthisteq(content,'NumTiles',cfg.NumTiles, ...
            'ClipLimit',cfg.ClipLimit,'Distribution','uniform');
        if string(variant) == "clahe_gaussian"
            content = imgaussfilt(content,cfg.GaussianSigma,'Padding','replicate');
        end
    otherwise
        error('Pneumo:Variant','Unknown variant.');
end
offset = floor((cfg.TargetSize-newSize)/2);
image = zeros(cfg.TargetSize,'single');
image(offset(1)+(1:newSize(1)),offset(2)+(1:newSize(2))) = single(min(max(content,0),1));
geometry = [newSize offset]; % resized height,width,pad top,left
end
