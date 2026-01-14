

function GA_plot_ITC_AC(data, Pad)

% Retrieve field names - SubjN

Names = fieldnames(data);
Onsets = data.(Names{1}).Onsets;

% Put data into common matrices

for subj = 1:length(Names)
    
    ITC1(subj,:) = data.(Names{subj}).ITC1;
    ITC2(subj,:) = data.(Names{subj}).ITC2;
    
    ITC_upEnvPre(subj,:) = data.(Names{subj}).ITC_upEnvPre;
    ITC_upEnvPost(subj,:) = data.(Names{subj}).ITC_upEnvPost;
    
    ITLC_upEnvPre(subj,:) = data.(Names{subj}).ITLC_upEnvPre;
    ITLC_upEnvPost(subj,:) = data.(Names{subj}).ITLC_upEnvPost;

end

% Prepare data for shaded plots

Data.Itc1Mean = nanmean(ITC1);
Data.Itc1SE = std(ITC1) / sqrt(size(ITC1,1));

Data.Itc2Mean = nanmean(ITC2);
Data.Itc2SE = std(ITC2) / sqrt(size(ITC2,1));

Data.ItcEnvPreMean = nanmean(ITC_upEnvPre);
Data.ItcEnvPreSE  = std(ITC_upEnvPre) / sqrt(size(ITC_upEnvPre,1));

Data.ItcEnvPostMean = nanmean(ITC_upEnvPost);
Data.ItcEnvPostSE  = std(ITC_upEnvPost) / sqrt(size(ITC_upEnvPost,1));

Data.ItlcEnvPreMean = nanmean(ITLC_upEnvPre);
Data.ItlcEnvPreSE  = std(ITLC_upEnvPre) / sqrt(size(ITLC_upEnvPre,1));

Data.ItlcEnvPostMean = nanmean(ITLC_upEnvPost);
Data.ItlcEnvPostSE  = std(ITLC_upEnvPost) / sqrt(size(ITLC_upEnvPost,1));


% Prepare for plots

figure('color', 'white');
set(gcf, 'Position', [176 116 1452 847]);

Colors{1} = '-b';
Colors{2} = '-r';

% MaxVals = [0 0.3];


% Plot coherence with imagesc

subplot(6,1,1)

imagesc([Data.ItcEnvPreMean;Data.ItcEnvPostMean]); %, MaxVals
colorbar; box off
a = gca;
a.XAxis.TickValues = [];
a.FontSize = 12;
a.FontWeight = 'bold';

title('GA plots')

% Plot linear coherence with imagesc

subplot(6,1,4)

imagesc([Data.ItlcEnvPreMean;Data.ItlcEnvPostMean]); %, MaxVals
colorbar; box off
a = gca;
a.XAxis.TickValues = [];
a.FontSize = 12;
a.FontWeight = 'bold';


% Adjust time-course with padding for shaded plots

if exist('Pad', 'var')
   
    % Pad data for visualization
    Pad = nan([1 Pad]);

    Data.ItcEnvPreMean = [Pad Data.ItcEnvPreMean];
    Data.ItcEnvPreSE = [Pad Data.ItcEnvPreSE];
    
    Data.ItcEnvPostMean = [Pad Data.ItcEnvPostMean];
    Data.ItcEnvPostSE = [Pad Data.ItcEnvPostSE];
    
    Data.ItlcEnvPreMean = [Pad Data.ItlcEnvPreMean];
    Data.ItlcEnvPreSE = [Pad Data.ItlcEnvPreSE];
    
    Data.ItlcEnvPostMean = [Pad Data.ItlcEnvPostMean];
    Data.ItlcEnvPostSE = [Pad Data.ItlcEnvPostSE];
    
end

TimePlots = 1:length(Data.ItcEnvPreMean);

% Plot time-course of coherence 

subplot(6,2,3:6)
shadedErrorBar(TimePlots,Data.ItcEnvPreMean,Data.ItcEnvPreSE, 'lineProps', Colors{1}); hold on;
fig = shadedErrorBar(TimePlots,Data.ItcEnvPostMean,Data.ItcEnvPostSE, 'lineProps', Colors{2});
%     plot(Time(1:StdOnset(end)), ITC1); Time(1:StdOnset(end))

% Add lines
% fig.Parent.YLim = MaxVals; 
ylimit = fig.mainLine.Parent.YLim;
line([Onsets' Onsets'], ylimit, 'color','k','LineStyle','--');

grid off; box off;
a = gca;
a.XAxis.TickValues = [];
a.FontSize = 12;
a.FontWeight = 'bold';
ylabel('\fontsize{12} ITC', 'fontweight', 'bold')


% Plot time-course of linear coherence 

subplot(6,2,9:12)
shadedErrorBar(TimePlots,Data.ItlcEnvPreMean,Data.ItlcEnvPreSE, 'lineProps', Colors{1}); hold on;
fig = shadedErrorBar(TimePlots,Data.ItlcEnvPostMean,Data.ItlcEnvPostSE, 'lineProps', Colors{2});

% Labels
h = gca; h = h.Children(end); % first event
h2 = gca; h2 = h2.Children(1); % second event
leg = legend([h, h2],{'Pre-DEV', 'Post-DEV'});
leg.AutoUpdate = 'off';
leg.Box = 'off';

% Add lines
% fig.Parent.YLim = MaxVals; 
fig.mainLine.Parent.YLim = [0 0.25];
ylimit = fig.mainLine.Parent.YLim;
line([Onsets' Onsets'], ylimit, 'color','k','LineStyle','--');

grid off; box off;
a = gca;
a.XAxis.TickValues = [];
a.FontSize = 12;
a.FontWeight = 'bold';

xlabel('\fontsize{12} Time (s)', 'fontweight', 'bold')
ylabel('\fontsize{12} ITLC', 'fontweight', 'bold')




% Plot averages

NBins = 15;

figure('color', 'white')

histogram(ITC_upEnvPre, NBins,'FaceColor', 'b'); hold on
histogram(ITC_upEnvPost, NBins,'FaceColor', 'r');
box off
set(gca, 'XLim', [-.1 0.4]);
a = gca; a.YColor = [1 1 1];
a.FontSize = 12;
a.FontWeight = 'bold';
ylabel('ITC');

a = gcf; a.Position = [725 480 467 269];
l = legend; l.String = {'preDEV', 'postDEV'};
legend boxoff

% And stem plots

figure('color', 'white')
stem(nanmean(nanmean(ITC_upEnvPre)), 'filled', '-b', 'linewidth', 2); hold on
stem(1+0.2,nanmean(nanmean(ITC_upEnvPost)), 'filled','-r', 'linewidth', 2);
set(gca, 'XLim', [0.9 1.3]);
% set(gca, 'YLim', [0.09 .11]);

% Last touch
box off; clear a
a = gca; a.XColor = [1 1 1];
a.FontSize = 12;
a.FontWeight = 'bold';
a = gcf; a.Position = [922 300 261 420];

h = legend;
h.String{1} = 'preDEV';
h.String{2} = 'postDEV';
h.String(3:end) = [];
legend boxoff




