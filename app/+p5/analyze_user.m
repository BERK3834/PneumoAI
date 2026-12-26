function r=analyze_user(b,path,explain)
[~,rgb,decoder]=p5.read_user(path);tmp=[tempname '.png'];imwrite(rgb,tmp);cleanup=onCleanup(@()delete(tmp));
r=p4.analyze(b,tmp,explain);r.Source=string(path);r.Decoder=decoder;
% p4.analyze applies the recorded D/E input contract.
end
