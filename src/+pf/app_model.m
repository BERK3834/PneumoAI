function key=app_model
c=pf.config;assert(isfield(c,'app_model'),'PneumoAI:Config','Set app_model to E or D in config.json.');
key=string(c.app_model);assert(isscalar(key)&&ismember(key,["E","D"]),'PneumoAI:Config','app_model must be E or D.');
pf.selection; % Preserve and verify the historical D selection separately.
decision=jsondecode(fileread(fullfile(c.Root,'results','deployment_decision.json')));
assert(strcmp(decision.PreRegisteredSelection,'D')&&strcmp(decision.DeployedModel,'E')&&decision.DecidedAfterTestEvaluation,'PneumoAI:Decision','Deployment decision is missing or inconsistent.');
end
