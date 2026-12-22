function run_roi_seg_tests
c=pf.config;rng(42);a=single(rand(32,40));assert(max(abs(roi_features_v6(a,true(size(a)))-p31.features(a)))<1e-10);
m=false(size(a));m(5:28,6:35)=true;b=a;b(~m)=1-b(~m);assert(isequal(roi_features_v6(a,m),roi_features_v6(b,m)));
g=zeros(100,200,'single');m=false(100,200);g(20:80,40:160)=1;m(20:80,40:160)=true;
[x,t,meta]=geometry_v6(g,m);assert(isequal(size(x),[256 256 3])&&meta.Row==65&&isequal(meta.ResizedSize,[128 256]));
Y=dlarray(cat(3,single(~t),single(t)),'SSCB');assert(double(extractdata(loss_v6(Y,Y)))<1e-6);
rng(42);[a,b]=augment_v6(x,t,meta);rng(42);[d,e]=augment_v6(x,t,meta);assert(isequal(a,d)&&isequal(b,e));
[~,box,ok]=postprocess_seg_v6(zeros(256),meta);assert(~ok&&isequal(box,[1 1 200 100]));
T=pf.manifest('validation');[g,p]=cxr.read_image(T.Path(1));assert(cxr.hash_pixels(p)==T.PixelHash(1));
[m,box,ok]=segment_learned_v6(g);[x,a,fmask]=v6_test_inputs(g,m,box,ok);[a2,m2]=roi_input_v6(T.Path(1),T.PixelHash(1));assert(isequal(a,a2)&&isequal(fmask,m2));
L=load(pf.model('E'),'bundle');scores=double(gather(extractdata(predict(L.bundle.Net,dlarray(x,'SSCB')))));V=readtable(fullfile(c.Root,'results','roi','validation_predictions.csv'),'TextType','string','Delimiter',',');expected=[V.NormalScore(1);V.BacterialScore(1);V.ViralScore(1)];assert(max(abs(scores(:)-expected))<=1e-6);
S=load(pf.model('A_ROI'),'bundle');f=roi_features_v6(a,fmask);bundle=S.bundle;predict(bundle.Model,(f(bundle.Keep)-bundle.Mu(bundle.Keep))./bundle.SD(bundle.Keep));
if ~isfolder(c.output_root),mkdir(c.output_root);end
p3.put(fullfile(c.output_root,'roi_seg_tests.json'),struct('Passed',true,'TrainingPerformed',false,'TestImagesRead',0,'EValidationScoreDifference',max(abs(scores(:)-expected))));disp('PASS FINAL ROI/segmentation: geometry, loss, augmentation, fallback, features and saved E score.');
end
