function results = run_tests()
root = fileparts(mfilename('fullpath'));
addpath(root);
results = runtests(fullfile(root,'tests'));
disp(results);
assert(all([results.Passed]),'Pneumo:TestFailed','One or more tests failed.');
end
