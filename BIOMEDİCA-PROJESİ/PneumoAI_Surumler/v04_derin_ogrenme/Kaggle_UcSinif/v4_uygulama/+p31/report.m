function report(out,result,candidates)
txt="<!doctype html><html lang='tr'><meta charset='utf-8'><title>PneumoAI V3.1</title><style>body{font:16px Segoe UI;max-width:1000px;margin:40px auto}td,th{padding:12px;border:1px solid #ddd}table{border-collapse:collapse}pre{white-space:pre-wrap}</style><h1>PneumoAI V3.1</h1>";
txt=txt+"<p>Mod: "+result.Mode+". Test görüntüsü: "+result.TestImages+". SVM tamamlandı: "+string(result.SVMCompleted)+".</p>";
txt=txt+"<p>Öğrenci araştırma modeli. Skorlar klinik olasılık değildir. Önceki sürümde test seti görülmüştür.</p><table><tr><th>Mimari</th><th>Yöntem</th><th>Doğrulama makro F1</th><th>Dengeli doğruluk</th></tr>";
for i=1:height(candidates)
 txt=txt+"<tr><td>"+candidates.Architecture(i)+"</td><td>"+candidates.Method(i)+"</td><td>"+compose('%.4f',candidates.MacroF1(i))+"</td><td>"+compose('%.4f',candidates.BalancedAccuracy(i))+"</td></tr>";
end
txt=txt+"</table><p>Maske kapısı geçilmeden ROI (ilgi bölgesi) deneyi yapılmaz. Dice, maskelerin örtüşmesini ölçer.</p>";
for name=["svm_validation.json","test_metrics.json","test_roc.json"]
 path=fullfile(out,name);
 if isfile(path)
  t=string(fileread(path)); t=replace(replace(replace(t,'&','&amp;'),'<','&lt;'),'>','&gt;');
  txt=txt+"<h2>"+name+"</h2><pre>"+t+"</pre>";
 end
end
p3.put(fullfile(out,'V31_GORSEL_RAPOR.html'),txt+"</html>");
end
