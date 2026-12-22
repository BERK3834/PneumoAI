function s=selection
c=pf.config;s=jsondecode(fileread(fullfile(c.Root,'results','selection.json')));
assert(strcmp(s.Selected,'D')&&strcmp(s.Method,'baseline'),'PneumoAI:Selection','This release is locked to D.');
end
