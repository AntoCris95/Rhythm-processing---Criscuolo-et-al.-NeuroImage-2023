
function ERP_Peak2Peak_Sequence(sess, BSLcorr)

%% Peak-to-Peak Amplitude and Latency

% This function loads in preprocessed (either bsl- or not-bsl-corrected;
% and either ERP of TFR) data, and detects peak amplitude and latecy for
% every event of interest in three time-windows corresponding to
% event-related P50, N100 and P200.
% Then, it generates GAs for all Events.
% These info are stored in a Peak matrix which can be later used to generate
% plots and stats.


% Edited in April 2021
% Written by Antonio Criscuolo


if nargin < 1
    sess = input('Session number?');
    BSLcorr= input('Use BSL-corrected data? 0= No, 1= Yes');
end


% Set up folders

datadir = getSessDir(sess);

if BSLcorr
    outdir1= fullfile(datadir.output, 'ERP', 'BSLcorr');
    files1= dir(fullfile(outdir1, 'blcorr *.mat'));
else
    outdir1= fullfile(datadir.output, 'ERP', 'meancorr');
    files1= dir(fullfile(outdir1, 'meancorr *.mat'));
end

ResultsDir = fullfile(outdir1, 'Results');
lwdata= load(fullfile(datadir.main, 'ERPheader.mat'));
loadName = fullfile(ResultsDir, 'FullData_MAT.mat');
saveName= fullfile(ResultsDir, 'ERP Peaks_MainEvents.mat');

NSubj= datadir.NSubj;

%% Load data mat

if ~exist(loadName)
    Pack_ERPdata(sess, ERPTFR, BSLcorr, datatype)
end
load(loadName)

%% Find peak, amplitude and latency for time-points of interest

% We focus on three ERP components:
% 1: P50. Draw a window of +- 25ms
% 2: N100. Draw a window of +- 25ms
% 3: P200. Draw a window of +- 25ms

if ~exist(saveName)
    
    disp('Creating a new Peak Matrix for Main Events')
    
    Peak= []; % This will store the matrix
    
    %% Find peak, amplitude and latency for time-points of interest
    
    % We focus on three ERP components:
    % 1: P50. Draw a window of +- 20ms
    % 2: N100. Draw a window of +- 20ms
    % 3: P200. Draw a window of +- 20ms
    
    % Define Time frame of interest
    
    fprintf('\nDefining time-windows and proceding to Peaks extraction\n')
    
    TOI = [-0.5 0.5];
    Time = linspace(TOI(1), TOI(2), size(Data,3));
    
    TimePad = 0.06 / 2; % symmetrical padding
    
    % P50
    Event= 0.05;
    TOF= [Event-TimePad Event+TimePad];
    TimeIndP50= find(Time >= TOF(1) & Time <= TOF(2));
    
    % N100
    Event= 0.12;
    TOF= [Event-TimePad Event+TimePad];
    TimeIndN100= find(Time >= TOF(1) & Time <= TOF(2));
    
    % P200
    Event= 0.2;
    TOF= [Event-TimePad Event+TimePad];
    TimeIndP200= find(Time >= TOF(1) & Time <= TOF(2));
    
    [Peak.P50.Amplitude, Tpoint]= nanmean(Data(:,:,:,TimeIndP50),4);
    %     Peak.P50.Latency= Time(TimeIndP50(Tpoint));
    
    [Peak.N100.Amplitude, Tpoint]= nanmean(Data(:,:,:,TimeIndN100),4);
    %     Peak.N100.Latency= Time(TimeIndN100(Tpoint));
    
    [Peak.P200.Amplitude, Tpoint]= nanmean(Data(:,:,:,TimeIndP200),4);
    %     Peak.P200.Latency= Time(TimeIndP200(Tpoint));
    
    
    %% Prepare data for stats
    
    % Take out outliers (> 2SD from mean)
    % Build a new matrix Peak1 with NaN substituting outliers
    
    Peak1= Peak;
    Fact= 2.5; % Factor to multiply to SD
    
    fprintf('\nRemoving outliers according to thresh factor\n')
    
    for ss = 1:NSubj
        for ee = 1:size(Peak1.P50.Amplitude,2)
            
            SD= std(Peak1.P50.Amplitude(ss,ee,:),  'omitnan');
            [ind]= find(abs(Peak1.P50.Amplitude(ss,ee,:)) >= median(Peak1.P50.Amplitude(ss,ee,:), 'omitnan')+Fact*SD);
            
            if length(ind)>0
                Peak1.P50.Amplitude(ss,ee,ind)= NaN;
                Peak1.P50.Latency(ss,ee,ind)= NaN;
            end
            
            SD= std(Peak1.N100.Amplitude(ss,:),  'omitnan');
            [ind]= find(abs(Peak1.N100.Amplitude(ss,:)) >= median(abs(Peak1.N100.Amplitude(ss,:)), 'omitnan')+Fact*SD);
            
            if length(ind)>0
                Peak1.N100.Amplitude(ss,ind)= NaN;
                Peak1.N100.Latency(ss,ind)= NaN;
            end
            
            SD= std(Peak1.P200.Amplitude(ss,ee,:),  'omitnan');
            [ind]= find(abs(Peak1.P200.Amplitude(ss,ee,:)) > median(Peak1.P200.Amplitude(ss,ee,:), 'omitnan')+Fact*SD);
            
            if length(ind)>0
                Peak1.P200.Amplitude(ss,ee,ind)= NaN;
                Peak1.P200.Latency(ss,ee,ind)= NaN;
            end
        end
    end
    
    %% Save these 2 structures
    
    fprintf('\nAnd saving!\n')
    
    save(saveName, 'Peak');
    save(fullfile(ResultsDir, 'ERP Peaks_AllEvents_Corr.mat'), 'Peak1');
    
else
    
    disp('Peak Matrix already exist');
    disp('Loading Peak Matrix');
    load(saveName)
    load(fullfile(ResultsDir, 'ERP Peaks_AllEvents_Corr.mat'))
    
end

%% Plot

EventCode{1} = {'11', '21', '31', '41', '51', '61', '71', '81', '91', '101'}; % STD
EventCode{2} = {'82', '92','102','112'}; % DEV

% Prepare figure

NFigs = 2;
Colors = {'b', 'g'};
Colors2 = {'g', 'b'};
FigLabels{1} = 'STD';
FigLabels{2} = 'DEV';

ERPLabels = {'P50', 'N100', 'P200'};

Indi{1} = 1:length(EventCode{1}); % relative to EventCodes
Indi{2} = length(EventCode{1})+1 : length(EventCode{1})+length(EventCode{2});

%% Plotting Single-subj

fprintf('\nPlotting Single-subj data')

for ff = 1:NFigs
    for ss = 1:8:NSubj % 4 subj per plot * 2 sess
        
        figure('Color', 'White');
        fig = gcf; fig.Name = FigLabels{ff};
        hold on
        Pos = [1:3]; % corresponding to 3ERP components
        
        for ii = ss:2:ss+7 % merge 2 sess
            for ERP = 1:3
                
                data = getfield(Peak1, ERPLabels{ERP});
                
                subplot(4,3,Pos(ERP))
                
                [p,~,mu] = polyfit(1:length(Indi{ff}), squeeze(nanmean(nanmean(data.Amplitude(ii:ii+1,Indi{ff},:),1),3)), length(Indi{ff})-1);
                f = polyval(p,1:length(Indi{ff}),[],mu); hold on;
                h = plot(1:length(Indi{ff}),f, Colors2{ff}, 'linewidth', 2);
                h.Parent.YLim = [-20 20]; clear h
                h = legend('Polyn fit');
                legend boxoff
                h.AutoUpdate = 'off';
                
                %                 boxplot(squeeze(nanmean(data.Amplitude(ii:ii+1,Indi{ff},:),1))');
                distributionPlot(squeeze(nanmean(data.Amplitude(ii:ii+1,Indi{ff},:),1))', 'color', Colors{ff})
                title([ERPLabels{ERP} sprintf(' Subj%d', round(ii/2))]);
                box off
                
                plot(1:length(Indi{ff}),f, Colors2{ff}, 'linewidth', 2);
                
                xlabel('\fontsize{9} Sequence Pos')
                ylabel('\fontsize{9} Amplitude')
                
            end
            Pos = Pos+3;
        end
    end
end

%% Plotting GAs

fprintf('\nPreparing GA plots')

for ff = 1:NFigs
    
    figure('Color', 'White');
    hold on
    
    for ERP = 1:3
        
        data = getfield(Peak1, ERPLabels{ERP});
        
        subplot(1,3,ERP)
        
        [p,~,mu] = polyfit(1:length(Indi{ff}), squeeze(nanmean(nanmean(data.Amplitude(:,Indi{ff},:),1),3)), length(Indi{ff})-1);
        f = polyval(p,1:length(Indi{ff}),[],mu); hold on;
        h = plot(1:length(Indi{ff}),f, Colors2{ff}, 'linewidth', 2);
        h.Parent.YLim = [-5 3]; clear h
        h = legend('Polyn fit');
        legend boxoff
        h.AutoUpdate = 'off';
        
        %         boxplot(data.Amplitude(:,Indi{ff}));
        distributionPlot(squeeze(nanmean(data.Amplitude(:,Indi{ff},:),1))', 'color', Colors{ff})
        title([FigLabels{ff} ' ' ERPLabels{ERP} ' Amplitude']); box off
        
        plot(1:length(Indi{ff}),f, Colors2{ff}, 'linewidth', 2)
        
        xlabel('\fontsize{9} Sequence Pos')
        ylabel('\fontsize{9} Amplitude')
        
    end
end

% 
% %% Plotting trends
% 
% ylims(1,:) = [-.4 .2];
% ylims(2,:) = [-.2 .2];
% 
% for ff = 1:NFigs
%     
%     figure('Units','normalized','Position',[0 0 1 1]); % full screen
%     f= gcf; f.Color = [1 1 1]; clear f
%     hold on
%     
%     for ERP = 1:3 % P50, N100, P200
%         
%         n = 1; % keeps track of the SubjN (2sess)
%         GA = []; % stores GA per ERP - to plot
%         
%         for ss = 1:2:NSubj
%             
%             data = getfield(Peak1, ERPLabels{ERP});
%             
%             subplot(1,3,ERP)
%             
%             Data = normalizeData_AC(data.Amplitude(ss:ss+1,Indi{ff},:));
%             
%             [p,~,mu] = polyfit(1:length(Indi{ff}), squeeze(nanmean(nanmean(Data,1),3)), length(Indi{ff})-1);
%             f = polyval(p,1:length(Indi{ff}),[],mu); hold on;
%             h =  plot(1:length(Indi{ff}),f);
%             h.Parent.YLim = ylims(ff,:); clear h
%             
%             GA(n,:) = squeeze(nanmean(nanmean(Data,1),3));
%             Labels{n} = sprintf('Subj%d', n);
%             
%             n = n+1;
%         end
%         
%         plot(1:length(Indi{ff}), mean(GA), 'k', 'linewidth', 2);
%         if ERP == 1
%             Labels{end+1} = 'GA';
%             legend(Labels, 'location', 'southwest'); legend boxoff
%         end
%         
%         title([FigLabels{ff} ' ' ERPLabels{ERP} ' Amplitude']); box off
%         xlabel('\fontsize{9} Sequence Pos')
%         ylabel('\fontsize{9} Amplitude')
%         
%     end
% end
% 
% 
% %% Classify Trends of amplitude
% 
% Trends = {'Linear trend', 'Binary group', 'Triplet group', 'Other'};
% 
% Groups{1} = [];
% Groups{2} = [];
% Groups{3} = [];
% Groups{4} = [];
% Pos2Plot = 2:7; % skip the first tone and stop before the DEV pos
% 
% ff = 1; % will only consider STD
% n = 1; % keeps track of the SubjN (2sess)
% 
% for ss = 1:2:NSubj
%     
%     f1 = figure('Color', 'White');
%     f1.Position = [42 146 1283 520];
%     
%     for ERP = 1:3
%         
%         data = getfield(Peak1, ERPLabels{ERP});
%         
%         subplot(1,3,ERP)
%         
%         Data = normalizeData_AC(data.Amplitude(ss:ss+1,Pos2Plot,:));
%         
%         [p,~,mu] = polyfit(Pos2Plot, squeeze(nanmean(nanmean(Data,1),3)), length(Pos2Plot)-1);
%         f = polyval(p,Pos2Plot,[],mu); hold on;
%         h =  plot(Pos2Plot,f);
%         ylims(ff,1) = min(f) - 0.01;
%         ylims(ff,2) = max(f) + 0.01;
%         
%         h.Parent.YLim = ylims(ff,:); clear h
%         
%         title([FigLabels{ff} ' ' ERPLabels{ERP} ' Amplitude']); box off
%         xlabel('\fontsize{9} Sequence Pos')
%         ylabel('\fontsize{9} Amplitude')
%         
%         Labels = sprintf('Subj%d', n);
%         legend(Labels); legend boxoff
%         
%     end
%     
%     % Classify trend
%     
%     text2show = sprintf('Linear trend (1), Binary grouping (2),\nTriplet grouping (3) or other (4)?');
%     GroupType = input(text2show);
%     
%     Groups{GroupType} = [Groups{GroupType} n];
%     
%     n = n+1;
%     close(f1)
% end
% 
% 
% 
% %% Plot trends after categorization
% 
% figure('color', 'white'); hold on
% n = 1;
% ff = 1; % corresponds to STD
% Trends = {'Linear trend', 'Binary group', 'Triplet group', 'Other'};
% Pos2Plot = 2:7; % skip the first tone and stop before the DEV pos
% 
% for tr = 1:4 % 4 trend types
%     
%     Data = [];
%     
%     for ERP = 1:length(ERPLabels)
% 
%         subplot(4,3,n)
%         
%         data = getfield(Peak1, ERPLabels{ERP}); %P50, N100, P200
%         data = data.Amplitude;
%         
%         subs = sort([Groups{tr}*2-1 Groups{tr}*2]);
%         for ss = 1:2:length(subs)
%             tempdata = nanmean(data(subs(ss:ss+1),Pos2Plot,:));
%             Data(ss,:,:) = normalizeData_AC(tempdata);
%         end
%         
%         h =  plot(Pos2Plot,squeeze(nanmean(Data,3))); box off
%         hold on; h = plot(Pos2Plot,squeeze(nanmean(nanmean(Data,3))),'k', 'linewidth', 2);
%         
%         try
%         ylims(ff,1) = min(Data) - 0.01;
%         ylims(ff,2) = max(Data) + 0.01;
%         h(1).Parent.YLim = ylims(ff,:); clear h;
%         end
%         
%         % Add legend
%         Labels = [];
%         for ss = 1:length(subs)
%             Labels{ss} = sprintf('Subj %d', Groups{tr}(ss));
%         end
%         if ~isempty(Labels) && ismember(n, [1 4 7 10])
%             legend(Labels, 'location', 'southwest'); legend boxoff
%         end
%         
%         % Add title
%         title(Trends{tr})
%         
%         % Add xy labels
%         if tr == 1
%             ylabel(ERPLabels{ERP}, 'fontweight', 'bold');
%         end
%         if n == 10
%             xlabel('Sequence pos', 'fontweight', 'bold');
%         end
% 
%         n = n+1;
%         
%     end
% end
% 
% % Save group Trends
% 
% if exist('Groups', 'var')
%      save(fullfile(ResultsDir, 'ERP GroupTrends.mat'), 'Groups')
% end
% 


