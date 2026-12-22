function reproduce_metrics
% Recompute metrics from saved predictions; no model inference or training.
c=pf.config;out=fullfile(c.output_root,['metrics_' char(datetime('now','Format','yyyyMMdd_HHmmss_SSS'))]);mkdir(out);
labels=["A","A-ROI","B","C","D","E"];summary=table;tables=cell(6,1);
for k=1:6
 T=readtable(fullfile(c.Root,'results','predictions',labels(k)+'.csv'),'TextType','string','Delimiter',',');tables{k}=T;
 [r,m]=v6_test_statistics(labels(k),T);summary=[summary;r];p3.put(fullfile(out,labels(k)+'_metrics.json'),m); %#ok<AGROW>
end
published=readtable(fullfile(c.Root,'results','candidates_test.csv'),'TextType','string','Delimiter',',');
assert(max(abs(summary{:,2:end}-published{:,2:end}),[],'all')<1e-10);
writetable(summary,fullfile(out,'candidates_test.csv'));
p3.put(fullfile(out,'statistics.json'),struct('D_E',v6_mcnemar(tables{5},tables{6}),'C_E',v6_mcnemar(tables{4},tables{6}),'A_AROI',v6_mcnemar(tables{1},tables{2})));
disp('PASS published metrics reproduced from saved CSVs. No inference repeated.');
end
