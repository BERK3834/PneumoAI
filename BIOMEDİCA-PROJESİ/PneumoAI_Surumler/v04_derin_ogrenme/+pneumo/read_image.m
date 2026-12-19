function [gray, rgb] = read_image(path)
% Decode a single frame, apply EXIF orientation, normalize by storage type.
info = imfinfo(path);
assert(isscalar(info), 'Pneumo:MultiFrame', 'Multi-frame image unsupported.');
[a, map, alpha] = imread(path);
assert(isempty(alpha) || all(alpha(:) == intmax(class(alpha))), ...
    'Pneumo:Alpha', 'Non-opaque alpha channel requires review.');
if ~isempty(map)
    a = ind2rgb(a, map);
end
assert(~isempty(a) && ndims(a) <= 3, 'Pneumo:Shape', 'Invalid image dimensions.');
assert(size(a,3) == 1 || size(a,3) == 3, 'Pneumo:Channels', 'Expected grayscale or RGB.');
if isinteger(a)
    assert(isa(a,'uint8') || isa(a,'uint16'), 'Pneumo:Type', 'Unsupported integer image type.');
end
a = im2single(a);
assert(all(isfinite(a(:))) && all(a(:) >= 0 & a(:) <= 1), ...
    'Pneumo:Range', 'Image pixels must be finite and within [0,1].');
orientation = 1;
if isfield(info,'Orientation')
    orientation = double(info.Orientation);
end
switch orientation
    case 1
    case 2, a = fliplr(a);
    case 3, a = rot90(a,2);
    case 4, a = flipud(a);
    case 5, a = permute(a,[2 1 3]);
    case 6, a = rot90(a,-1);
    case 7, a = rot90(permute(a,[2 1 3]),2);
    case 8, a = rot90(a,1);
    otherwise, error('Pneumo:Orientation','Unknown EXIF orientation.');
end
if size(a,3) == 3
    rgb = a;
    gray = rgb2gray(a);
else
    gray = a;
    rgb = repmat(a,1,1,3);
end
end
