function [label,group] = label(folder,name)
label=""; group="";
if strcmpi(folder,'NORMAL')
    t = regexpi(name,'^(NORMAL2-IM|IM)-(\d+)-\d+(?:[-_]\d+)*\.(jpeg|jpg|png)$','tokens','once');
    if ~isempty(t)
        label="Normal"; group="normal_"+upper(string(t{1}))+"_"+string(str2double(t{2}));
    end
elseif strcmpi(folder,'PNEUMONIA')
    t = regexpi(name,'^person(\d+)_(bacteria|virus)_\d+(?:_\d+)*\.(jpeg|jpg|png)$','tokens','once');
    if ~isempty(t)
        if strcmpi(t{2},'bacteria'), label="Bacterial"; else, label="Viral"; end
        % Conservative shared numeric namespace: not a verified patient ID.
        group="person_"+string(str2double(t{1}));
    end
end
end
