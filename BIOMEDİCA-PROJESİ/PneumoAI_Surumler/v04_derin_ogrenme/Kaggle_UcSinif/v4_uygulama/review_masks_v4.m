function review_masks_v4(folder)
% Human review of reference masks; never shows algorithm predictions.
o=detectImportOptions(fullfile(folder,'mask_manifest.csv'),'TextType','string','Delimiter',',');
T=readtable(fullfile(folder,'mask_manifest.csv'),o); assert(height(T)==40);
for i=1:40, assert(isfile(fullfile(folder,'masks',T.ID(i)+".png")),'p4:MissingMask','Once 40 maskeyi cizin.'); end
k=1; seen=false(40,1); fig=uifigure('Name','PneumoAI | Referans maske incelemesi','Position',[100 100 1100 700]);
g=uigridlayout(fig,[3 2]); g.RowHeight={40,'1x',50};
label=uilabel(g,'Text',''); label.Layout.Column=[1 2];
ax1=uiaxes(g); ax2=uiaxes(g);
bar=uigridlayout(g,[1 4]); bar.Layout.Column=[1 2];
uibutton(bar,'Text','Onceki','ButtonPushedFcn',@(~,~)move(-1));
uibutton(bar,'Text','Sonraki','ButtonPushedFcn',@(~,~)move(1));
uibutton(bar,'Text','Bu referansi kontrol ettim','ButtonPushedFcn',@mark);
finish=uibutton(bar,'Text','Ikinci kisi onayi','Enable','off','ButtonPushedFcn',@approve);
show;
 function move(delta), k=max(1,min(40,k+delta)); show; end
 function show
  image=cxr.read_image(T.Path(k)); mask=imread(fullfile(folder,'masks',T.ID(k)+".png"))>0;
  assert(isequal(size(image),size(mask)) && any(mask(:)),'p4:Mask','Referans boyutu/boslugu hatali.');
  imshow(image,'Parent',ax1); title(ax1,'Orijinal');
  imshow(repmat(image,1,1,3),'Parent',ax2); hold(ax2,'on'); contour(ax2,double(mask),[.5 .5],'Color',[0 .8 .8],'LineWidth',1.5); hold(ax2,'off'); title(ax2,'Insan referansi');
  label.Text=sprintf('%d / 40 | %s | Kontrol edilen: %d',k,T.ID(k),sum(seen));
 end
 function mark(~,~), seen(k)=true; if all(seen), finish.Enable='on'; end; show; end
 function approve(~,~)
  names=inputdlg({'Cizen kisi','Kontrol eden kisi'},'Gercek ekip bilgileri',[1 50]); if isempty(names),return;end
  try, approve_masks_v31(folder,names{1},names{2}); uialert(fig,'Referanslar kilitlendi. evaluate_masks_v31 komutuyla olcebilirsiniz.','Tamamlandi'); finish.Enable='off';
  catch err, uialert(fig,err.message,'Onay tamamlanamadi'); end
 end
end
