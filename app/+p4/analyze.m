function r=analyze(b,path,explain)
if nargin<3, explain=true; end
assert(isequal(b.CodeHash,p31.codehash),'p4:Hash','On isleme kodu degisti.');
g=cxr.read_image(path); [x,a,meta]=p31.input(path,string(b.Method));
scores=double(gather(extractdata(predict(b.Net,dlarray(x,'SSCB'))))); scores=scores(:)';
assert(numel(scores)==3 && all(isfinite(scores)) && all(scores>=0) && abs(sum(scores)-1)<1e-4,'p4:Score','Gecersiz model skoru.');
[~,index]=max(scores); ordered=sort(scores,'descend');
r=struct('Source',string(path),'Class',b.Classes(index),'Classes',b.Classes,'Scores',scores, ...
 'Architecture',b.Architecture,'Method',b.Method,'ModelSHA256',b.ModelSHA256, ...
 'ClinicalProbability',false,'ScoreMargin',ordered(1)-ordered(2),'Metadata',meta, ...
 'Original',g,'Processed',x(:,:,1)/255,'Heatmap',[],'HeatmapStatus',"not_requested");
[mask,box,ok]=segment_learned_v6(g); r.Mask=mask; r.ExploratoryBox=box; r.ExploratoryValid=ok;
r.MaskUsedForPrediction=string(b.Method)=="roi" && ~meta.Fallback;
r.Features=p31.features(a);
if explain
 try
  cam=gradCAM(b.Net,x,index,ExecutionEnvironment="cpu",OutputUpsampling="bicubic");
  cam=double(gather(cam)); assert(isequal(size(cam),[224 224]) && all(isfinite(cam),'all'));
  sz=size(a); row=floor((224-sz(1))/2)+1; col=floor((224-sz(2))/2)+1;
  cam=cam(row:row+sz(1)-1,col:col+sz(2)-1); box=meta.Box;
  mapped=imresize(cam,[box(4)-box(2)+1 box(3)-box(1)+1],'bilinear');
  r.Heatmap=nan(size(g)); r.Heatmap(box(2):box(4),box(1):box(3))=mapped;
  r.HeatmapStatus="completed";
 catch err
  r.HeatmapStatus="unavailable: "+string(err.identifier)+" "+string(err.message);
 end
end
end
