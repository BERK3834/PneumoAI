function d=describe(key,r,lang)
s=p5.strings(lang);key=string(key);
if key=="E"
 d.ModelName=s.modelE;d.Method=s.roi;d.Note=s.roiReady;d.Geometry=s.roiGeometry;
 if ~isempty(r),if r.Metadata.Fallback,d.Note=s.roiFallback;else,d.Note=s.roiFound;end,end
else
 d.ModelName=s.modelD;d.Method=s.full;d.Note=s.fullNote;d.Geometry=s.crop;
 if ~isempty(r),if r.ExploratoryValid,d.Note=s.found;else,d.Note=s.notFound;end,end
end
d.Decision=s.priorSelection;d.Crop=s.cropPending;
if ~isempty(r),d.Crop=[s.box ': ' mat2str(r.CropBox)];end
end
