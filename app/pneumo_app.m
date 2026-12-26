function fig=pneumo_app(modelPath,visible,lang)
key=pf.app_model;if nargin<1||isempty(modelPath),modelPath=pf.model(key);end;if nargin<2,visible='on';end;if nargin<3,lang=getpref('PneumoAI','Language','TR');end
b=p4.load_model(modelPath);assert(b.ModelKey==key,'p4:Config','Model must match app_model in config.json.');s=p5.strings(lang);result=[];busy=false;imagePath='';bg=[244 245 247]/255;ink=[31 42 68]/255;accent=[193 106 56]/255;
fig=uifigure('Name','PneumoAI','Position',[80 80 1280 850],'Visible',visible,'Color',bg);g=uigridlayout(fig,[4 1],'RowHeight',{40,48,'1x',28},'Padding',[22 16 22 12],'BackgroundColor',bg);uilabel(g,'Text','PneumoAI','FontSize',24,'FontWeight','bold','FontColor',ink);
tool=uigridlayout(g,[1 5],'ColumnWidth',{150,130,55,90,'1x'},'Padding',[0 0 0 0],'BackgroundColor',bg);open=uibutton(tool,'Text',s.open,'ButtonPushedFcn',@choose);exp=uibutton(tool,'Text',s.export,'Enable','off','ButtonPushedFcn',@saveResult);ll=uilabel(tool,'Text',s.language);dd=uidropdown(tool,'Items',{'TR','EN'},'Value',upper(lang),'ValueChangedFcn',@(a,e)setLanguage(a.Value));status=uilabel(tool,'Text',s.ready,'WordWrap','on');
body=uigridlayout(g,[1 2],'ColumnWidth',{'3x','2x'},'Padding',[0 0 0 0],'BackgroundColor',bg);tabs=uitabgroup(body,'SelectionChangedFcn',@tabChanged);tab=gobjects(5,1);ax=gobjects(4,1);names={s.original,s.processed,s.heat,s.lung,s.details};
for i=1:5,tab(i)=uitab(tabs,'Title',names{i});tg=uigridlayout(tab(i),[1 1],'BackgroundColor','white');if i<5,if i==4,tg.RowHeight={'1x',60};end;ax(i)=uiaxes(tg);ax(i).Toolbar.Visible='off';ax(i).XTick=[];ax(i).YTick=[];if i==4,lungNote=uilabel(tg,'Text',s.fullNote,'WordWrap','on','FontSize',12);end;else,tg.RowHeight={150,'1x'};info=uitextarea(tg,'Editable','off','FontSize',12);ft=uitable(tg,'ColumnName',{s.feature,s.value},'RowName',{});end;end
card=uipanel(body,'BackgroundColor','white','BorderColor',[.85 .86 .88]);cg=uigridlayout(card,[6 1],'RowHeight',{30,65,230,45,90,'1x'},'Padding',[24 24 24 20],'BackgroundColor','white');rh=uilabel(cg,'Text',s.result,'FontSize',13);label=uilabel(cg,'Text',s.waiting,'FontSize',26,'FontWeight','bold','FontColor',ink);sa=uiaxes(cg);sa.Toolbar.Visible='off';sn=uilabel(cg,'Text',s.scoreNote,'FontSize',12,'WordWrap','on','FontColor',[.4 .42 .46]);fn=uilabel(cg,'Text',s.fullNote,'FontSize',13,'WordWrap','on');region=uilabel(cg,'Text','','WordWrap','on','VerticalAlignment','top','FontSize',12);foot=uilabel(g,'Text',s.footer,'FontSize',12,'FontColor',[.4 .42 .46]);
fig.UserData=struct('Result',[],'RunImage',@runImage,'EnsureHeat',@ensureHeat,'SetLanguage',@setLanguage,'Language',lang);refresh;
 function refresh
  s=p5.strings(lang);open.Text=s.open;exp.Text=s.export;ll.Text=s.language;dd.Value=lang;rh.Text=s.result;sn.Text=s.scoreNote;d=p5.describe(key,result,lang);fn.Text=d.Note;foot.Text=s.footer;names={s.original,s.processed,s.heat,s.lung,s.details};for k=1:5,tab(k).Title=names{k};end;ft.ColumnName={s.feature,s.value};
  lungNote.Text=d.Note;info.Value={d.ModelName,d.Decision,[s.method ': ' d.Method],[s.hash ': ' char(b.ModelSHA256)],d.Crop,d.Geometry};scores=[0 0 0];label.Text=s.waiting;region.Text='';
  if ~isempty(result),scores=result.Scores;labels={s.normal,s.bacterial,s.viral};[~,ix]=max(scores);label.Text=labels{ix};region.Text='';lungNote.Text=d.Note;ft.Data=[featureNames(s),num2cell(result.Features(:))];end
  cla(sa);bars=barh(sa,1:3,100*scores,.48,'FaceColor','flat','EdgeColor','none');bars.CData=repmat([.75 .78 .82],3,1);if ~isempty(result),[~,j]=max(scores);bars.CData(j,:)=accent;end
  sa.YTick=1:3;sa.YTickLabel={s.normal,s.bacterial,s.viral};sa.YDir='reverse';sa.XLim=[0 115];sa.YLim=[.4 3.6];sa.XTick=[];sa.Box='off';sa.FontSize=13;sa.YColor=ink;sa.XColor='none';for j=1:3,text(sa,max(2,100*scores(j)+2),j,sprintf('%.1f%%',100*scores(j)),'FontSize',12);end
  fig.UserData.Result=result;fig.UserData.Language=lang;
 end
 function setLanguage(value)
  lang=char(value);setpref('PneumoAI','Language',lang);refresh;if isempty(result),status.Text=s.ready;else,status.Text=s.done;end
 end
 function choose(~,~)
  [f,p]=uigetfile({'*.jpg;*.jpeg;*.png;*.webp;*.tif;*.tiff;*.bmp;*.gif',s.images;'*.*',s.files});if isequal(f,0),return;end;runImage(fullfile(p,f));
 end
 function d=startBusy
  busy=true;open.Enable='off';exp.Enable='off';dd.Enable='off';status.Text=s.loading;drawnow;d=[];if strcmp(fig.Visible,'on'),d=uiprogressdlg(fig,'Title',s.loading,'Message',s.loading,'Indeterminate','on');end
 end
 function stopBusy(d)
  if ~isempty(d),close(d);end;busy=false;open.Enable='on';dd.Enable='on';if ~isempty(result),exp.Enable='on';end;drawnow
 end
 function runImage(path)
  result=[];imagePath=path;for j=1:4,cla(ax(j));end;ft.Data=[];refresh;d=startBusy;
  try
   result=p5.analyze_user(b,path,false);imshow(result.Original,'Parent',ax(1));imshow(result.Processed,'Parent',ax(2));imshow(result.Original,'Parent',ax(3));imshow(result.Original,'Parent',ax(4));if any(result.Mask(:)),hold(ax(4),'on');contour(ax(4),double(result.Mask),[.5 .5],'Color',accent,'LineWidth',1.4);hold(ax(4),'off');end
   if result.MaskUsedForPrediction,bb=result.CropBox;hold(ax(4),'on');rectangle(ax(4),'Position',[bb(1:2),bb(3:4)-bb(1:2)],'EdgeColor',accent,'LineStyle','--');hold(ax(4),'off');end
   tabs.SelectedTab=tab(1);refresh;status.Text=s.done;
  catch err,result=[];refresh;status.Text=s.error;stopBusy(d);if strcmp(visible,'off'),rethrow(err);end;return
  end;stopBusy(d);
 end
 function tabChanged(~,~)
  if ~busy&&tabs.SelectedTab==tab(3),ensureHeat;end
 end
 function ensureHeat
  if isempty(result)||~isempty(result.Heatmap)||busy,return;end;d=startBusy;
  try
   r=p5.analyze_user(b,imagePath,true);assert(max(abs(r.Scores-result.Scores))<1e-6);result=r;if r.HeatmapStatus~="completed",error('p5:Heat','Heat map failed');end
   imshow(result.Original,'Parent',ax(3));hold(ax(3),'on');h=imagesc(ax(3),result.Heatmap);h.AlphaData=.4*isfinite(result.Heatmap);colormap(ax(3),turbo);hold(ax(3),'off');refresh;status.Text=s.done;
  catch err,status.Text=s.heatError;stopBusy(d);if strcmp(visible,'off'),rethrow(err);end;return
  end;stopBusy(d);
 end
 function saveResult(~,~)
  if isempty(result),return;end;p=uigetdir(pwd,s.folder);if isequal(p,0),return;end;out=fullfile(p,['PneumoAI_' char(datetime('now','Format','yyyyMMdd_HHmmss_SSS'))]);try,p4.export_result(result,out,lang);status.Text=[s.saved out];catch,status.Text=s.exportError;end
 end
end
function names=featureNames(s)
names=cell(28,1);k=0;for r=string({s.regionFull,s.left,s.right}),for d=1:2,for m=string({s.contrast,s.homogeneity,s.energy,s.correlation}),k=k+1;names{k}=char(r+" / d="+d+" / "+m);end;end;end;names(25:28)={s.mean;s.sd;s.p10;s.p90};
end
