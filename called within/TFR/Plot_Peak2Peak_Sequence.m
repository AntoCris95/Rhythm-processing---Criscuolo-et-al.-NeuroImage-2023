

function Plot_Peak2Peak_Sequence(Peak,FqOI)

if nargin < 2
    ind = input(sprintf('Which freq do you want to plot? \n1= alpha, 2= beta, 3= lowbeta, 4= highbeta\n'));
    FQS = fieldnames(Peak.ERD);
    FqOI = char(FQS{ind});
end

fprintf('\nPreparing plots for %s fq-band\n', FqOI);

EventCode{1} = {'11', '21', '31', '41', '51', '61', '71', '81', '91', '101'}; % STD
EventCode{2} = {'82', '92','102','112'}; % DEV

% Prepare figure

NSubj = size(Peak.ERD.(FQS{1}).STD,1);

NFigs = 2;
Colors = {'b', 'g'};
Colors2 = {'g', 'b'};
FigLabels{1} = 'STD';
FigLabels{2} = 'DEV';

EventLabels = {'ERD', 'ERS'};

Indi{1} = 1:length(EventCode{1}); % relative to EventCodes
Indi{2} = length(EventCode{1})+1 : length(EventCode{1})+length(EventCode{2});

%% Plotting Single-subj for Fqs of interest

fprintf('\nPlotting Single-subj data')

for ff = 1:NFigs
    for ss = 1:8:NSubj % 4 subj per plot * 2 sess
        
        figure('Color', 'White');
        fig = gcf; fig.Name = [FigLabels{ff} ' ' FqOI];
        hold on
        Pos = [1:2]; % corresponding to 3ERP components
        
        for ii = ss:2:ss+7 % merge 2 sess
            for ERP = 1:2
                
                data = getfield(Peak, EventLabels{ERP});
                data = eval(['data.' FqOI]);
                data = getfield(data, FigLabels{ff});
                
                subplot(4,2,Pos(ERP))
                
                [p,~,mu] = polyfit(1:length(Indi{ff}), squeeze(nanmean(nanmean(data(ii:ii+1,:,:),1),3)), length(Indi{ff})-1);
                f = polyval(p,1:length(Indi{ff}),[],mu); hold on;
                h = plot(1:length(Indi{ff}),f, Colors2{ff}, 'linewidth', 2);
                h.Parent.YLim = [-40 40]; clear h
                h = legend('Polyn fit');
                legend boxoff
                h.AutoUpdate = 'off';
                
                %                 boxplot(squeeze(nanmean(data.Amplitude(ii:ii+1,Indi{ff},:),1))');
                distributionPlot(squeeze(nanmean(data(ii:ii+1,:,:),1))', 'color', Colors{ff})
                title([EventLabels{ERP} sprintf(' Subj%d', round(ii/2))]);
                box off
                
                plot(1:length(Indi{ff}),f, Colors2{ff}, 'linewidth', 2);
                
                xlabel('\fontsize{9} Sequence Pos')
                ylabel('\fontsize{9} Amplitude')
                
            end
            Pos = Pos+2;
        end
    end
end

%% Plotting GAs

fprintf('\nPreparing GA plots')

for ff = 1:NFigs
    
    figure('Color', 'White');
    hold on
    
    for ERP = 1:2
        
        data = getfield(Peak, EventLabels{ERP});
        data = eval(['data.' FqOI]);
        data = getfield(data, FigLabels{ff});
        
        subplot(1,2,ERP)
        
        [p,~,mu] = polyfit(1:length(Indi{ff}), squeeze(nanmean(nanmean(data(:,:,:),1),3)), length(Indi{ff})-1);
        f = polyval(p,1:length(Indi{ff}),[],mu); hold on;
        h = plot(1:length(Indi{ff}),f, Colors2{ff}, 'linewidth', 2);
        h.Parent.YLim = [-15 15]; clear h
        h = legend('Polyn fit');
        legend boxoff
        h.AutoUpdate = 'off';
        
        %         boxplot(data.Amplitude(:,Indi{ff}));
        distributionPlot(squeeze(nanmean(data(:,:,:),1))', 'color', Colors{ff})
        title([FigLabels{ff} ' ' FqOI ' ' EventLabels{ERP} ' Amplitude']); box off
        
        plot(1:length(Indi{ff}),f, Colors2{ff}, 'linewidth', 2)
        
        xlabel('\fontsize{9} Sequence Pos')
        ylabel('\fontsize{9} Amplitude')
        
    end
end

%% Plotting trends

ylims(1,:) = [-.6 .4];
ylims(2,:) = [-.6 .4];

for ff = 1:NFigs
    
    figure('Units','normalized','Position',[0 0 1 1]); % full screen
    f= gcf; f.Color = [1 1 1]; clear f
    hold on
    
    for ERP = 1:2 % ERD, ERS
        
        n = 1; % keeps track of the SubjN (2sess)
        GA = [];  % stores GA per ERP - to plot
        
        for ss = 1:2:NSubj
            
            data = getfield(Peak, EventLabels{ERP});
            data = eval(['data.' FqOI]);
            data = getfield(data, FigLabels{ff});
            
            subplot(1,2,ERP)
            
            Data = normalizeData_AC(data(ss:ss+1,Indi{ff},:));
            
            [p,~,mu] = polyfit(1:length(Indi{ff}), squeeze(nanmean(nanmean(Data,1),3)), length(Indi{ff})-1);
            f = polyval(p,1:length(Indi{ff}),[],mu); hold on; 
            h =  plot(1:length(Indi{ff}),f); box off
            h.Parent.YLim = ylims(ff,:); clear h
            
            GA(n,:) = squeeze(nanmean(nanmean(Data,1),3));
            Labels{n} = sprintf('Subj%d', n);
            
            n = n+1;
        end
        
        plot(1:length(Indi{ff}), mean(GA), 'k', 'linewidth', 2);
        if ERP == 1
            Labels{end+1} = 'GA';
            legend(Labels, 'location', 'southwest'); legend boxoff
        end
        
        title([FigLabels{ff} ' ' FqOI ' ' EventLabels{ERP} ' Amplitude']);
        xlabel('\fontsize{9} Sequence Pos')
        ylabel('\fontsize{9} Amplitude')
         
    end
end

%% Classify Trends of amplitude

Trends = {'Linear trend', 'Binary group', 'Triplet group', 'Other'};

Groups{1} = [];
Groups{2} = [];
Groups{3} = [];
Groups{4} = [];
Pos2Plot = 2:7; % skip the first tone and stop before the DEV pos

ff = 1; % will only consider STD
n = 1; % keeps track of the SubjN (2sess)

for ss = 1:2:NSubj
    
    f1 = figure('Color', 'White');
    f1.Position = [42 146 1283 520];
    
    for ERP = 1:2
        
        data = getfield(Peak, EventLabels{ERP});
        data = eval(['data.' FqOI]);
        data = getfield(data, FigLabels{ff});
        
        subplot(1,2,ERP)
        
        Data = normalizeData_AC(data(ss:ss+1,Pos2Plot,:));
        
        [p,~,mu] = polyfit(Pos2Plot, squeeze(nanmean(nanmean(Data,1),3)), length(Pos2Plot)-1);
        f = polyval(p,Pos2Plot,[],mu); hold on;
        h =  plot(Pos2Plot,f);
        % adjust xaxis
        h.Parent.XAxis.TickValues = h.Parent.XAxis.TickValues(1:2:end);
        %adjust lims
        ylims(ff,1) = min(f) - 0.01;
        ylims(ff,2) = max(f) + 0.01;
        
        h.Parent.YLim = ylims(ff,:); clear h
        
        title([FigLabels{ff} ' ' FqOI ' ' EventLabels{ERP} ' Amplitude']);
        xlabel('\fontsize{9} Sequence Pos')
        ylabel('\fontsize{9} Amplitude')
        
        Labels = sprintf('Subj%d', n);
        legend(Labels); legend boxoff
              
    end
    
     % Classify trend
    
     text2show = sprintf('Linear trend (1), Binary grouping (2),\nTriplet grouping (3) or other (4)?');
     GroupType = input(text2show);
    
     Groups{GroupType} = [Groups{GroupType} n];
     n = n+1;
     close(f1);
end


%% Plot trends after categorization

figure('color', 'white'); hold on
n = 1;
ff = 1; % corresponds to STD
Trends = {'Linear trend', 'Binary group', 'Triplet group', 'Other'};
Pos2Plot = 2:7; % skip the first tone and stop before the DEV pos

for tr = 1:4 % 4 trend types
    for ERP = 1:2
       
        Data = [];
        subplot(4,2,n)
        
        data = getfield(Peak, EventLabels{ERP}); %ERD or ERS
        data = eval(['data.' FqOI]);
        data = getfield(data, FigLabels{1}); %STD
        
        subs = sort([Groups{tr}*2-1 Groups{tr}*2]);
        for ss = 1:2:length(subs)
            tempdata = nanmean(data(subs(ss:ss+1),Pos2Plot,:));
            Data(ss,:,:) = normalizeData_AC(tempdata);
        end
        
        h =  plot(Pos2Plot,squeeze(nanmean(Data,3))); box off
        hold on; h = plot(Pos2Plot,squeeze(nanmean(nanmean(Data,3))),'k', 'linewidth', 2);
        
        try
            ylims(ff,1) = min(Data) - 0.01;
            ylims(ff,2) = max(Data) + 0.01;
            h(1).Parent.YLim = ylims(ff,:); clear h;
        end
        
        % Add legend
        Labels = [];
        for ss = 1:length(Groups{tr})
            Labels{ss} = sprintf('Subj %d', Groups{tr}(ss));
        end
        if ~isempty(Labels) && ismember(n, [1 3 5 7])
            legend(Labels, 'location', 'southwest'); legend boxoff
        end
        
        % Add title
        title(Trends{tr})
        
        % Add xy labels
        if tr == 1
            ylabel(EventLabels{ERP}, 'fontweight', 'bold');
        end
        if n == 7
            xlabel('Sequence pos', 'fontweight', 'bold');
        end
        
        n = n+1;
        
    end
end

% Save group Trends

if exist('Groups', 'var')
    save(fullfile(ResultsDir, [FqOI ' TFR GroupTrends.mat']), 'Groups')
end
