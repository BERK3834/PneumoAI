function r=analyze_user(b,path,explain)
[~,rgb,decoder]=p5.read_user(path);tmp=[tempname '.png'];imwrite(rgb,tmp);cleanup=onCleanup(@()delete(tmp));
r=p4.analyze(b,tmp,explain);r.Source=string(path);r.Decoder=decoder;
% The display mask is supplied by p4.analyze; classification is unchanged.
end
