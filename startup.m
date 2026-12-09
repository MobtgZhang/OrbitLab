root = fileparts(mfilename('fullpath'));
if (isempty(root)), root = pwd(); endif
addpath(root, fullfile(root, 'scenarios'), fullfile(root, 'benchmarks'));
addpath(genpath(fullfile(root, 'src')));
clear root;
