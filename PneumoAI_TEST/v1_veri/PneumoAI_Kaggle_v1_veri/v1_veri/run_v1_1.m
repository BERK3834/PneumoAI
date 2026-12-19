function run_v1_1(datasetRoot,v1Output,reviewOutput,configurationPath)
% Independent V1.1 audit. Keeps V1 and raw data immutable.
datasetRoot=string(datasetRoot); v1Output=string(v1Output); reviewOutput=string(reviewOutput);
if nargin<4, configurationPath=fullfile(fileparts(mfilename('fullpath')),'configuration.json'); end
configurationPath=string(configurationPath);
assert(isfolder(datasetRoot) && isfile(fullfile(v1Output,'manifest.csv')),'cxr:Input','Dataset root and completed V1 output required.');
assert(startsWith(strtrim(string(fileread(fullfile(v1Output,'STATUS.txt')))),"COMPLETED"),'cxr:Input','V1 is not complete.');
assert(~isfolder(reviewOutput) && ~isfile(reviewOutput),'cxr:Exists','Choose a new V1.1 output folder.');
assert(~startsWith(lower(reviewOutput),lower(datasetRoot)+filesep),'cxr:UnsafeOutput','Output cannot be inside dataset.');
mkdir(reviewOutput);
status=fullfile(reviewOutput,'STATUS.txt'); write(status,'RUNNING');
try
    audit(datasetRoot,v1Output,reviewOutput,configurationPath);
    write(status,'COMPLETED: V1.1 audit only; clinical review and model training not performed.');
catch err
    write(status,"FAILED: "+string(err.identifier)+" "+string(err.message)); rethrow(err);
end
end

function audit(root,v1,out,configurationPath)
T=readtable(fullfile(v1,'manifest.csv'),'TextType','string'); n=height(T);
assert(n>0 && all(T.Split(T.OriginalSplit=="test")=="test"),'cxr:Test','Original test was changed.');
assert(~any(T.Status(T.OriginalSplit=="test")~="ok"),'cxr:Test','Test contains excluded rows.');
cfg=struct('DatasetURL','https://www.kaggle.com/datasets/paultimothymooney/chest-xray-pneumonia', ...
    'OriginalURL','https://data.mendeley.com/datasets/rscbjbr9sj/2','Seed',42, ...
    'DHashMax',5,'PHashMax',8,'SSIMReviewMinimum',0.90,'NCCReviewMinimum',0.90, ...
    'MaximumDetailedPairs',400,'QualityDarkMean',0.08,'QualityBrightMean',0.92, ...
    'QualityLowStd',0.04,'QualityBlurLaplacianVariance',0.0002, ...
    'QualitySmallMinDimension',128,'QualityBlackBorderFraction',0.30, ...
    'ThresholdStatus','Fixed exploratory review thresholds, not validated clinical duplicate criteria', ...
    'RunDate',string(datetime('now')),'MatlabVersion',version, ...
    'Toolboxes','Image Processing Toolbox; Java SHA-256');
if isfile(configurationPath)
    override=jsondecode(fileread(configurationPath));
    names=["DHashMax","PHashMax","SSIMReviewMinimum","NCCReviewMinimum", ...
        "MaximumDetailedPairs","QualityDarkMean","QualityBrightMean","QualityLowStd", ...
        "QualityBlurLaplacianVariance","QualitySmallMinDimension","QualityBlackBorderFraction"];
    for name=names
        if isfield(override,name)
            value=override.(name); assert(isnumeric(value) && isscalar(value) && isfinite(value),'cxr:Config','Invalid threshold.');
            cfg.(name)=value;
        end
    end
end
write(fullfile(out,'configuration.json'),jsonencode(cfg,PrettyPrint=true));
Q=table(T.Path,T.Class,T.Split,T.Status,'VariableNames',{'Path','Class','Split','Status'});
Q.Width=T.Width; Q.Height=T.Height; Q.AspectRatio=nan(n,1);
Q.MeanIntensity=nan(n,1); Q.StdIntensity=nan(n,1); Q.LaplacianVariance=nan(n,1);
Q.BlackBorderFraction=nan(n,1); Q.SaturationFraction=nan(n,1);
Q.Histogram=zeros(n,16); Q.QualityReviewRequired=false(n,1); Q.QualityReasons=strings(n,1);
PHash=strings(n,1);
for i=1:n
    if T.Status(i)=="unknown_label_or_id" || T.Status(i)=="unreadable_or_unsupported", continue; end
    [a,~]=cxr.read_image(fullfile(root,T.Path(i)));
    Q.AspectRatio(i)=size(a,2)/size(a,1); Q.MeanIntensity(i)=mean(a,'all');
    Q.StdIntensity(i)=std(a,0,'all');
    h=histcounts(a,linspace(0,1,17)); Q.Histogram(i,:)=h/sum(h);
    g=imresize(a,[64 64],'bilinear','Antialiasing',true);
    L=imfilter(g,[0 1 0;1 -4 1;0 1 0],'replicate');
    Q.LaplacianVariance(i)=var(L,0,'all');
    edge=[a(1,:) a(end,:) a(:,1)' a(:,end)'];
    Q.BlackBorderFraction(i)=mean(edge<0.02);
    Q.SaturationFraction(i)=mean(a(:)<=0.005 | a(:)>=0.995);
    d=dct2(imresize(a,[32 32],'bilinear','Antialiasing',true));
    block=d(1:8,1:8); bits=block(:)>median(block(2:end));
    PHash(i)=string(char('0'+bits'));
    flags=[min(size(a))<cfg.QualitySmallMinDimension, ...
        Q.MeanIntensity(i)<cfg.QualityDarkMean,Q.MeanIntensity(i)>cfg.QualityBrightMean, ...
        Q.StdIntensity(i)<cfg.QualityLowStd, ...
        Q.LaplacianVariance(i)<cfg.QualityBlurLaplacianVariance, ...
        Q.BlackBorderFraction(i)>cfg.QualityBlackBorderFraction,Q.SaturationFraction(i)>0.95];
    labels=["small","dark","bright","low_contrast","blur_candidate","black_border","saturated"];
    reasons=labels(flags);
    Q.QualityReviewRequired(i)=~isempty(reasons);
    Q.QualityReasons(i)=strjoin(reasons,';');
    if mod(i,500)==0, fprintf('V1.1 quality %d / %d\n',i,n); end
end
writetable(Q,fullfile(out,'image_quality.csv'));
quality=struct('Total',n,'Measured',sum(~isnan(Q.MeanIntensity)), ...
    'ReviewRequired',sum(Q.QualityReviewRequired),'ByClass',[]);
classes=["Normal","Bacterial","Viral"];
for c=1:3
    m=T.Class==classes(c); quality.ByClass(c).Class=classes(c);
    quality.ByClass(c).ReviewRequired=sum(Q.QualityReviewRequired(m));
    quality.ByClass(c).MeanIntensity=mean(Q.MeanIntensity(m),'omitnan');
    quality.ByClass(c).MeanStd=mean(Q.StdIntensity(m),'omitnan');
end
write(fullfile(out,'image_quality_summary.json'),jsonencode(quality,PrettyPrint=true));
f=figure('Visible','off'); cc=onCleanup(@() close(f));
histogram(Q.MeanIntensity,20); xlabel('Mean normalized intensity'); ylabel('Images');
exportgraphics(f,fullfile(out,'image_quality_distribution.png')); clear cc;
f=figure('Visible','off'); cc=onCleanup(@() close(f));
idx=find(Q.QualityReviewRequired & T.Split=="train",4);
for k=1:numel(idx)
    subplot(2,2,k); imshow(fullfile(root,T.Path(idx(k)))); title(Q.QualityReasons(idx(k)),'Interpreter','none');
end
exportgraphics(f,fullfile(out,'quality_review_examples.png')); clear cc;
R=table(classes',zeros(3,1),zeros(3,1),zeros(3,1),zeros(3,1),zeros(3,1),zeros(3,1),zeros(3,1),zeros(3,1), ...
    'VariableNames',{'Class','Original','Accepted','Excluded','ExcludedPercent','Train','Validation','Test','FilenameGroupExcluded'});
for c=1:3
    m=T.Class==classes(c); R.Original(c)=sum(m); R.Accepted(c)=sum(m & T.Status=="ok");
    R.Excluded(c)=R.Original(c)-R.Accepted(c); R.ExcludedPercent(c)=100*R.Excluded(c)/R.Original(c);
    R.Train(c)=sum(m & T.Split=="train"); R.Validation(c)=sum(m & T.Split=="validation");
    R.Test(c)=sum(m & T.Split=="test");
    R.FilenameGroupExcluded(c)=sum(m & T.Status=="filename_group_overlaps_test");
end
writetable(R,fullfile(out,'class_retention.csv'));
E=groupsummary(T(T.Status~="ok",:),{'Class','Status'});
writetable(E(:,{'Class','Status','GroupCount'}),fullfile(out,'exclusion_by_class.csv'));
f=figure('Visible','off'); cc=onCleanup(@() close(f)); bar(categorical(classes),[R.Accepted R.Excluded]);
legend('Accepted','Excluded'); exportgraphics(f,fullfile(out,'class_retention_comparison.png')); clear cc;
f=figure('Visible','off'); cc=onCleanup(@() close(f)); bar([R.Train R.Validation R.Test]');
legend(classes); xticklabels({'train','validation','test'}); exportgraphics(f,fullfile(out,'split_distribution.png')); clear cc;
test=T(T.OriginalSplit=="test",:); writetable(test,fullfile(out,'original_test_manifest.csv'));
[~,first]=unique(test.PixelHash,'stable'); writetable(test(sort(first),:),fullfile(out,'deduplicated_test_manifest.csv'));
% Stream the coarse candidates. Detailed SSIM/NCC are capped and explicitly incomplete.
N=readtable(fullfile(v1,'near_duplicate_candidates.csv'));
N.PHashDistance=nan(height(N),1); N.Category=repmat("Low Similarity Candidate",height(N),1);
N.Category(N.ExactPixelMatch==1)="Exact Duplicate";
ix=find(N.ExactPixelMatch~=1);
for start=1:20000:numel(ix)
    part=ix(start:min(start+19999,numel(ix)));
    a=char(PHash(N.RowA(part))); b=char(PHash(N.RowB(part)));
    N.PHashDistance(part)=sum(a~=b,2);
end
N.Category(N.ExactPixelMatch~=1 & N.PHashDistance<=cfg.PHashMax)="Moderate Similarity Candidate";
priority=find(N.ExactPixelMatch~=1 & N.PHashDistance<=cfg.PHashMax);
[~,order]=sortrows([~N.CrossSplit(priority),N.PHashDistance(priority),N.RowA(priority),N.RowB(priority)]);
priority=priority(order); selected=priority(1:min(numel(priority),cfg.MaximumDetailedPairs));
N.SSIM=nan(height(N),1); N.NCC=nan(height(N),1);
for k=1:numel(selected)
    j=selected(k); a=imresize(cxr.read_image(fullfile(root,T.Path(N.RowA(j)))),[224 224]);
    b=imresize(cxr.read_image(fullfile(root,T.Path(N.RowB(j)))),[224 224]);
    N.SSIM(j)=ssim(a,b); N.NCC(j)=sum((a(:)-mean(a(:))).*(b(:)-mean(b(:)))) / ...
        sqrt(sum((a(:)-mean(a(:))).^2)*sum((b(:)-mean(b(:))).^2)+eps);
    if N.SSIM(j)>=cfg.SSIMReviewMinimum && N.NCC(j)>=cfg.NCCReviewMinimum
        N.Category(j)="High Similarity Candidate";
    end
end
N.ManualReviewRequired=N.Category=="High Similarity Candidate";
writetable(N,fullfile(out,'similarity_candidates.csv'));
writetable(N(N.ManualReviewRequired,:),fullfile(out,'manual_review_candidates.csv'));
leak=struct('ExactHashOverlap',0,'FilenameGroupOverlap',0, ...
    'CrossClassExactConflicts',sum(readtable(fullfile(v1,'duplicates.csv')).LabelConflict), ...
    'CrossSplitDHashCandidates',sum(N.CrossSplit),'PHashShortlisted',numel(priority), ...
    'SSIMAndNCCEvaluated',numel(selected),'DetailedEvaluationCapped',numel(priority)>numel(selected), ...
    'HighSimilarityReviewPairs',sum(N.ManualReviewRequired));
valid=T.Status=="ok"; sp=["train","validation","test"];
for x=1:2
    for y=x+1:3
        a=valid & T.Split==sp(x); b=valid & T.Split==sp(y);
        leak.ExactHashOverlap=leak.ExactHashOverlap+numel(intersect(T.PixelHash(a),T.PixelHash(b)));
        leak.FilenameGroupOverlap=leak.FilenameGroupOverlap+numel(intersect(T.Group(a),T.Group(b)));
    end
end
write(fullfile(out,'leakage_checks.json'),jsonencode(leak,PrettyPrint=true));
summary=struct('SourceImages',n,'Accepted',sum(valid),'Excluded',sum(~valid), ...
    'OriginalTest',height(test),'DeduplicatedTest',numel(first), ...
    'QualityReviewRequired',quality.ReviewRequired,'Similarity',leak, ...
    'NoPatientIDGuarantee',true,'ModelTrained',false);
write(fullfile(out,'summary.json'),jsonencode(summary,PrettyPrint=true));
fprintf('V1.1 COMPLETED | %d images | %d detailed similarity pairs\n',n,numel(selected));
end

function write(path,value)
fid=fopen(path,'w','n','UTF-8'); assert(fid>0,'cxr:Write','Cannot write file.');
cleanup=onCleanup(@() fclose(fid)); fprintf(fid,'%s\n',char(value));
end
