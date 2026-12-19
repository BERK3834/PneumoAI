function result = analyze_image(path,bundle)
% Local inference; no upload, no diagnostic conclusion, no automatic saving.
[gray,~] = pneumo.read_image(path);
assert(min(size(gray)) >= 16 && std(double(gray(:))) > 1e-6, ...
    'Pneumo:UnusableImage','Image is too small or constant; cannot analyze.');
selected = bundle.Models{bundle.SelectedIndex};
cfg = selected.PreprocessConfig;
scores = zeros(1,numel(bundle.Models)); previews = cell(size(scores));
for i=1:numel(bundle.Models)
    model = bundle.Models{i};
    previews{i} = pneumo.transform(gray,model.Variant,model.PreprocessConfig);
    scores(i) = pneumo.predict_image(model,previews{i});
end
image = previews{bundle.SelectedIndex}; s = scores(bundle.SelectedIndex);
quality = struct('height',size(gray,1),'width',size(gray,2), ...
    'brightness',mean(double(gray(:))),'contrast',std(double(gray(:))));
warnings = strings(0,1);
if min(size(gray)) < 128, warnings(end+1) = "Düşük çözünürlük: ayrıntılar kaybolabilir."; end
if quality.contrast < 0.03, warnings(end+1) = "Düşük teknik kontrast."; end
if quality.brightness < 0.08 || quality.brightness > 0.92
    warnings(end+1) = "Çok koyu veya çok açık görüntü.";
end
% Occlusion: signed pneumonia-score change for a 4x4 grid, not segmentation.
map = zeros(4,4); h = size(image,1); w = size(image,2);
edgesY = round(linspace(1,h+1,5)); edgesX = round(linspace(1,w+1,5));
for row=1:4
    for col=1:4
        changed = image;
        changed(edgesY(row):edgesY(row+1)-1,edgesX(col):edgesX(col+1)-1) = mean(image(:));
        map(row,col) = s-pneumo.predict_image(selected,changed);
    end
end
% Technical sensitivity experiment, not calibrated uncertainty estimation.
perturbed = zeros(1,2);
for k=1:2
    delta = (2*k-3)*0.03;
    modified = min(max(gray+delta,0),1);
    modified = pneumo.transform(modified,selected.Variant,cfg);
    perturbed(k) = pneumo.predict_image(selected,modified);
end
unstable = max(abs(perturbed-s)) > 0.15;
if unstable, warnings(end+1) = "Küçük parlaklık değişiminde model skoru belirgin değişiyor."; end
if s >= 0.4 && s <= 0.6
    decision = "Kararsız aralık — yorum için uygun değil";
elseif s > 0.5
    decision = "Model, Pneumonia sınıfına daha yakın buldu";
else
    decision = "Model, Normal sınıfına daha yakın buldu";
end
if ~isempty(warnings), decision = decision + " | teknik uyarı var"; end
result = struct('SourceFile',string(path),'ModelVersion',bundle.Version, ...
    'SelectedVariant',bundle.SelectedVariant,'PneumoniaScore',s, ...
    'VariantScores',scores,'Decision',decision,'Quality',quality, ...
    'Warnings',warnings,'BrightnessScores',perturbed,'Occlusion',map, ...
    'OriginalGray',gray,'Previews',{previews}, ...
    'Explanation',"Bu skor hastalık olasılığı değildir. Normal sonucu zatürreyi dışlamaz; Pneumonia sonucu tanı koymaz.", ...
    'InputLimitation',"Yalnız göğüs röntgeni için araştırma demosudur; görüntü türünü otomatik doğrulayamaz.");
if isfield(selected,'Network')
    result.GradCAM = gradCAM(selected.Network,image,2, ...
        'FeatureLayer','features','ReductionLayer','logits');
    result.GradCAM = double(result.GradCAM);
    result.GradCAMNote = 'Pneumonia score influence, not lesion segmentation or diagnosis.';
end
end
