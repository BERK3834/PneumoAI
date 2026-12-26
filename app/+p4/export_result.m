function export_result(r,out,lang)
if nargin<3,lang=getpref('PneumoAI','Language','TR');end;t=p5.strings(lang);d=p5.describe(r.ModelKey,r,lang);
assert(~isfolder(out)&&~isfile(out),'p4:Exists','Yeni bir sonuç klasörü seçin.');mkdir(out);
meta=rmfield(r,{'Original','Processed','Heatmap','Mask'});meta.Language=lang;meta.ModelDisplayName=d.ModelName;meta.DeploymentNote=d.Decision;meta.ExportedAt=char(datetime('now','Format','yyyy-MM-dd HH:mm:ss'));p3.put(fullfile(out,'prediction.json'),meta);
imwrite(im2uint8(r.Original),fullfile(out,'original_display.png'));imwrite(im2uint8(r.Processed),fullfile(out,'model_input.png'));imwrite(uint8(r.Mask)*255,fullfile(out,'exploratory_mask.png'));
if ~isempty(r.Heatmap)
 map=r.Heatmap;valid=isfinite(map);v=map(valid);map(~valid)=0;if max(v)>min(v),map(valid)=(v-min(v))/(max(v)-min(v));else,map(valid)=0;end
 colors=ind2rgb(uint8(round(255*map)),turbo(256));base=repmat(double(r.Original),1,1,3);alpha=.4*double(valid);imwrite(base.*(1-alpha)+colors.*alpha,fullfile(out,'gradcam_overlay.png'));
end
labels=string({t.normal,t.bacterial,t.viral});[~,ix]=max(r.Scores);
html="<!doctype html><html lang='"+lower(string(lang))+"'><meta charset='utf-8'><title>PneumoAI</title><style>body{background:#F4F5F7;color:#1F2A44;font:16px 'Segoe UI',sans-serif;max-width:1050px;margin:40px auto;padding:20px}main{background:white;padding:28px;border:1px solid #ddd}h1{font-size:24px}h2{font-size:30px}.row{display:flex;gap:24px}.row img{width:46%;object-fit:contain}progress{accent-color:#C16A38;width:55%}td{padding:10px}small,footer{color:#666}table{width:100%}</style><h1>PneumoAI</h1><main><small>"+string(meta.ExportedAt)+"</small><h2>"+labels(ix)+"</h2><table>";
for i=1:3,html=html+"<tr><td>"+labels(i)+"</td><td><progress max='100' value='"+string(100*r.Scores(i))+"'></progress> "+compose('%.1f',100*r.Scores(i))+"%</td></tr>";end
html=html+"</table><p>"+string(t.scoreNote)+"</p><div class='row'><img alt='"+string(t.original)+"' src='original_display.png'><img alt='"+string(t.processed)+"' src='model_input.png'></div>";
if ~isempty(r.Heatmap),html=html+"<h3>"+string(t.heat)+"</h3><img style='max-width:70%' src='gradcam_overlay.png'>";end
html=html+"<details><summary>"+string(t.details)+"</summary><p>"+string(d.Note)+"</p><p>"+string(d.ModelName)+"</p><p>"+string(d.Crop)+"</p><p>"+string(d.Geometry)+"</p><p>"+string(d.Decision)+"</p><img style='max-width:50%' src='exploratory_mask.png'></details></main><footer>"+string(t.footer)+"</footer></html>";p3.put(fullfile(out,'SONUC_RAPORU.html'),html);
end
