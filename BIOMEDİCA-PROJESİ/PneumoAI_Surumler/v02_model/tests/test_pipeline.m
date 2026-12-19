function tests = test_pipeline
tests = functiontests(localfunctions);
end

function setupOnce(tc)
tc.TestData.Root = fileparts(fileparts(mfilename('fullpath')));
addpath(tc.TestData.Root);
tc.TestData.Temp = tempname; mkdir(tc.TestData.Temp);
cfg = pneumo_config();
cfg.DatasetDir = fullfile(tc.TestData.Temp,'dataset');
cfg.OutputDir = fullfile(tc.TestData.Temp,'clean_output');
cfg.Variants = ["baseline","clahe","clahe_gaussian"];
cfg.ExamplesPerClass = 1;
old = rng; c = onCleanup(@() rng(old));
rng(17);
for split = ["training","test"]
    for cls = ["Normal","Pneumonia"]
        folder = fullfile(cfg.DatasetDir,'release','images',split,cls);
        mkdir(folder);
        if split == "training", n = 10; else, n = 3; end
        for i = 1:n
            a = uint8(randi([0 255],40+i,80+2*i,3));
            if mod(i,2) == 0, a = rgb2gray(a); end
            imwrite(a,fullfile(folder,sprintf('%02d.png',i)));
        end
    end
end
tc.TestData.Cfg = cfg;
tc.TestData.Summary = preprocess_pneumo(cfg);
end

function teardownOnce(tc)
% Only remove the isolated temporary fixture tree created by this test.
if isfolder(tc.TestData.Temp), rmdir(tc.TestData.Temp,'s'); end
end

function testCountsAndOriginalTest(tc)
s = tc.TestData.Summary;
verifyEqual(tc,s.accepted_images,26);
verifyEqual(tc,s.counts.training.normal,8);
verifyEqual(tc,s.counts.validation.normal,2);
verifyEqual(tc,s.counts.validation.pneumonia,2);
verifyEqual(tc,s.counts.test.normal,3);
verifyEqual(tc,s.counts.test.pneumonia,3);
m = readtable(fullfile(tc.TestData.Cfg.OutputDir,'manifest.csv'),'TextType','string');
verifyTrue(tc,all(m.Split(m.OriginalSplit == "test") == "test"));
verifyEqual(tc,numel(unique(m.PixelSHA256)),height(m));
end

function testArtifactsAndNormalization(tc)
cfg = tc.TestData.Cfg;
a = readtable(fullfile(cfg.OutputDir,'artifacts.csv'),'TextType','string');
verifyEqual(tc,height(a),78);
for i = 1:height(a)
    d = load(fullfile(cfg.OutputDir,a.MatPath(i)));
    verifySize(tc,d.image,[224 224]);
    verifyClass(tc,d.image,'single');
    verifyTrue(tc,all(isfinite(d.image(:)) & d.image(:) >= 0 & d.image(:) <= 1));
    verifyTrue(tc,all(d.image(1,:) == 0));
    verifyEqual(tc,a.ResizedHeight(i),112);
    verifyEqual(tc,a.ResizedWidth(i),224);
    png = imread(fullfile(cfg.OutputDir,a.PngPath(i)));
    verifyClass(tc,png,'uint16');
    verifyLessThanOrEqual(tc,max(abs(im2single(png(:))-d.image(:))),single(1/65535));
end
verifyTrue(tc,isfile(fullfile(cfg.OutputDir,'examples','img_000001_comparison.png')) || ...
    ~isempty(dir(fullfile(cfg.OutputDir,'examples','*_comparison.png'))));
end

function testDeterministicSplit(tc)
cfg = tc.TestData.Cfg; cfg.OutputDir = fullfile(tc.TestData.Temp,'second_output');
cfg.Variants = "baseline"; cfg.ExamplesPerClass = 0;
preprocess_pneumo(cfg);
a = readtable(fullfile(tc.TestData.Cfg.OutputDir,'manifest.csv'),'TextType','string');
b = readtable(fullfile(cfg.OutputDir,'manifest.csv'),'TextType','string');
verifyEqual(tc,a,b);
end

function testNoOverwrite(tc)
verifyError(tc,@() preprocess_pneumo(tc.TestData.Cfg),'Pneumo:OutputExists');
end

function testDuplicateConflictCorruptionAndLayout(tc)
cfg = tc.TestData.Cfg;
cfg.DatasetDir = fullfile(tc.TestData.Temp,'bad_dataset');
copyfile(tc.TestData.Cfg.DatasetDir,cfg.DatasetDir);
base = fullfile(cfg.DatasetDir,'release','images');
source = fullfile(base,'training','Normal','01.png');
copyfile(source,fullfile(base,'test','Normal','duplicate.png'));
copyfile(fullfile(base,'training','Normal','02.png'),fullfile(base,'training','Pneumonia','conflict.png'));
fid = fopen(fullfile(base,'training','Normal','broken.png'),'w');
fwrite(fid,'not a PNG'); fclose(fid);
copyfile(source,fullfile(cfg.DatasetDir,'unlabeled.png'));
cfg.OutputDir = fullfile(tc.TestData.Temp,'blocked_output');
verifyError(tc,@() preprocess_pneumo(cfg),'Pneumo:AuditBlocked');
a = readtable(fullfile(cfg.OutputDir,'audit.csv'),'TextType','string');
verifyTrue(tc,any(a.Status == "exact_duplicate"));
verifyTrue(tc,any(a.Status == "label_conflict"));
verifyTrue(tc,any(a.Status == "unreadable_or_unsupported"));
verifyTrue(tc,any(a.Status == "invalid_layout"));
verifyFalse(tc,isfile(fullfile(cfg.OutputDir,'manifest.csv')));
verifyTrue(tc,isfile(source));
s = jsondecode(fileread(fullfile(cfg.OutputDir,'summary.json')));
verifyEqual(tc,s.status,'failed');
end

function testEmptyAndNestedOutput(tc)
cfg = tc.TestData.Cfg;
cfg.DatasetDir = fullfile(tc.TestData.Temp,'empty'); mkdir(cfg.DatasetDir);
cfg.OutputDir = fullfile(tc.TestData.Temp,'empty_output');
verifyError(tc,@() preprocess_pneumo(cfg),'Pneumo:EmptyDataset');
cfg.OutputDir = fullfile(cfg.DatasetDir,'output');
verifyError(tc,@() preprocess_pneumo(cfg),'Pneumo:Overlap');
end

function testGrayscaleAndUint16(tc)
path = fullfile(tc.TestData.Temp,'uint16.png');
imwrite(uint16([0 65535;32768 100]),path);
[g,rgb] = pneumo.read_image(path);
verifyEqual(tc,g(1,1),single(0));
verifyEqual(tc,g(1,2),single(1));
verifyEqual(tc,rgb(:,:,1),g);
verifyEqual(tc,pneumo.hash_bytes(uint8('abc')), ...
    "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad");
end
