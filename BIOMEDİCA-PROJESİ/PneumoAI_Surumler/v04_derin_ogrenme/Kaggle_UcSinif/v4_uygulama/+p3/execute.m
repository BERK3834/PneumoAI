function result=execute(d,out,cfg,code,networkFactory)
% Shared engine. Production passes pretrained networks; tests inject a tiny CNN.
    cfg.ManifestSHA256=d.ManifestSHA256; cfg.V21SummarySHA256=d.V21SummarySHA256;
    cfg.PreprocessSHA256=p3.file_hash(fullfile(code,'+cxr','preprocess.m'));
    cfg.ReadImageSHA256=p3.file_hash(fullfile(code,'+cxr','read_image.m'));
    p3.put(fullfile(out,'configuration.json'),cfg);
    copyfile(fullfile(d.V2Root,'manifest_processed.csv'),fullfile(out,'manifest_frozen.csv'));
    tr=p3.select_rows(d.Table,"train",cfg.Classes,cfg.TrainingCapPerClass,cfg.Seed);
    va=p3.select_rows(d.Table,"validation",cfg.Classes,cfg.ValidationCapPerClass,cfg.Seed+1);
    writetable(d.Table(tr,:),fullfile(out,'training_rows.csv'));
    writetable(d.Table(va,:),fullfile(out,'validation_rows.csv'));
    combinations=numel(cfg.Architectures)*numel(cfg.Methods);
    candidates=table('Size',[combinations 6],'VariableTypes',{'string','string','double','double','double','string'}, ...
        'VariableNames',{'Architecture','Method','ValidationMacroF1','ValidationBalancedAccuracy','TrainingSeconds','ModelFile'});
    k=0;
    for architecture=cfg.Architectures
        for method=cfg.Methods
            k=k+1; methods=["baseline","clahe","clahe_gaussian"]; m=find(methods==method);
            fprintf('V3 candidate %d / %d | %s | %s | %s\n',k,combinations,architecture,method,cfg.Mode);
            folder=fullfile(out,architecture+"_"+method); mkdir(folder);
            train=p3.datastore(d.Paths(tr,m),d.Table.Class(tr),cfg.Classes);
            validation=p3.datastore(d.Paths(va,m),d.Table.Class(va),cfg.Classes);
            rng(cfg.Seed,'twister'); net=networkFactory(architecture);
            [net,info,elapsed,weights]=p3.fit(net,train,validation,cfg);
            [metrics,predictions,~,predictTime]=p3.score(net,validation,cfg.Classes,cfg.MiniBatchSize,cfg.ExecutionEnvironment);
            metrics.TotalPredictionSeconds=predictTime;
            bundle=struct('Net',net,'Classes',cfg.Classes,'Architecture',architecture,'Method',method, ...
                'Mode',cfg.Mode,'ReleaseEligible',cfg.Mode=="full",'Version','3.0', ...
                'PreprocessSHA256',cfg.PreprocessSHA256,'ReadImageSHA256',cfg.ReadImageSHA256, ...
                'InputScale',cfg.InputScale,'ManifestSHA256',cfg.ManifestSHA256,'ClassWeights',weights, ...
                'ValidationMetrics',metrics,'Config',cfg);
            modelFile=fullfile(folder,'model.mat'); save(modelFile,'bundle','info','-v7.3');
            p3.put(fullfile(folder,'validation_metrics.json'),metrics);
            writetable(predictions,fullfile(folder,'validation_predictions.csv'));
            candidates(k,:)={architecture,method,metrics.MacroF1,metrics.BalancedAccuracy,elapsed,modelFile};
            writetable(candidates(1:k,:),fullfile(out,'candidate_results.csv'));
            clear net bundle info;
        end
    end
    [~,order]=sortrows([-candidates.ValidationMacroF1,-candidates.ValidationBalancedAccuracy,(1:height(candidates))']);
    selected=candidates(order(1),:);
    copyfile(selected.ModelFile,fullfile(out,'selected_model.mat'));
    selection=struct('Architecture',selected.Architecture,'Method',selected.Method, ...
        'ValidationMacroF1',selected.ValidationMacroF1,'ModelSHA256',p3.file_hash(fullfile(out,'selected_model.mat')), ...
        'ChosenBeforeTest',true,'Rule',cfg.FinalSelection,'Mode',cfg.Mode);
    p3.put(fullfile(out,'selection_locked.json'),selection);
    % Test PNG pixels are accessed only after the selected model is saved/locked.
    testCount=0; dedupCount=0;
    if cfg.TestEvaluation
        loaded=load(fullfile(out,'selected_model.mat'),'bundle'); bundle=loaded.bundle;
        allMethods=["baseline","clahe","clahe_gaussian"]; m=find(allMethods==bundle.Method);
        ix=find(d.Table.Split=="test"); ds=p3.datastore(d.Paths(ix,m),d.Table.Class(ix),cfg.Classes);
        [testMetrics,predictions,scores,t]=p3.score(bundle.Net,ds,cfg.Classes,cfg.MiniBatchSize,cfg.ExecutionEnvironment);
        testMetrics.TotalPredictionSeconds=t; testMetrics.SecondsPerImage=t/numel(ix);
        predictions.SourcePath=d.Table.Path(ix);
        writetable(predictions,fullfile(out,'test_predictions.csv'));
        p3.put(fullfile(out,'test_metrics.json'),testMetrics);
        keep=ismember(d.Table.Path(ix),d.DedupTestPaths);
        assert(sum(keep)==numel(d.DedupTestPaths),'p3:Test','Deduplicated list mismatch.');
        dedupMetrics=p3.metrics(predictions.Actual(keep),predictions.Predicted(keep),cfg.Classes);
        p3.put(fullfile(out,'deduplicated_test_metrics.json'),dedupMetrics);
        writetable(predictions(keep,:),fullfile(out,'deduplicated_test_predictions.csv'));
        save(fullfile(out,'test_scores.mat'),'scores','-v7');
        testCount=numel(ix); dedupCount=sum(keep);
    end
    assert(p3.file_hash(fullfile(d.V2Root,'manifest_processed.csv'))==cfg.ManifestSHA256, ...
        'p3:SourceChanged','Manifest changed during training.');
    result=struct('Version','3.0','Mode',cfg.Mode,'ModelTrained',true,'TrainingRows',numel(tr), ...
        'ValidationRows',numel(va),'CandidateCount',height(candidates),'SelectedArchitecture',selected.Architecture, ...
        'SelectedMethod',selected.Method,'TestImagesEvaluated',testCount,'DeduplicatedTestImages',dedupCount, ...
        'ReleaseEligible',cfg.Mode=="full",'PatientIndependenceVerified',false,'ClinicalValidation',false);
    p3.put(fullfile(out,'summary.json'),result); p3.report(out,result,candidates);
    p3.put(fullfile(out,'STATUS.txt'),"COMPLETED: "+cfg.Mode+"; clinical validation not performed.");
    fprintf('V3 COMPLETED | %s | %d candidates | test images: %d\nOutput: %s\n',cfg.Mode,height(candidates),testCount,out);
end
