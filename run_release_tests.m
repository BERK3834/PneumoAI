function run_release_tests
% V6.1 validation-only checks; no training or test-set inference.
setup_pneumoai;run_roi_seg_tests;run_v4_tests;
end
