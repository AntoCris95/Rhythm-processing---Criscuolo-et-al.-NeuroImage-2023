%% CheckTriggers

% This script checks that the triggers codes in the log file and the hdr
% file match. In case of mismatch, it provides a list of files to
% rename/check. The renaming has to be done manually!

path = 'E:\DATA\Humans - Beatit';

files = dir(fullfile(path, '*.hdr'));
files2 = dir(fullfile(path, '*.txt'));
n = 1;

for ff = 1:length(files)

event = read_refa8_event(fullfile(path,files(ff).name));

for ee = 1:length(event)
Events(ee) = event(ee).value;
end

Events = unique(Events);

trigs = readtable(fullfile(path, files2(ff).name));
trigs = cell2mat(table2cell(trigs(:,end)));

matching = find(ismember(Events, trigs));

if isempty(matching)
    replace(n) = ff; 
    n= n+1;
end
end

for ff = 1:length(replace)
names{ff} = files2(replace(ff)).name;
end

names

