

function SSubj_plot_ITC_AC(saveName2, n, Pad)

load(saveName2);

% MaxVals = [0 0.3];


figure('color', 'white');
set(gcf, 'Position', [176 116 1452 847]);

% Plot coherence with imagesc

subplot(6,1,1)

imagesc([ITC_upEnvPre;ITC_upEnvPost]); %, MaxVals
colorbar; box off
a = gca;
a.XAxis.TickValues = [];
a.FontSize = 12;
a.FontWeight = 'bold';

title(sprintf('Subj%d',n))

% Plot linear coherence with imagesc

subplot(6,1,4)

imagesc([ITLC_upEnvPre;ITLC_upEnvPost]); %, MaxVals
colorbar; box off
a = gca;
a.XAxis.TickValues = [];
a.FontSize = 12;
a.FontWeight = 'bold';


% Add padding to time-course 

if exist('Pad', 'var')
   
    % Pad data for visualization
    Pad = nan([1 Pad]);

    ITC_upEnvPre = [Pad ITC_upEnvPre];
    ITC_upEnvPost = [Pad ITC_upEnvPost];
    
    ITLC_upEnvPre = [Pad ITLC_upEnvPre];
    ITLC_upEnvPost = [Pad ITLC_upEnvPost];
    
end

TimePlots = 1:length(ITC_upEnvPre);


% Plot time-course of coherence 

%     plot(Time(1:StdOnset(end)), ITC1); Time(1:StdOnset(end))

subplot(6,2,3:6)
plot(TimePlots,ITC_upEnvPre, 'linewidth', 2); hold on;
fig = plot(TimePlots,ITC_upEnvPost, 'linewidth', 2);

% Add lines
% fig.Parent.YLim = MaxVals; 
ylimit = fig.Parent.YLim;
line([Onsets' Onsets'], ylimit, 'color','k','LineStyle','--');

grid off; box off;
a = gca;
a.XAxis.TickValues = [];
a.FontSize = 12;
a.FontWeight = 'bold';
ylabel('\fontsize{12} ITC', 'fontweight', 'bold')

% Plot time-course of linear coherence 


subplot(6,2,9:12)

plot(TimePlots,ITLC_upEnvPre, 'linewidth', 2); hold on;
fig = plot(TimePlots,ITLC_upEnvPost, 'linewidth', 2);

% Add lines
% fig.Parent.YLim = MaxVals; 
ylimit = fig.Parent.YLim;
line([Onsets' Onsets'], ylimit, 'color','k','LineStyle','--');

grid off; box off;
a = gca;
a.XAxis.TickValues = [];
a.FontSize = 12;
a.FontWeight = 'bold';


xlabel('\fontsize{12} Time (s)', 'fontweight', 'bold')
ylabel('\fontsize{12} ITLC', 'fontweight', 'bold')

legend('ITC PreDEV', 'ITC PostDEV')
legend boxoff
