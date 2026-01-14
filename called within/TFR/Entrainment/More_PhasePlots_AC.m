
function More_PhasePlots_AC(loadName)

load(loadName) 
% load(saveName3)
PlotBins = 10;

if ~strcmp(getenv('COMPUTERNAME'), 'ACRISCUOLO')
    outdir = fullfile('C:\Users\p70068941\OneDrive\Work\UM\BAND\Writing\Subjective Rhythmization\Humans - BeatIt\Figures\SSubj Phase synch\Abs Diff');
else
    outdir = fullfile('C:\Users\anton\OneDrive\Work\UM\BAND\Writing\Subjective Rhythmization\Humans - BeatIt\Figures\SSubj Phase synch\Abs Diff');
end

%% Single-subj, single trial phase plots

for ss = 1:size(ANGLES1,1)

    SubjName = sprintf('Subj%d', ss);
    fprintf('\nWorking on Subj %d\n', ss)

    n = 1;
    for tr = 1:size(ANGLES1,2)

        if ismember(tr, 1:24:size(ANGLES1,2))
            figure; fullScreenFig
        end

        angles1 = squeeze(ANGLES1(ss,tr,:,:));
        
        subplot(4,6,n);
        polarhistogram(angles1(abs(angles1) > 0),PlotBins, 'facecolor', 'b');
        a = gca; a.RLim = a.RLim * 1.2; a.FontWeight = 'bold';
        title(sprintf('S %d', tr), 'fontsize', 12); %

        if n >= 24, n = 1; else, n = n+1; end

    end

    outdir2 = fullfile(outdir, SubjName);
    saveFigures_AC(outdir2); close all

    %% Scale to the most represented angle

    n = 1;
    for tr = 1:size(ANGLES1,2)

        if ismember(tr, 1:24:size(ANGLES1,2))
            figure; fullScreenFig
        end
        
        angles1 = squeeze(ANGLES1(ss,tr,:,:));
        
        figure; prob = histogram(round(angles1,1), length(angles1), 'normalization', 'probability');
        [val,pos] = max(prob.Values); close

        angles1_tmp = sort(angles1);
%         angles1_tmp = abs(circ_dist(angles1_tmp, angles1_tmp(pos)));
        angles1_tmp = abs(angles1_tmp - angles1_tmp(pos));

        ALLangles(ss,tr,:,:) = angles1_tmp; % store for GAs, and GGAs

        subplot(4,6,n);
        polarhistogram(angles1_tmp(abs(angles1_tmp) > 0),PlotBins, 'facecolor', 'b');
        a = gca; a.RLim = a.RLim * 1.2; a.FontWeight = 'bold';
        title(sprintf('S %d', tr), 'fontsize', 12);

        if n >= 24, n = 1; else, n = n+1; end

    end

    outdir2 = fullfile(outdir2, 'Diff');
    saveFigures_AC(outdir2); close all

    %% and the GA

    figure; set(gcf, 'name', sprintf('GA %s',SubjName), 'color', 'white');

    angles1_tmp = squeeze(ALLangles(ss,:,:,:));

    polarhistogram(angles1_tmp(abs(angles1_tmp) > 0),PlotBins, 'facecolor', 'b');
    a = gca; a.RLim = a.RLim * 1.2; a.FontWeight = 'bold';
    title(sprintf('GA %s', SubjName), 'fontsize', 12);

    saveFigures_AC(outdir2); close all

end

%% Last thing, GGAs across subjects

figure; set(gcf, 'name', 'Relative phase Diff, GGA across subj', 'color', 'white', 'Position', [422 394 322 261]);

angles1_tmp = reshape(ALLangles, [numel(ALLangles), 1]);

polarhistogram(angles1_tmp(abs(angles1_tmp) > 0),PlotBins, 'facecolor', 'b');
a = gca; a.RLim = a.RLim * 1.2; a.FontWeight = 'bold'; a.FontSize = 12;
title('Relative phase Diff, GGA across subj', 'fontsize', 12);

saveFigures_AC(outdir);
save(loadName, 'DATA', 'ANGLES1', 'ANGLES2', 'MVLavg', 'ALLangles');

