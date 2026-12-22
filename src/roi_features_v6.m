function f=roi_features_v6(a,mask)
% Only pairs whose two pixels belong to the mask are counted.
assert(isequal(size(a),size(mask)) && any(mask,'all'));
mid=floor(size(a,2)/2); cols={1:size(a,2),1:mid,mid+1:size(a,2)}; f=[];
for k=1:3
 b=a(:,cols{k}); m=logical(mask(:,cols{k}));
 [~,q]=graycomatrix(b,'NumLevels',16,'GrayLimits',[0 1]);
 for d=1:2
  offsets=d*[0 1;-1 1;-1 0;-1 -1]; G=zeros(16,16,4);
  for j=1:4
   dr=offsets(j,1); dc=offsets(j,2);
   rr=max(1,1-dr):min(size(b,1),size(b,1)-dr);
   cc=max(1,1-dc):min(size(b,2),size(b,2)-dc);
   valid=m(rr,cc)&m(rr+dr,cc+dc); u=q(rr,cc); v=q(rr+dr,cc+dc);
   if any(valid,'all'), g=accumarray([u(valid),v(valid)],1,[16 16]); G(:,:,j)=g+g'; end
  end
  s=graycoprops(G,{'Contrast','Homogeneity','Energy','Correlation'});
  v=[mean(s.Contrast),mean(s.Homogeneity),mean(s.Energy),mean(s.Correlation)];
  v(~isfinite(v))=0; f=[f v]; %#ok<AGROW>
 end
end
x=sort(double(a(mask))); q=x(max(1,round([.1 .9]*numel(x))));
f=[f mean(x) std(x) q(:)']; assert(numel(f)==28&&all(isfinite(f)));
end
