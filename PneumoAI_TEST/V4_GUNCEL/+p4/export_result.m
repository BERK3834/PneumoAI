function export_result(r,out)
assert(~isfolder(out) && ~isfile(out),'p4:Exists','Yeni bir sonuc klasoru secin.'); mkdir(out);
meta=rmfield(r,{'Original','Processed','Heatmap','Mask'});
p3.put(fullfile(out,'prediction.json'),meta);
imwrite(im2uint8(r.Original),fullfile(out,'original_display.png'));
imwrite(im2uint8(r.Processed),fullfile(out,'model_input.png'));
imwrite(uint8(r.Mask)*255,fullfile(out,'exploratory_mask.png'));
if ~isempty(r.Heatmap)
 map=r.Heatmap; mask=isfinite(map); v=map(mask); map(~mask)=0;
 if max(v)>min(v), map(mask)=(v-min(v))/(max(v)-min(v)); else, map(mask)=0; end
 colors=ind2rgb(uint8(round(255*map)),turbo(256)); base=repmat(double(r.Original),1,1,3);
 alpha=.45*double(mask); overlay=base.*(1-alpha)+colors.*alpha;
 imwrite(overlay,fullfile(out,'gradcam_overlay.png'));
end
html="<!doctype html><html lang='tr'><meta charset='utf-8'><title>PneumoAI sonuc</title><style>body{font:17px Segoe UI;margin:40px;max-width:1000px}img{max-width:42%;margin:10px}td{padding:10px}</style><h1>PneumoAI sonuc raporu</h1>";
html=html+"<p>Model tahmini: "+r.Class+". Egitim/arastirma amaclidir; klinik tani degildir.</p><table>";
for i=1:3, html=html+"<tr><td>"+r.Classes(i)+"</td><td>"+compose('%.2f',100*r.Scores(i))+" model skor yuzdesi</td></tr>"; end
html=html+"</table><p>Skorlar kalibre edilmis hastalik olasiligi degildir. Kesinlik ve klinik dogrulama gostermez.</p><img src='original_display.png'><img src='model_input.png'>";
if ~isempty(r.Heatmap), html=html+"<h2>Grad-CAM</h2><p>Sinif skoruna katkili bolgeler; lezyon maskesi degildir.</p><img src='gradcam_overlay.png'>"; end
html=html+"<h2>Deneysel maske</h2><p>Referans maskelerle henuz dogrulanmadi. Tahminde kullanildi: "+string(r.MaskUsedForPrediction)+"</p><img src='exploratory_mask.png'></html>";
p3.put(fullfile(out,'SONUC_RAPORU.html'),html);
end
