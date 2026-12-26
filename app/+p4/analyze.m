function r=analyze(b,path,explain)
if nargin<3,explain=true;end
g=cxr.read_image(path);[mask,box,ok]=segment_learned_v6(g);
if b.ModelKey=="E"
 [x,a,fmask,meta]=p4.prepare_roi(g,mask,box,ok);features=roi_features_v6(a,fmask);displayInput=a;
else
 assert(isequal(b.CodeHash,p31.codehash),'p4:Hash','D preprocessing changed.');
 [x,a,meta]=p31.input(path,"baseline");sz=size(a);meta.ResizedSize=sz;meta.Row=floor((224-sz(1))/2)+1;meta.Column=floor((224-sz(2))/2)+1;
 meta.BoxConvention='[x1 y1 x2 y2], inclusive, 1-based original coordinates';features=p31.features(a);displayInput=x(:,:,1)/255;
end
scores=double(gather(extractdata(predict(b.Net,dlarray(x,'SSCB')))));scores=scores(:)';
assert(numel(scores)==3&&all(isfinite(scores))&&all(scores>=0)&&abs(sum(scores)-1)<1e-4,'p4:Score','Invalid model scores.');
[~,index]=max(scores);ordered=sort(scores,'descend');
if b.ModelKey=="E",name="E (ResNet-50, lung crop)";else,name="D (ResNet-50, full image)";end
r=struct('Source',string(path),'Class',b.Classes(index),'Classes',b.Classes,'Scores',scores,'ModelKey',b.ModelKey,'ModelName',name, ...
 'Architecture',b.Architecture,'Method',b.Method,'ModelSHA256',b.ModelSHA256,'SegmentationModelSHA256',b.SegmentationModelSHA256, ...
 'ClinicalProbability',false,'PostHocDeployment',b.ModelKey=="E",'PreRegisteredSelection',"D",'ScoreMargin',ordered(1)-ordered(2), ...
 'Metadata',meta,'CropBox',meta.Box,'Original',g,'Processed',displayInput,'Heatmap',[],'HeatmapStatus',"not_requested", ...
 'Mask',mask,'ExploratoryBox',box,'ExploratoryValid',ok,'MaskUsedForPrediction',b.ModelKey=="E"&&~meta.Fallback,'Features',features);
if explain
 try
  cam=double(gather(gradCAM(b.Net,x,index,ExecutionEnvironment="cpu",OutputUpsampling="bicubic")));
  r.Heatmap=p4.map_cam(cam,meta,size(g));r.HeatmapStatus="completed";
 catch err
  r.HeatmapStatus="unavailable: "+string(err.identifier)+" "+string(err.message);
 end
end
end
