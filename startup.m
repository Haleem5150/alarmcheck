root = fileparts(mfilename('fullpath'));
addpath(fullfile(root,'src'), fullfile(root,'tests'));
cd(root);
disp("AlarmCheck paths set.");