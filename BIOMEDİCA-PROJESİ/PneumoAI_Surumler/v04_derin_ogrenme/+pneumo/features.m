function x = features(image)
% Explicit baseline features, not a neural network or clinical biomarker.
image = double(image);
small = imresize(image,[16 16],'bilinear');
[gx,gy] = imgradientxy(image,'sobel');
gradient = imresize(hypot(gx,gy),[8 8],'bilinear');
h = imhist(image,16); h = h / numel(image);
x = [small(:); gradient(:); h(:); mean(image(:)); std(image(:))].';
assert(all(isfinite(x)),'Pneumo:Features','Invalid feature values.');
end
