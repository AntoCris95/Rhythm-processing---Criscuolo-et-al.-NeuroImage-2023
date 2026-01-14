

function Plot_Dynamics(sess, BSLcorr)


% Set up

if nargin < 1
sess = input('Session number?');
BSLcorr= input('Use BSL-corrected data? 0= No, 1= Yes');
end

datatype= 0; disp('Using simple (0) data ');
datadir = getSessDir(sess);
datadir.output = fullfile(datadir.sess, 'DATAproc');

if BSLcorr == 1
    
    outdir= fullfile(datadir.output, 'TFR', 'BSLcorr');
    files = dir(fullfile(outdir, 'bl cwt*.mat'));
    
else
    
    outdir= fullfile(datadir.output, 'TFR', 'meancorr');
    files = dir(fullfile(outdir, 'avg meancorr*.mat'));
    
end

lwdata= load(fullfile(datadir.main, 'TFRheader.mat'));
header = lwdata.header; clear lwdata

% Define data of interest

Comparisons = {'STD s-w', 'DEV s-w', 'STD-DEV'};
PlannedContrasts(1,:) = [2,3];
PlannedContrasts(2,:) = [5,6];
PlannedContrasts(3,:) = [1,4];

Labels= {'STD', 'STDs', 'STDw', 'DEV', 'DEVs', 'DEVw'};


% Load in data

Ndatasets= size(files,1);

% Define position of eventName in the header.name string

EventName= strsplit(files(1).name, ' ');
Pos= length(EventName)-1;

% Retrieve event codes

for ff = 1:Ndatasets
    event = strsplit(files(ff).name, ' ');
    EventCode{ff} = event{Pos};
end

% Determine event types

ff = 1; ee = 1;
while ff < Ndatasets
    Events{ee}= EventCode{ff};
    [ind] = find(strcmp(EventCode{ff}, EventCode));
    ff = ind(end)+1; ee = ee+1;
end

EventTypes= length(Events);


% Concatenate datasets of interest

saveName= fullfile(outdir, 'Results', 'Plot_Dynamics.mat');

if ~exist(saveName)
    
    for comp = 1:length(Comparisons)
        
        Data= [];
        
        for i= PlannedContrasts(comp,:)
            
            %         try
            
            indi= [];
            
            if i == 1 % STD
                
                %         GAEvents= {'31', '41', '51', '61', '71', '81', ...
                %             '91', '101', '111', '121', '131'};
                
                GAEvents= {'51', '61', '71', '81', ...
                    '91', '101'};
                
            elseif i == 2 % STDs
                
                %         GAEvents= {'31', '51', '71', '91', '111', '131'};
                
                GAEvents= {'51', '71', '91'};
                
            elseif i == 3 % STDw
                
                %         GAEvents= {'41', '61', '81', '101','121'}; %'121' is noisy
                
                GAEvents= {'61', '81', '101'}; %'121' is noisy
                
            elseif i == 4 % DEV
                
                GAEvents= {'82', '92','102','112'};
                
            elseif i == 5 % DEVs
                
                GAEvents= {'92','112'};
                
            elseif i == 6  % DEVw
                
                GAEvents= {'82','102'};
                
            end
            
            for l= 1:length(GAEvents)
                [ind]= find(strcmp(string(EventCode), GAEvents(l)));
                indi= [indi ind];
            end
            
            % Load in data
            
            for l=1:length(indi)
%                 try
                    load(fullfile(outdir, files(indi(l)).name));
                    Data(l,:,:)= squeeze(nanmean(data(:,end,:,:,:,:),1));
                    clear data
%                 end
            end
            
            data(1,:,:,:) = Data;
            
            % Define Time frame of interest
            
            TOF= [-0.4 0.5];
            
            Time= linspace(-1,1,size(data,4));
            [TimeInd]= find(Time >= TOF(1) & Time <= TOF(2));
            Time= Time(TimeInd);
            
            % More param 2 use
            
            Fqs= 0.5: 0.5: 40;
            NElements = size(data,2);
            
            % Let's re-organize data according to frequencies:
            
            %Alpha
            
            alpha1= [];
            alpha1.time= Time;
            Fq= find(Fqs >= 9 & Fqs <= 13);
            alpha1.nanmean= squeeze(nanmean(nanmean(data(:, :, Fq, TimeInd),3),2));
            alpha1.SE= (std(squeeze(nanmean(data(:, :, Fq, TimeInd),3)), 'omitnan'))/sqrt(length(Fq)+NElements);
            
            %Beta
            
            beta1= [];
            beta1.time= Time;
            Fq= find(Fqs >= 12 & Fqs <= 25);
            beta1.nanmean= squeeze(nanmean(nanmean(data(:, :, Fq, TimeInd),3),2));
            beta1.SE= (std(squeeze(nanmean(data(:, :, Fq, TimeInd),3)), 'omitnan'))/sqrt(length(Fq)+NElements);
            
            %Low-Beta
            
            lowbeta1= [];
            lowbeta1.time= Time;
            Fq= find(Fqs >= 12 & Fqs <= 20);
            lowbeta1.nanmean= squeeze(nanmean(nanmean(data(:, :, Fq, TimeInd),3),2));
            lowbeta1.SE= (std(squeeze(nanmean(data(:, :, Fq, TimeInd),3)), 'omitnan'))/sqrt(length(Fq)+NElements);
            
            %High-Beta
            
            highbeta1= [];
            highbeta1.time= Time;
            Fq= find(Fqs >= 20 & Fqs <= 25);
            highbeta1.nanmean= squeeze(nanmean(nanmean(data(:, :, Fq, TimeInd),3),2));
            highbeta1.SE= (std(squeeze(nanmean(data(:, :, Fq, TimeInd),3)), 'omitnan'))/sqrt(length(Fq)+NElements);
            
            
            if i == 1
                
                STD = [];
                STD.alpha= alpha1;
                STD.beta= beta1;
                STD.lowbeta= lowbeta1;
                STD.highbeta= highbeta1;
                
            elseif i == 2
                
                STDs = [];
                STDs.alpha= alpha1;
                STDs.beta= beta1;
                STDs.lowbeta= lowbeta1;
                STDs.highbeta= highbeta1;
                
            elseif i == 3
                
                STDw = [];
                STDw.alpha= alpha1;
                STDw.beta= beta1;
                STDw.lowbeta= lowbeta1;
                STDw.highbeta= highbeta1;
                
            elseif i == 4
                
                DEV = [];
                DEV.alpha= alpha1;
                DEV.beta= beta1;
                DEV.lowbeta= lowbeta1;
                DEV.highbeta= highbeta1;
                
            elseif i == 5
                
                DEVs = [];
                DEVs.alpha= alpha1;
                DEVs.beta= beta1;
                DEVs.lowbeta= lowbeta1;
                DEVs.highbeta= highbeta1;
                
            elseif i == 6
                
                DEVw = [];
                DEVw.alpha= alpha1;
                DEVw.beta= beta1;
                DEVw.lowbeta= lowbeta1;
                DEVw.highbeta= highbeta1;
                
            end 
        end
    end
    
    % Save
    save(saveName, Labels{:});
    
    
else
    load(saveName)
end

%% Let's plot

ch = 1; % Reminder: there's only one channel, the FC avg

% Order

figOrd(1,:)= 1:4;
figOrd(2,:)= 5:8;
figOrd(3,:)= 9:12;

% Single plots

for i = 1:length(Comparisons)
    for ee = 1:2 % two elements per plot
        
        n = 1;
        
        if i == 1 && ee == 1
            
            alpha1 = STDs.alpha;
            beta1= STDs.beta;
            lowbeta1 = STDs.lowbeta;
            highbeta1 = STDs.highbeta;
            
        elseif i == 1  && ee == 2
            
            alpha1 = STDw.alpha;
            beta1= STDw.beta;
            lowbeta1 = STDw.lowbeta;
            highbeta1 = STDw.highbeta;
        
        elseif i == 2  && ee == 1
            
            alpha1 = DEVs.alpha;
            beta1= DEVs.beta;
            lowbeta1 = DEVs.lowbeta;
            highbeta1 = DEVs.highbeta;
        
        elseif i == 2  && ee == 2
            
            alpha1 = DEVw.alpha;
            beta1= DEVw.beta;
            lowbeta1 = DEVw.lowbeta;
            highbeta1 = DEVw.highbeta;
            
        elseif i == 3 && ee == 1
            
            alpha1 = STD.alpha;
            beta1= STD.beta;
            lowbeta1 = STD.lowbeta;
            highbeta1 = STD.highbeta;
            
        elseif i == 3  && ee == 2
            
            alpha1 = DEV.alpha;
            beta1= DEV.beta;
            lowbeta1 = DEV.lowbeta;
            highbeta1 = DEV.highbeta;
            
        end

        if ee == 1, Colors = '-b'; else Colors = '-r'; end
        
        figure(figOrd(i,n)); hold on
        box off, set(gcf,'color','w')
        shadedErrorBar(alpha1.time, alpha1.nanmean, alpha1.SE, Colors);
        title([Comparisons{i} ' Alpha avg ch'])
        
        plot1=gcf; plot1= plot1.CurrentAxes;
        plot1.FontSize = 12;
        plot1.FontWeight = 'bold';
        xlabel('\fontsize{9} Time (s)', 'fontweight', 'bold')
        ylabel('\fontsize{9} Norm % change', 'fontweight', 'bold')
        %     legend(Labels)
        n = n+1;
        
        figure(figOrd(i,n)); hold on
        box off, set(gcf,'color','w')
        shadedErrorBar(beta1.time, beta1.nanmean, beta1.SE, Colors);
        title([Comparisons{i} ' Beta avg ch'])
        
        plot1=gcf; plot1= plot1.CurrentAxes;
        plot1.FontSize = 12;
        plot1.FontWeight = 'bold';
        xlabel('\fontsize{9} Time (s)', 'fontweight', 'bold')
        ylabel('\fontsize{9} Norm % change', 'fontweight', 'bold')
        %     legend(Labels)
        n = n+1;
        
        figure(figOrd(i,n)); hold on
        box off, set(gcf,'color','w')
        shadedErrorBar(lowbeta1.time, lowbeta1.nanmean, lowbeta1.SE, Colors);
        title([Comparisons{i} ' Lowbeta avg ch'])
        
        plot1=gcf; plot1= plot1.CurrentAxes;
        plot1.FontSize = 12;
        plot1.FontWeight = 'bold';
        xlabel('\fontsize{9} Time (s)', 'fontweight', 'bold')
        ylabel('\fontsize{9} Norm % change', 'fontweight', 'bold')
        %     legend(Labels)
        n = n+1;
        
        figure(figOrd(i,n)); hold on
        box off, set(gcf,'color','w')
        shadedErrorBar(highbeta1.time, highbeta1.nanmean, highbeta1.SE, Colors);
        title([Comparisons{i} ' Highbeta avg ch'])
        
        plot1=gcf; plot1= plot1.CurrentAxes;
        plot1.FontSize = 12;
        plot1.FontWeight = 'bold';
        xlabel('\fontsize{9} Time (s)', 'fontweight', 'bold')
        ylabel('\fontsize{9} Norm % change', 'fontweight', 'bold')
        %     legend(Labels)
        n = n+1;
        

    end
end




