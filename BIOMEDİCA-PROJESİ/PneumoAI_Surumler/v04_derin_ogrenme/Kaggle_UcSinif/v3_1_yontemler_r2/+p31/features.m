function f=features(a)
mid=floor(size(a,2)/2); parts={a,a(:,1:mid),a(:,mid+1:end)}; f=[];
for k=1:3
 for d=1:2
  g=graycomatrix(parts{k},'NumLevels',16,'GrayLimits',[0 1], ...
   'Offset',d*[0 1;-1 1;-1 0;-1 -1],'Symmetric',true);
  s=graycoprops(g,{'Contrast','Homogeneity','Energy','Correlation'});
  v=[mean(s.Contrast),mean(s.Homogeneity),mean(s.Energy),mean(s.Correlation)];
  v(~isfinite(v))=0; f=[f v]; %#ok<AGROW>
 end
end
x=sort(double(a(:))); q=x(max(1,round([.1 .9]*numel(x))));
f=[f mean(x) std(x) q(:)']; assert(numel(f)==28 && all(isfinite(f)));
end
