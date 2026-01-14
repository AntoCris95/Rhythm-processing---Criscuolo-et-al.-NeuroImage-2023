
function More_PhasePlots_ChsOI_AC(loadName)

load(loadName) 
% load(saveName3)
PlotBins = 10;

% Pre-allocate
ALLangles = nan(size(ANGLES1));

% Channels of interest
chLabels = 'E:\DATA\Humans - Beatit\DATAproc\chs_OI.mat';
load(chLabels); %chs_OI

if ~strcmp(getenv('COMPUTERNAME'), 'ACRISCUOLO')
    outdir = fullfile('C:\Users\p70068941\OneDrive\Work\UM\BAND\Writing\Subjective Rhythmization\Humans - BeatIt\Figures\More Phase Synch');
else
    outdir = fullfile('C:\Users\anton\OneDrive\Work\UM\BAND\Writing\Subjective Rhythmization\Humans - BeatIt\Figures\More Phase Synch');
end

% Single-subj, single-chs phase plots
% Just a few samples from 192 trials (there would  be too many figures)

for ss = 1:size(ANGLES1,1)
    
    fprintf('\nWorking on Subj %d\n', ss)

    SubjName = sprintf('Subj%d', ss);
    outdir2 = fullfile(outdir, 'Raw Phase', SubjName);
    
    tmptrls = sort(unique(randi(size(ANGLES1,2),[1,20]))); % 4 looping - will be used twice
    
    for tr = tmptrls
        
        figure; fullScreenFig
        
        for cc = 1:size(ANGLES1,3)
            
            angles1 = squeeze(ANGLES1(ss,tr,cc,:));
            
            subplot(3,6,cc);
            polarhistogram(angles1(abs(angles1) > 0),PlotBins, 'facecolor', 'b');
            a = gca; a.RLim = a.RLim * 1.2; a.FontWeight = 'bold';
            set(gcf, 'Name', sprintf('Subj%d Seq%d', ss, tr))
            title(chs_OI{cc}, 'fontsize', 12); %
            
        end
        saveFigures_AC(outdir2); close all
    end

    % Scale to the most represented angle
    % First save angles, then plot just a few
    
    for tr = 1:size(ANGLES1,2)
        for cc = 1:size(ANGLES1,3)
            
            angles1 = squeeze(ANGLES1(ss,tr,cc,:));
            prob = histogram(round(angles1,1), length(angles1), 'normalization', 'probability');
            [val,pos] = max(prob.Values); close
            
            angles1_tmp = sort(angles1);
            %         angles1_tmp = abs(circ_dist(angles1_tmp, angles1_tmp(pos)));
            angles1_tmp = abs(angles1_tmp - angles1_tmp(pos));
            
            ALLangles(ss,tr,cc,:) = angles1_tmp; % store for GAs, and GGAs
        end
    end
    
    % Ok, now plot a few
    
    outdir2 = fullfile(outdir, 'Relative Phase', SubjName);
    
    for tr = tmptrls

        figure; fullScreenFig

        for cc = 1:size(ANGLES1,3)
            
            % retrieve from ALLangles
            angles1_tmp = squeeze(ALLangles(ss,tr,cc,:));
            
            subplot(3,6,cc);
            polarhistogram(angles1_tmp(abs(angles1_tmp) > 0),PlotBins, 'facecolor', 'b');
            a = gca; a.RLim = a.RLim * 1.2; a.FontWeight = 'bold';
            set(gcf, 'Name', sprintf('Subj%d Seq%d', ss, tr))
            title(chs_OI{cc}, 'fontsize', 12); 
            
        end
        saveFigures_AC(outdir2); close all
    end


    % and the pooling across chs and trials

    figure; set(gcf, 'name', sprintf('Pooling %s',SubjName), 'color', 'white');

    angles1_tmp = squeeze(ALLangles(ss,:,:,:));

    polarhistogram(angles1_tmp(abs(angles1_tmp) > 0),PlotBins, 'facecolor', 'b');
    a = gca; a.RLim = a.RLim * 1.2; a.FontWeight = 'bold';
    title(sprintf('Pooling %s', SubjName), 'fontsize', 12);

    saveFigures_AC(outdir2); close all

end

% Last thing, pooling across subjects

figure; set(gcf, 'name', 'Relative phase Diff, Pooling across subj', 'color', 'white', 'Position', [422 394 322 261]);

angles1_tmp = reshape(ALLangles, [numel(ALLangles), 1]);

polarhistogram(angles1_tmp(abs(angles1_tmp) > 0),PlotBins, 'facecolor', 'b');
a = gca; a.RLim = a.RLim * 1.2; a.FontWeight = 'bold'; a.FontSize = 12;
title('Relative phase Diff, Pooling across subj', 'fontsize', 12);

saveFigures_AC(fullfile(outdir, 'Relative Phase'));
save(loadName, 'DATA', 'ANGLES1', 'ANGLES2', 'ALLangles', 'GA_MVL', 'GA_MVLpost', 'GA_MVLrand', 'MVLavg', 'MVLavgPost', 'MVLavgRand', '-v7.3');

