

% Plot ERPs for STD on S-w

load('\\fdpmw2527.wired.unimaas.local\ACriscuolo\DATA\Humans - Beatit\DATAproc\ERP\meancorr\Results\FullData_MAT.mat');
load('\\fdpmw2527.wired.unimaas.local\ACriscuolo\DATA\Humans - Beatit\DATAproc\TFR\meancorr\Results\lowbeta RegrModels.mat')

fig2save = fullfile('C:\Users\anton\OneDrive\Work\UM\BAND\Writing\Subjective Rhythmization\Humans - BeatIt\New Figures', 'ERP STD S-w');

fieldNames = fieldnames(BinaryBeat);
PosOI = 1:10; % these correspond to the pre-DEV STD tones in the Full data mat
% NB: 2 sessions per subject, concatenated

ERP_STD = []; % here will put group data

Nplots = length(fieldNames); % N subjects
nrows = floor(sqrt(Nplots));
ncols = ceil(sqrt(Nplots));

figure; fullScreenFig; set(gcf, 'Name', 'STD ERP S-w across participants');

for ss = 1:length(fieldNames)

    subj2use = ss*2-1 : ss*2;
    tmp = BinaryBeat.(fieldNames{ss});
    
    % Distinguish seqN for 2 recording sessions
    % and make distinction between S-w and w-S accent pattern

    seq_Sw = tmp.seqN(tmp.Bcoeff > 0);
    seq_wS = tmp.seqN(tmp.Bcoeff < 0);

    seq_Sw1 = seq_Sw(seq_Sw <= 96);
    seq_Sw2 = seq_Sw(seq_Sw > 96); seq_Sw2 = seq_Sw2 - 96;

    seq_wS1 = seq_wS(seq_wS <= 96);
    seq_wS2 = seq_wS(seq_wS > 96); seq_wS2 = seq_wS2 - 96;

    % Prepare data

    % Strong accents
    data2use_S = squeeze(Data(subj2use(1),PosOI(1:2:end),seq_Sw1,:));
    data2use_S = cat(2,data2use_S, squeeze(Data(subj2use(2),PosOI(1:2:end),seq_Sw2,:)));

    data2use_S = cat(2, data2use_S, squeeze(Data(subj2use(1),PosOI(2:2:end),seq_wS1,:)));
    data2use_S = cat(2, data2use_S, squeeze(Data(subj2use(2),PosOI(2:2:end),seq_wS2,:)));

    % Weak accents
    data2use_w = squeeze(Data(subj2use(1),PosOI(1:2:end),seq_wS1,:));
    data2use_w = cat(2,data2use_w, squeeze(Data(subj2use(2),PosOI(1:2:end),seq_wS2,:)));

    data2use_w = cat(2, data2use_w, squeeze(Data(subj2use(1),PosOI(2:2:end),seq_Sw1,:)));
    data2use_w = cat(2, data2use_w, squeeze(Data(subj2use(2),PosOI(2:2:end),seq_Sw2,:)));
    
    % Prepare group data
    ERP_STD{ss}.Strong = data2use_S;
    ERP_STD{ss}.weak = data2use_w;

    % Prepare single-subj plot

    meanData_S = squeeze(nanmean(nanmean(data2use_S)));
    SE_S = (std(squeeze(nanmean(data2use_S)))) / sqrt(size(data2use_S,2));

    meanData_w = squeeze(nanmean(nanmean(data2use_w)));
    SE_w = (std(squeeze(nanmean(data2use_w)))) / sqrt(size(data2use_w,2));

    subplot(nrows, ncols, ss); hold on
    h1 = shadedErrorBar(Time, meanData_S,SE_S, 'lineprops', 'b');
    h2 = shadedErrorBar(Time, meanData_w,SE_w, 'lineprops', 'r');
    AdjAxes_AC; 

    if ss == 1

        % Add legend

        leg = legend([h1.patch, h2.patch],{'S', 'w'});
        leg.AutoUpdate = 'off';
        leg.Box = 'off';

    end
    
    plot1 = gca;
    Minvals= plot1.YLim(1);
    Maxvals= plot1.YLim(2);

    ylimit = [min(Minvals) max(Maxvals)];
    ylim(ylimit);

    hline = refline([0,0]);
    hline.Color = 'k';
    line([0,0], ylimit, 'color','black','LineStyle','--');
    line([0.3,0.3], ylimit, 'color','black','LineStyle','--');

    xlabel('\fontsize{12} Time (s)', 'fontweight', 'bold')
    ylabel('\fontsize{12} Amplitude uV', 'fontweight', 'bold')


    % Stats

    alpha = .05; %alpha/nperm
    [H,P,CI,STATS] = ttest(squeeze(nanmean(data2use_S)), squeeze(nanmean(data2use_w)));

    % Adjust pvals
    [h, p_crit, adj_ci_cvrg, adj_p]= fdr_bh_pCorr(P,.05,'pdep');

    % Plot stats
    Stars = nan(size(adj_p));
    Stars(find(adj_p < p_crit)) = 1.8;

    subplot(nrows, ncols, ss); hold on
    plot(Time, Stars, '*k');
    leg.String{3} = 'pAdj <.05';

end

% Plot group average

data2use_S = [];
data2use_w = [];

for ss = 1:length(ERP_STD)

    data2use_S = [data2use_S; squeeze(nanmean(ERP_STD{ss}.Strong,2))];
    data2use_w = [data2use_w; squeeze(nanmean(ERP_STD{ss}.weak,2))];

end

figure; set(gcf, 'Color', 'White', 'Name', 'ERPs STD S-w GA across subjects')

% Prepare data 2 plot

meanData_S = nanmean(data2use_S);
SE_S = (std(data2use_S)) / sqrt(size(data2use_S,1));

meanData_w = nanmean(data2use_w);
SE_w = (std(data2use_w)) / sqrt(size(data2use_w,1));

h1 = shadedErrorBar(Time, meanData_S,SE_S, 'lineprops', 'b'); hold on
h2 = shadedErrorBar(Time, meanData_w,SE_w, 'lineprops', 'r');
AdjAxes_AC;

% Add legend

leg = legend([h1.patch, h2.patch],{'S', 'w'});
leg.AutoUpdate = 'off';
leg.Box = 'off';

plot1 = gca;
Minvals= plot1.YLim(1);
Maxvals= plot1.YLim(2);

ylimit = [min(Minvals) max(Maxvals)];
ylim(ylimit);

hline = refline([0,0]);
hline.Color = 'k';
line([0,0], ylimit, 'color','black','LineStyle','--');
line([0.3,0.3], ylimit, 'color','black','LineStyle','--');

xlabel('\fontsize{12} Time (s)', 'fontweight', 'bold')
ylabel('\fontsize{12} Amplitude uV', 'fontweight', 'bold')

% Stats

alpha = .05; %alpha/nperm
[H,P,CI,STATS] = ttest(data2use_S, data2use_w);

% Adjust pvals
[h, p_crit, adj_ci_cvrg, adj_p]= fdr_bh_pCorr(P,.05,'pdep');

% Plot stats
Stars = nan(size(adj_p));
Stars(find(adj_p < p_crit)) = 1.8;

plot(Time, Stars, '*k');
leg.String{3} = 'pAdj <.05';


saveFigures_AC(fig2save)




