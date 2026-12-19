function report(out,result,candidates)
html="<!doctype html><html lang='tr'><meta charset='UTF-8'><title>PneumoAI V3</title>"+ ...
    "<style>body{font:18px system-ui;max-width:1050px;margin:40px auto;padding:20px}td,th{padding:12px;border-bottom:1px solid #ddd}pre{white-space:pre-wrap}</style>"+ ...
    "<h1>PneumoAI V3 eğitim raporu</h1><p>Pilot, yazılım/eğitim akışı denemesidir. Tam modda model doğrulama verisiyle seçilir; ardından test değerlendirilir.</p>"+ ...
    "<pre>"+string(jsonencode(result,PrettyPrint=true))+"</pre><table><tr><th>Mimari</th><th>Ön işleme</th><th>Doğrulama makro F1</th><th>Eğitim saniye</th></tr>";
for i=1:height(candidates)
    html=html+"<tr><td>"+candidates.Architecture(i)+"</td><td>"+candidates.Method(i)+ ...
        "</td><td>"+round(candidates.ValidationMacroF1(i),4)+"</td><td>"+round(candidates.TrainingSeconds(i),1)+"</td></tr>";
end
html=html+"</table>";
files=["test_metrics.json","deduplicated_test_metrics.json"];
titles=["Orijinal test","Ek tekilleştirilmiş test alt kümesi"];
for k=1:2
    path=fullfile(out,files(k));
    if ~isfile(path), continue; end
    m=jsondecode(fileread(path));
    html=html+"<h2>"+titles(k)+"</h2><p>Doğruluk: "+round(m.Accuracy,4)+ ...
        " — Makro F1: "+round(m.MacroF1,4)+" — Dengeli doğruluk: "+round(m.BalancedAccuracy,4)+ ...
        "</p><p>Karışıklık matrisi: satırlar gerçek, sütunlar tahmin. Sıra Normal / Bacterial / Viral.</p><table>";
    for i=1:3
        html=html+"<tr><th>"+string(m.Classes{i})+"</th>";
        for j=1:3, html=html+"<td>"+m.Confusion(i,j)+"</td>"; end
        html=html+"</tr>";
    end
    html=html+"</table>";
end
html=html+"<p>Makro F1: üç sınıfın kesinlik/duyarlılık birleşik skorlarının eşit ağırlıklı ortalaması. "+ ...
    "Ayrıntılar: candidate_results.csv, selection_locked.json ve tam modda test_metrics.json. "+ ...
    "Sınıf skorları klinik kesinlik yüzdesi değildir. Hasta bağımsızlığı doğrulanmadı.</p></html>";
p3.put(fullfile(out,'V3_GORSEL_RAPOR.html'),html);
end
