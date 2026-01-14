
% function NEW_Montecarlo_perm_AC(subj, ERPTFR, Saveit, BSLcorr, datatype)

%% Cluster-based permutation testing using Montecarlo from Fieldtrip

% This function loads in pre-processed (either bsl- or not-bsl-corrected;
% and either ERP of TFR) data, creates grand-averages and grand-grand-averages
% per event and per session. Next, it sets up statistical analysis by using
% the Fieldtrip toolbox. Here, montecarlo permutation test is employed.
% The obtained probabilty masks are applied to contrasts of interest and
% plots are generated.

% A data structure 'Data_MAT' and a stat structure 'MC_stats' are saved
% in the Results folder as specified in the outdir.



% Created in April 2020
% Written by Antonio Criscuolo



% Set up

% if nargin < 1
    subj = input('Subject number?');
    ERPTFR= input('ERP (1) or TFR (2) analysis?');
    Saveit= input('Save output? 0= No, 1= Yes');
    BSLcorr= input('Use BSL-corrected data? 0= No, 1= Yes');
    if ERPTFR == 2
        datatype= input('Are these simple (0) or complex data (1)?');
    end
% end

if BSLcorr == 0, disp('Using non-bsl corrected data'),
else disp('Using bsl-corrected data'), end

Plotting = 0; %input('Do you want to Plot results? 1= yes');

% Set up folders

datadir = getSubjDir(subj);

if ERPTFR == 2
    if BSLcorr == 1
        outdir= fullfile(datadir.subj, 'TFR', 'BSLcorr');
    else
        outdir= fullfile(datadir.subj, 'TFR', 'noBSLcorr');
    end
    lwdata= load(fullfile(datadir.main, 'TFRheader.mat'));
else
    if BSLcorr == 1
        outdir= fullfile(datadir.subj, 'ERP', 'BSLcorr');
    else
        outdir= fullfile(datadir.subj, 'ERP', 'noBSLcorr');
    end
    lwdata= load(fullfile(datadir.main, 'ERPheader.mat'));
end

Fq= lwdata.header.datasize(5);
saveName= fullfile(outdir, 'Results', 'Data_MAT.mat');
statName= fullfile(outdir, 'Results', 'MC_Stats.mat');

try
    if datatype
        saveName= fullfile(outdir, 'Results', 'complex Data_MAT.mat');
        statName= fullfile(outdir, 'Results', 'complex MC_Stats.mat');
    end
end

% Set up parameters

ChLabels= {'Fz', 'F3', 'F4', 'Cz', 'Pz', 'Ref', 'AvgCh', 'FCch'};
ch= [1:5]; % Select channels of interest
Freqs= {'Delta', 'Theta', 'Alpha', 'Beta', 'Mu', 'Gamma', 'Lowfreq'};

NSessions = datadir.NSessions;

%% Here we go

if ~exist(statName)
    if ~exist(saveName)
        
        disp('Preparing data for Fieldtrip')
        
        % We load in data, create GA for Main Events per session and store all the
        % data in a dummy structure which will be used for stats later
        
        dummy= [];
        dummy.label= {'Fz', 'F3', 'F4', 'Cz', 'Pz'};
        
        if ERPTFR == 1
            dummy.dimord= 'rpt_chan_time';
        else
            dummy.dimord= 'rpt_chan_freq_time';
            dummy.freq= linspace(lwdata.header.ystart,lwdata.header.datasize(5)/2,lwdata.header.datasize(5));
        end
        
        if BSLcorr == 1
            
            % Import bl corrected data (before GA) from main ERP or TFR folder
            
            if ERPTFR == 1
                files= dir(fullfile(outdir, 'bl *.mat'));
            else
                if datatype
                    files= dir(fullfile(outdir, 'bl cwtcomplex*.mat'));
                else
                    files= dir(fullfile(outdir, 'bl cwt *.mat'));
                end
            end
            
        else
            
            % Import no-bsl corrected data
            
            if ERPTFR == 1
                files= dir(fullfile(outdir, 'avg *.mat'));
            else
                if datatype
                    files= dir(fullfile(outdir, 'nocorr cwtcomplex*.mat'));
                else
                    files= dir(fullfile(outdir, 'avg cwt *.mat'));
                end
            end
            
        end
        
        
        Ndatasets= length(files);
        
        Events= {'101', '1013', '102', '1023', '11', '111', '1113', '112', '1123', '1133' ...
            '121', '1213', '1223', '1233', '1243', '131', '1323', '1333', '1343', '1353' ...
            '21', '31', '41', '51', '61', '71', '81', '82', '91', '913', '92'};
        
        EventTypes= length(Events);
        
        % Define position of eventName in the header.name string
        
        EventName= strsplit(files(1).name, ' ');
        Pos= find(strcmp(EventName, '101'));
        SessName= find(strcmp(EventName, 'ep'))+2;
        
        % Get Order of EventCodes
        
        EventName= []; % Retrieve name string
        EventCode= {}; % Retrieve event code
        
        for l= 1:Ndatasets
            EventName= strsplit(files(l).name, ' '); EventCode{l}= EventName{Pos};
            Session= EventName{SessName}; Session= strsplit(Session, '-');
            SessionN(l)= str2num(Session{2});
        end
        
        % Reorganize lists per SessionN
        
        [SessOrdered, order]= sort(SessionN);
        files= files(order);
        EventCode= EventCode(order);
        
        % Define Main events
        
        MainEvents= {'STD', 'STDs', 'STDw', 'DEV', 'DEVs', 'DEVw', ...
            'OneSTDAfterDEV', 'OneSTDAfterDEVs', 'OneSTDAfterDEVw', ...
            'STDAfterDEV', 'STDAfterDEVs', 'STDAfterDEVw', 'origSTDAfterDEVs', 'origSTDAfterDEVw'};
        
        STDs= {'31', '51', '71', '91', '111', '131'};
        STDw= {'41', '61', '81', '101', '121'};
        DEVs= {'92', '112'};
        DEVw= {'82', '102'};
        OneSTDAfterDEVs= {'913', '1113'};
        OneSTDAfterDEVw= {'1013', '1213'};
        STDAfterDEVs= {'1013', '1113', '1133', '1213', '1233', '1333', '1353', '913'};
        STDAfterDEVw= {'1023', '1123', '1223', '1243', '1323', '1343'};
        
        origSTDAfterDEVw= {'1013', '1023','1213', '1233','1223', '1243'};
        origSTDAfterDEVs= {'1113', '1123', '1133', '1323', '1343', '1333', '1353', '913'};
            
        % Organize conditions
        
        Cond1= [cellstr(STDs) cellstr(STDw)];
        Cond2= cellstr(STDs);
        Cond3= cellstr(STDw);
        
        Cond4= [cellstr(DEVs) cellstr(DEVw)];
        Cond5= cellstr(DEVs);
        Cond6= cellstr(DEVw);
        
        Cond7= [cellstr(OneSTDAfterDEVs) cellstr(OneSTDAfterDEVw)];
        Cond8= cellstr(OneSTDAfterDEVs);
        Cond9= cellstr(OneSTDAfterDEVw);
        
        Cond10= [cellstr(STDAfterDEVs) cellstr(STDAfterDEVw)];
        Cond11= cellstr(STDAfterDEVs);
        Cond12= cellstr(STDAfterDEVw);
        
        Cond13= cellstr(origSTDAfterDEVs);
        Cond14= cellstr(origSTDAfterDEVw);
        
        
        % Find the conditions of interest in Event list
        % and so, in the Peak matrix
        
        for hh= 1:length(Cond1)
            [pos1]= find(strcmp(EventCode, Cond1{hh}));
            if hh == 1
                Pos1 = pos1;
            else
                Pos1= [Pos1 pos1];
            end
        end
        for hh= 1:length(Cond2)
            [pos2]= find(strcmp(EventCode, Cond2{hh}));
            if hh == 1
                Pos2 = pos2;
            else
                Pos2= [Pos2 pos2];
            end
        end
        for hh= 1:length(Cond3)
            [pos3]= find(strcmp(EventCode, Cond3{hh}));
            if hh == 1
                Pos3 = pos3;
            else
                Pos3= [Pos3 pos3];
            end
        end
        for hh= 1:length(Cond4)
            [pos4]= find(strcmp(EventCode, Cond4{hh}));
            if hh == 1
                Pos4 = pos4;
            else
                Pos4= [Pos4 pos4];
            end
        end
        for hh= 1:length(Cond5)
            [pos5]= find(strcmp(EventCode, Cond5{hh}));
            if hh == 1
                Pos5 = pos5;
            else
                Pos5= [Pos5 pos5];
            end
        end
        for hh= 1:length(Cond6)
            [pos6]= find(strcmp(EventCode, Cond6{hh}));
            if hh == 1
                Pos6 = pos6;
            else
                Pos6= [Pos6 pos6];
            end
        end
        for hh= 1:length(Cond7)
            [pos7]= find(strcmp(EventCode, Cond7{hh}));
            if hh == 1
                Pos7 = pos7;
            else
                Pos7= [Pos7 pos7];
            end
        end
        for hh= 1:length(Cond8)
            [pos8]= find(strcmp(EventCode, Cond8{hh}));
            if hh == 1
                Pos8 = pos8;
            else
                Pos8= [Pos8 pos8];
            end
        end
        for hh= 1:length(Cond9)
            [pos9]= find(strcmp(EventCode, Cond9{hh}));
            if hh == 1
                Pos9 = pos9;
            else
                Pos9= [Pos9 pos9];
            end
        end
        for hh= 1:length(Cond10)
            [pos10]= find(strcmp(EventCode, Cond10{hh}));
            if hh == 1
                Pos10 = pos10;
            else
                Pos10= [Pos10 pos10];
            end
        end
        for hh= 1:length(Cond11)
            [pos11]= find(strcmp(EventCode, Cond11{hh}));
            if hh == 1
                Pos11 = pos11;
            else
                Pos11= [Pos11 pos11];
            end
        end
        for hh= 1:length(Cond12)
            [pos12]= find(strcmp(EventCode, Cond12{hh}));
            if hh == 1
                Pos12 = pos12;
            else
                Pos12= [Pos12 pos12];
            end
        end
        for hh= 1:length(Cond13)
            [pos13]= find(strcmp(EventCode, Cond13{hh}));
            if hh == 1
                Pos13 = pos13;
            else
                Pos13= [Pos13 pos13];
            end
        end
        for hh= 1:length(Cond14)
            [pos14]= find(strcmp(EventCode, Cond14{hh}));
            if hh == 1
                Pos14 = pos14;
            else
                Pos14= [Pos14 pos14];
            end
        end
        
        
        %% Create a matrix for Main Events
        
        for uu= 1:length(MainEvents)
            
            File2load= sprintf('Pos%d', uu); %to eval
            POS= eval(File2load);
            
            Condi= 1:length(POS)/NSessions;
            
            for ss = 1:NSessions
                
                Data= [];
                condi= Condi*NSessions-(NSessions-1);
                condi= condi+ss-1;
                
                for cc= Condi
                    
                    data= load(fullfile(outdir, files(POS(condi(cc))).name));
                    
                    if ERPTFR == 2, Time= linspace(lwdata.header.xstart, abs(lwdata.header.xstart), size(data.data,6));
                    else, Time= linspace(lwdata.header.xstart, lwdata.header.xend, size(data.data,6));
                    end
                    dummy.time = Time;
                    
                    Fq= size(data.data, 5);
                    
                    if size(data.data,6) > length(dummy.time)
                        
                        timebins= Time(end) - Time(end-1);
                        value= round(size(data.data,6)*timebins);
                        Time2= linspace(-value/2,value/2,size(data.data,6));
                        timeInd= find(Time2 >= Time(1) & Time2 <= Time(end));
                        while length(timeInd) < length(dummy.time)
                            timeInd(end+1) = timeInd(end)+1;
                        end
                        Data(1,:,1,cc,1:Fq,:)= data.data(:,ch,:,:,:,timeInd);
                    else
                        Data(1,:,1,cc,1:Fq,:)= data.data(:,ch,:,:,:,:);
                    end
                    
                end
                
                
                if uu == 1
                    dummy.STD(ss,:,:,:)= squeeze(nanmean(Data,4));
                elseif uu == 2
                    dummy.STDs(ss,:,:,:)= squeeze(nanmean(Data,4));
                elseif uu == 3
                    dummy.STDw(ss,:,:,:)= squeeze(nanmean(Data,4));
                elseif uu == 4
                    dummy.DEV(ss,:,:,:)= squeeze(nanmean(Data,4));
                elseif uu == 5
                    dummy.DEVs(ss,:,:,:)= squeeze(nanmean(Data,4));
                elseif uu == 6
                    dummy.DEVw(ss,:,:,:)= squeeze(nanmean(Data,4));
                elseif uu == 7
                    dummy.OneSTDAfterDEV(ss,:,:,:)= squeeze(nanmean(Data,4));
                elseif uu == 8
                    dummy.OneSTDAfterDEVs(ss,:,:,:)= squeeze(nanmean(Data,4));
                elseif uu == 9
                    dummy.OneSTDAfterDEVw(ss,:,:,:)= squeeze(nanmean(Data,4));
                elseif uu == 10
                    dummy.STDAfterDEV(ss,:,:,:)= squeeze(nanmean(Data,4));
                elseif uu == 11
                    dummy.STDAfterDEVs(ss,:,:,:)= squeeze(nanmean(Data,4));
                elseif uu == 12
                    dummy.STDAfterDEVw(ss,:,:,:)= squeeze(nanmean(Data,4));
                elseif uu == 13
                    dummy.origSTDAfterDEVs(ss,:,:,:)= squeeze(nanmean(Data,4));
                elseif uu == 14
                    dummy.origSTDAfterDEVw(ss,:,:,:)= squeeze(nanmean(Data,4));
                end
                
            end
        end
        
        dummy.STDAfterDEVsw= dummy.STDAfterDEVs - dummy.STDAfterDEVw;
        dummy.origSTDAfterDEVsw= dummy.origSTDAfterDEVs - dummy.origSTDAfterDEVw;
        dummy.STDAfterDEVsOrigVsNew= dummy.origSTDAfterDEVs - dummy.STDAfterDEVs;
        dummy.STDAfterDEVwOrigVsNew= dummy.origSTDAfterDEVw - dummy.STDAfterDEVw;
        
        
        % Save this structure
        
        disp('Saving data before moving to stats')
        save(saveName, 'dummy', '-v7.3');
        
    else
        
        disp('Loading in existing data')
        disp('Setting up Montecarlo permutation tests')
        load(saveName)
        
    end
    
    
    %% Setup analyses
    
    Time= dummy.time;
    
    % Montecarlo set up
    
    cfg = [];
    cfg.method           = 'montecarlo';
    cfg.correctm         = 'cluster';
    cfg.clusteralpha     = 0.05;
    cfg.clusterstatistic = 'maxsum';
    cfg.minnbchan        = 2;
    cfg.tail             = 0;
    cfg.clustertail      = 0;
    cfg.alpha            = 0.025;
    cfg.numrandomization = 1000;
    cfg.latency = [-.2 .3];
    
    if ERPTFR == 2
        cfg.frequency        = [lwdata.header.ystart Fq];
        cfg.statistic        = 'ft_statfun_depsamplesT'; % WS design
    else
        cfg.statistic        = 'depsamplesT';
    end
    
    [ind]= find(Time <= cfg.latency(end) & Time >= cfg.latency(1));
    
    % cfg.computecritval   = 'yes';
    
    % Prepare neighbours: determine what sensors may form clusters
    
    neighbours(1).label= ChLabels{1};
    neighbours(1).neighblabel= {'F3', 'F4', 'Cz', 'Pz'};
    neighbours(2).label= ChLabels{2};
    neighbours(2).neighblabel= {'Fz', 'F4', 'Cz'};
    neighbours(3).label= ChLabels{3};
    neighbours(3).neighblabel= {'Fz', 'F3', 'Cz'};
    neighbours(4).label= ChLabels{4};
    neighbours(4).neighblabel= {'Fz', 'F3', 'F4', 'Pz'};
    neighbours(5).label= ChLabels{5};
    neighbours(5).neighblabel= {'Cz'};
    
    cfg.neighbours         = neighbours;
    
    % Create design matrix
    
    design(1, 1:NSessions*2) = [1:NSessions 1:NSessions];
    design(2,1:NSessions) = 1;
    design(2,NSessions+1:NSessions*2) = 2;

    cfg.design           = design;
    
    % Define independet variable
    
    cfg.ivar             = 2;
    cfg.uvar             = 1;
    
    
    %% Compare Strong - Weak
    
   % Strong
    
    Strong= [];
    Strong.time = dummy.time(ind);
    Strong.label = dummy.label;
    Strong.dimord = dummy.dimord;
    
    if ERPTFR == 2
        Strong.freq = dummy.freq;
        
        Strong.STD= real(dummy.STDs(:,:,:,ind));
        Strong.DEV= real(dummy.DEVs(:,:,:,ind));
        Strong.OneSTDAfterDEV = real(dummy.OneSTDAfterDEVs(:,:,:,ind));
        Strong.STDAfterDEV = real(dummy.STDAfterDEVs(:,:,:,ind));
        Strong.origSTDAfterDEV = real(dummy.origSTDAfterDEVs(:,:,:,ind));
        Strong.STDAfterDEVswOrigVsNew = real(dummy.origSTDAfterDEVs(:,:,:,ind)) - real(dummy.origSTDAfterDEVw(:,:,:,ind));

        Strong.STDDEV = Strong.STD - Strong.DEV;
    else
        Strong.STD= dummy.STDs(:,:,ind);
        Strong.DEV= dummy.DEVs(:,:,ind);
        Strong.OneSTDAfterDEV= dummy.OneSTDAfterDEVs(:,:,ind);
        Strong.STDAfterDEV= dummy.STDAfterDEVs(:,:,ind);
        Strong.origSTDAfterDEV= dummy.origSTDAfterDEVs(:,:,ind);
        Strong.STDAfterDEVswOrigVsNew= dummy.origSTDAfterDEVs(:,:,ind) - nanmean(dummy.origSTDAfterDEVw(:,:,ind));
        
        Strong.STDDEV = Strong.STD - Strong.DEV;
        
        % Create a cell struct
        Strong1{1}= Strong;
        Strong= Strong1;
    end
    
    % And Weak
    
    Weak= [];
    Weak.time = dummy.time(ind);
    Weak.label = dummy.label;
    Weak.dimord = dummy.dimord;
    
    if ERPTFR == 2
        Weak.freq = dummy.freq;
        
        Weak.STD= real(dummy.STDw(:,:,:,ind));
        Weak.DEV= real(dummy.DEVw(:,:,:,ind));
        Weak.STDAfterDEV = real(dummy.STDAfterDEVw(:,:,:,ind));
        Weak.origSTDAfterDEV = real(dummy.origSTDAfterDEVw(:,:,:,ind));
        Weak.STDAfterDEVswOrigVsNew = real(dummy.STDAfterDEVs(:,:,:,ind)) - real(dummy.STDAfterDEVw(:,:,:,ind));
      
        Weak.OneSTDAfterDEV = real(dummy.OneSTDAfterDEVw(:,:,:,ind));
        Weak.STDDEV = Weak.STD - Weak.DEV;
    else
        Weak.STD= dummy.STDw(:,:,ind);
        Weak.DEV= dummy.DEVw(:,:,ind);
        Weak.OneSTDAfterDEV= dummy.OneSTDAfterDEVw(:,:,ind);
        Weak.STDAfterDEV= dummy.STDAfterDEVw(:,:,ind);
        Weak.origSTDAfterDEV= dummy.origSTDAfterDEVw(:,:,ind);
        Weak.STDAfterDEVswOrigVsNew= dummy.STDAfterDEVs(:,:,ind) - dummy.STDAfterDEVw(:,:,ind);
        
        Weak.STDDEV = Weak.STD - Weak.DEV;
        
        % Create a cell struct
        Weak1{1}= Weak;
        Weak= Weak1;
    end
    
    % Go with stats on STD
    
    cfg.parameter = 'STD';
    
    if ERPTFR == 2
        [statSTDsw] = ft_freqstatistics(cfg, Strong, Weak);
    else
        [statSTDsw] = ft_timelockstatistics(cfg, Strong{:}, Weak{:});
    end
    
    % Run stats on DEV
    
    cfg.parameter = 'DEV';
    
    if ERPTFR == 2
        [statDEVsw] = ft_freqstatistics(cfg, Strong, Weak);
    else
        [statDEVsw] = ft_timelockstatistics(cfg, Strong{:}, Weak{:});
    end
    
    % Go with stats on STD-DEVsw
    
    cfg.parameter = 'STDDEV';
    
    if ERPTFR == 2
        [statSTDDEVsw] = ft_freqstatistics(cfg, Strong, Weak);
    else
        [statSTDDEVsw] = ft_timelockstatistics(cfg, Strong{:}, Weak{:});
    end
    
    % Go with stats on 1STD After DEV
    
    cfg.parameter = 'OneSTDAfterDEV';
    
    if ERPTFR == 2
        [statOneSTDAfterDEVsw] = ft_freqstatistics(cfg, Strong, Weak);
    else
        [statOneSTDAfterDEVsw] = ft_timelockstatistics(cfg, Strong{:}, Weak{:});
    end
    
    % Go with stats on STD After DEV
    
    cfg.parameter = 'STDAfterDEV';
    
    if ERPTFR == 2
        [statSTDAfterDEVsw] = ft_freqstatistics(cfg, Strong, Weak);
    else
        [statSTDAfterDEVsw] = ft_timelockstatistics(cfg, Strong{:}, Weak{:});
    end
    
    % Go with stats on orig STD After DEV
    
    cfg.parameter = 'origSTDAfterDEV';
    
    if ERPTFR == 2
        [statorigSTDAfterDEVsw] = ft_freqstatistics(cfg, Strong, Weak);
    else
        [statorigSTDAfterDEVsw] = ft_timelockstatistics(cfg, Strong{:}, Weak{:});
    end
    
    % Go with stats on STDAfterDEVswOrigVsNew
    
    cfg.parameter = 'STDAfterDEVswOrigVsNew';
    
    if ERPTFR == 2
        [statSTDAfterDEVswOrigVsNew] = ft_freqstatistics(cfg, Strong, Weak);
    else
        [statSTDAfterDEVswOrigVsNew] = ft_timelockstatistics(cfg, Strong{:}, Weak{:});
    end
    
    
    %% Compare STD & DEV against a null distribution
    
    %  Create null distribution
    
    Null= [];
    Null.time = dummy.time(ind);
    Null.label = dummy.label;
    Null.dimord = dummy.dimord;
    
    % Create STD struct
    
    Main= [];
    Main.time = dummy.time(ind);
    Main.label = dummy.label;
    Main.dimord = dummy.dimord;
    
    if ERPTFR == 2

        Main.freq = dummy.freq;
        Main.STD = real(dummy.STD(:,:,:,ind));
        Main.STDs = real(dummy.STDs(:,:,:,ind));
        Main.STDw = real(dummy.STDw(:,:,:,ind));
        Main.DEV = real(dummy.DEV(:,:,:,ind));
        Main.OneSTDAfterDEV = real(dummy.OneSTDAfterDEV(:,:,:,ind));
        Main.STDAfterDEV = real(dummy.STDAfterDEV(:,:,:,ind));
        
        Null.freq = dummy.freq;
        Null.STD = zeros(size(dummy.STD(:,:,:,ind)));
        Null.DEV = zeros(size(dummy.DEV(:,:,:,ind)));
        Null.OneSTDAfterDEV = zeros(size(dummy.OneSTDAfterDEV(:,:,:,ind)));
        Null.STDAfterDEV = zeros(size(dummy.STDAfterDEV(:,:,:,ind)));
    else
        Main.STD = dummy.STD(:,:,ind);
        Main.STDs = dummy.STDs(:,:,ind);
        Main.STDw = dummy.STDw(:,:,ind);
        Main.DEV = dummy.DEV(:,:,ind);
        Main.OneSTDAfterDEV = dummy.OneSTDAfterDEV(:,:,ind);
        Main.STDAfterDEV = dummy.STDAfterDEV(:,:,ind);
        
        Null.STD = zeros(size(dummy.STD(:,:,ind)));
        Null.DEV = zeros(size(dummy.DEV(:,:,ind)));
        Null.OneSTDAfterDEV = zeros(size(dummy.OneSTDAfterDEV(:,:,ind)));
        Null.STDAfterDEV = zeros(size(dummy.STDAfterDEV(:,:,ind)));
        
        % Create a cell struct
        Main1{1}= Main;
        Main= Main1;
        
        Null1{1}= Null;
        Null= Null1;
    end
    
    % Go with stats on STD
    
    cfg.parameter = 'STD';
    
    if ERPTFR == 2
        [statSTD] = ft_freqstatistics(cfg, Main, Null);
    else
        [statSTD] = ft_timelockstatistics(cfg, Main{:}, Null{:});
    end
    
    % Go with stats on DEV
    
    cfg.parameter = 'DEV';
    
    if ERPTFR == 2
        [statDEV] = ft_freqstatistics(cfg, Main, Null);
    else
        [statDEV] = ft_timelockstatistics(cfg, Main{:}, Null{:});
    end
    
    % Go with stats on STD
    
    cfg.parameter = 'OneSTDAfterDEV';
    
    if ERPTFR == 2
        [statOneSTDAfterDEV] = ft_freqstatistics(cfg, Main, Null);
    else
        [statOneSTDAfterDEV] = ft_timelockstatistics(cfg, Main{:}, Null{:});
    end
    
    % Go with stats on STD
    
    cfg.parameter = 'STDAfterDEV';
    
    if ERPTFR == 2
        [statSTDAfterDEV] = ft_freqstatistics(cfg, Main, Null);
    else
        [statSTDAfterDEV] = ft_timelockstatistics(cfg, Main{:}, Null{:});
    end
    
    %% Compare STD and DEV
    
    DEVi= [];
    DEVi.time = dummy.time(ind);
    DEVi.label = dummy.label;
    DEVi.dimord = dummy.dimord;
    
    if ERPTFR == 2
        DEVi.STD = real(dummy.DEV(:,:,:,ind));
        DEVi.STDs = real(dummy.DEVs(:,:,:,ind));
        DEVi.STDw = real(dummy.DEVw(:,:,:,ind));
        
        DEVi.freq = dummy.freq;
    else
        DEVi.STD = dummy.DEV(:,:,ind);
        DEVi.STDs = dummy.DEVs(:,:,ind);
        DEVi.STDw = dummy.DEVw(:,:,ind);
        
        % Create a cell struct
        DEVi1{1}= DEVi;
        DEVi= DEVi1;
    end
    
    % Go with stats on STD - DEV
    
    cfg.parameter = 'STD';
    
    if ERPTFR == 2
        [statSTDDEV] = ft_freqstatistics(cfg, Main, DEVi);
    else
        [statSTDDEV] = ft_timelockstatistics(cfg, Main{:}, DEVi{:});
    end
    
    
    % Compare STD - DEV S
    
    cfg.parameter = 'STDs';
    
    if ERPTFR == 2
        [statSTDDEVs] = ft_freqstatistics(cfg, Main, DEVi);
    else
        [statSTDDEVs] = ft_timelockstatistics(cfg, Main{:}, DEVi{:});
    end
    
    % Compare STD - DEV w
    
    cfg.parameter = 'STDw';
    
    if ERPTFR == 2
        [statSTDDEVw] = ft_freqstatistics(cfg, Main, DEVi);
    else
        [statSTDDEVw] = ft_timelockstatistics(cfg, Main{:}, DEVi{:});
    end
    
    
     %% Compare Orig and New STDAfterDEV
    
    Orig= [];
    Orig.time = dummy.time(ind);
    Orig.label = dummy.label;
    Orig.dimord = dummy.dimord;
    
     if ERPTFR == 2
        Orig.STDs = real(dummy.origSTDAfterDEVs(:,:,:,ind));
        Orig.STDw = real(dummy.origSTDAfterDEVw(:,:,:,ind));
        
        Orig.freq = dummy.freq;
    else
        Orig.STDs = dummy.origSTDAfterDEVs(:,:,ind);
        Orig.STDw = dummy.origSTDAfterDEVw(:,:,ind);
        
        % Create a cell struct
        Orig1{1}= Orig;
        Orig= Orig1;
    end
    

    New= [];
    New.time = dummy.time(ind);
    New.label = dummy.label;
    New.dimord = dummy.dimord;
    
     if ERPTFR == 2
        New.STDs = real(dummy.STDAfterDEVs(:,:,:,ind));
        New.STDw = real(dummy.STDAfterDEVw(:,:,:,ind));
        
        New.freq = dummy.freq;
    else
        New.STDs = dummy.STDAfterDEVs(:,:,ind);
        New.STDw = dummy.STDAfterDEVw(:,:,ind);
        
        % Create a cell struct
        New1{1}= New;
        New= New1;
    end
    
    % Go with stats on STD s
    
    cfg.parameter = 'STDs';
    
    if ERPTFR == 2
        [statSTDAfterDEVsOrigVsNew] = ft_freqstatistics(cfg, Orig, New);
    else
        [statSTDAfterDEVsOrigVsNew] = ft_timelockstatistics(cfg, Orig{:}, New{:});
    end
    
    % Go with stats on STD w
    
    cfg.parameter = 'STDw';
    
    if ERPTFR == 2
        [statSTDAfterDEVwOrigVsNew] = ft_freqstatistics(cfg, Orig, New);
    else
        [statSTDAfterDEVwOrigVsNew] = ft_timelockstatistics(cfg, Orig{:}, New{:});
    end
    
    
    %% Create masks for results
    
    % Monte-carlo masks
    
    M_Contrast = [];
    M_Contrast.time = statSTDsw.time;
    M_Contrast.label = statSTDsw.label;
    
    if ERPTFR == 1
        M_Contrast.STDsw = (squeeze(nanmean(dummy.STDs(:,ch,ind) - dummy.STDw(:,ch,ind),1))) .* statSTDsw.mask;
        M_Contrast.DEVsw = (squeeze(nanmean(dummy.DEVs(:,ch,ind) - dummy.DEVw(:,ch,ind),1))) .* statDEVsw.mask;
        M_Contrast.STD = (squeeze(nanmean(dummy.STD(:,ch,ind),1))) .* statSTD.mask;
        M_Contrast.DEV = (squeeze(nanmean(dummy.DEV(:,ch,ind),1))) .* statDEV.mask;
        M_Contrast.STDDEV = (squeeze(nanmean(dummy.STD(:,ch,ind) - dummy.DEV(:,ch,ind),1))) .* statSTDDEV.mask;
        
        M_Contrast.STDDEVs = (squeeze(nanmean(dummy.STDs(:,ch,ind) - dummy.DEVs(:,ch,ind),1))) .* statSTDDEVs.mask;
        M_Contrast.STDDEVw = (squeeze(nanmean(dummy.STDw(:,ch,ind) - dummy.DEVw(:,ch,ind),1))) .* statSTDDEVw.mask;
        M_Contrast.STDDEVsw = ((squeeze(nanmean(dummy.STDs(:,ch,ind) - dummy.DEVs(:,ch,ind),1))) -  (squeeze(nanmean(dummy.STDw(:,ch,ind) - dummy.DEVw(:,ch,ind),1))) ) .* statSTDDEVsw.mask;
       
        M_Contrast.OneSTDAfterDEVsw = (squeeze(nanmean(dummy.OneSTDAfterDEVs(:,ch,ind) - dummy.OneSTDAfterDEVw(:,ch,ind),1))) .* statOneSTDAfterDEVsw.mask;
        M_Contrast.STDAfterDEVsw = (squeeze(nanmean(dummy.STDAfterDEVs(:,ch,ind) - dummy.STDAfterDEVw(:,ch,ind),1))) .* statSTDAfterDEVsw.mask;
        M_Contrast.origSTDAfterDEVsw = (squeeze(nanmean(dummy.origSTDAfterDEVs(:,ch,ind) - dummy.origSTDAfterDEVw(:,ch,ind),1))) .* statorigSTDAfterDEVsw.mask;
        M_Contrast.STDAfterDEVswOrigVsNew = ((squeeze(nanmean(dummy.origSTDAfterDEVs(:,ch,ind) - dummy.origSTDAfterDEVw(:,ch,ind),1))) - (squeeze(nanmean(dummy.STDAfterDEVs(:,ch,ind) - dummy.STDAfterDEVw(:,ch,ind),1)))) .* statSTDAfterDEVswOrigVsNew.mask;

        M_Contrast.STDAfterDEVsOrigVsNew = (squeeze(nanmean(dummy.STDAfterDEVsOrigVsNew(:,ch,ind)))) .* statSTDAfterDEVsOrigVsNew.mask;
        M_Contrast.STDAfterDEVwOrigVsNew = (squeeze(nanmean(dummy.STDAfterDEVwOrigVsNew(:,ch,ind)))) .* statSTDAfterDEVwOrigVsNew.mask;
        
        M_Contrast.OneSTDAfterDEV = (squeeze(nanmean(dummy.OneSTDAfterDEV(:,ch,ind),1))) .* statOneSTDAfterDEV.mask;
        M_Contrast.STDAfterDEV = (squeeze(nanmean(dummy.STDAfterDEVs(:,ch,ind),1))) .* statSTDAfterDEV.mask;

    else
        
        M_Contrast.freq = statSTDsw.freq;
        M_Contrast.dimord = statSTDsw.dimord;
        
        M_Contrast.STDsw = real((squeeze(nanmean(dummy.STDs(:,ch,1:length(statSTDsw.freq),ind) - dummy.STDw(:,ch,1:length(statSTDsw.freq),ind),1)))) .* statSTDsw.mask;
        M_Contrast.DEVsw = real((squeeze(nanmean(dummy.DEVs(:,ch,1:length(statDEVsw.freq),ind) - dummy.DEVw(:,ch,1:length(statDEVsw.freq),ind),1)))) .* statDEVsw.mask;
        M_Contrast.STD = real(squeeze(nanmean(dummy.STD(:,ch,:,ind),1))) .* statSTD.mask;
        M_Contrast.DEV = real(squeeze(nanmean(dummy.DEV(:,ch,:,ind),1))) .* statDEV.mask;
        M_Contrast.STDDEV = real((squeeze(nanmean(dummy.STD(:,ch,1:length(statSTDDEV.freq),ind) - dummy.DEV(:,ch,1:length(statSTDDEV.freq),ind),1)))) .* statSTDDEV.mask;
        
        M_Contrast.STDDEVs = real((squeeze(nanmean(dummy.STDs(:,ch,1:length(statSTDDEVs.freq),ind) - dummy.DEVs(:,ch,1:length(statSTDDEVs.freq),ind),1)))) .* statSTDDEVs.mask;
        M_Contrast.STDDEVw = real((squeeze(nanmean(dummy.STDw(:,ch,1:length(statSTDDEVw.freq),ind) - dummy.DEVw(:,ch,1:length(statSTDDEVw.freq),ind),1)))) .* statSTDDEVw.mask;
        M_Contrast.STDDEVsw = (real((squeeze(nanmean(dummy.STDs(:,ch,:,ind) - dummy.DEVs(:,ch,:,ind),1)))) - real((squeeze(nanmean(dummy.STDw(:,ch,:,ind) - dummy.DEVw(:,ch,:,ind),1))))) .* statSTDDEVsw.mask;
        
        M_Contrast.OneSTDAfterDEVsw = real((squeeze(nanmean(dummy.OneSTDAfterDEVs(:,ch,1:length(statOneSTDAfterDEVsw.freq),ind) - dummy.OneSTDAfterDEVw(:,ch,1:length(statOneSTDAfterDEVsw.freq),ind),1)))) .* statOneSTDAfterDEVsw.mask;
        M_Contrast.STDAfterDEVsw = real((squeeze(nanmean(dummy.STDAfterDEVs(:,ch,1:length(statSTDAfterDEVsw.freq),ind) - dummy.STDAfterDEVw(:,ch,1:length(statSTDAfterDEVsw.freq),ind),1)))) .* statSTDAfterDEVsw.mask;
        M_Contrast.origSTDAfterDEVsw = real((squeeze(nanmean(dummy.origSTDAfterDEVs(:,ch,1:length(statorigSTDAfterDEVsw.freq),ind) - dummy.origSTDAfterDEVw(:,ch,1:length(statorigSTDAfterDEVsw.freq),ind),1)))) .* statorigSTDAfterDEVsw.mask;
        M_Contrast.STDAfterDEVswOrigVsNew = (real((squeeze(nanmean(dummy.origSTDAfterDEVs(:,ch,1:length(statorigSTDAfterDEVsw.freq),ind) - dummy.origSTDAfterDEVw(:,ch,1:length(statorigSTDAfterDEVsw.freq),ind),1)))) - real((squeeze(nanmean(dummy.STDAfterDEVs(:,ch,1:length(statSTDAfterDEVsw.freq),ind) - dummy.STDAfterDEVw(:,ch,1:length(statSTDAfterDEVsw.freq),ind),1))))) .* statSTDAfterDEVswOrigVsNew.mask;
        
        M_Contrast.STDAfterDEVsOrigVsNew = real((squeeze(nanmean(dummy.STDAfterDEVsOrigVsNew(:,ch,:,ind))))) .* statSTDAfterDEVsOrigVsNew.mask;
        M_Contrast.STDAfterDEVwOrigVsNew = real((squeeze(nanmean(dummy.STDAfterDEVwOrigVsNew(:,ch,:,ind))))) .* statSTDAfterDEVwOrigVsNew.mask;
        
        M_Contrast.OneSTDAfterDEV = real(squeeze(nanmean(dummy.OneSTDAfterDEVs(:,ch,1:length(statOneSTDAfterDEV.freq),ind) ,1))) .* statOneSTDAfterDEV.mask;
        M_Contrast.STDAfterDEV = real(squeeze(nanmean(dummy.STDAfterDEVs(:,ch,1:length(statSTDAfterDEV.freq),ind) ,1))) .* statSTDAfterDEV.mask;
        
    end
    
    
    %% Monte-carlo Stats masks
    
    M_Stats = [];
    M_Stats.time = statSTDsw.time;
    M_Stats.label = statSTDsw.label;
    
    if ERPTFR == 2
        M_Stats.freq = statSTDsw.freq;
        M_Stats.dimord = statSTDsw.dimord;
    end
    
    
    M_Stats.STDsw = statSTDsw.stat .* statSTDsw.mask;
    M_Stats.DEVsw = statDEVsw.stat .* statDEVsw.mask;
    M_Stats.STD = statSTD.stat .* statSTD.mask;
    M_Stats.DEV = statDEV.stat .* statDEV.mask;
    M_Stats.STDDEV = statSTDDEV.stat .* statSTDDEV.mask;
    
%     M_Stats.STDDEVs =  statSTDDEVs.stat .* statSTDDEVs.mask;
%     M_Stats.STDDEVw =  statSTDDEVw.stat .* statSTDDEVw.mask;
    M_Stats.STDDEVsw = statSTDDEVsw.stat .* statSTDDEVsw.mask;
    
    M_Stats.OneSTDAfterDEVsw = statOneSTDAfterDEVsw.stat .* statOneSTDAfterDEVsw.mask;
    M_Stats.STDAfterDEVsw = statSTDAfterDEVsw.stat .* statSTDAfterDEVsw.mask;
    M_Stats.origSTDAfterDEVsw = statorigSTDAfterDEVsw.stat .* statorigSTDAfterDEVsw.mask;
    M_Stats.STDAfterDEVswOrigVsNew = statSTDAfterDEVswOrigVsNew.stat .* statSTDAfterDEVswOrigVsNew.mask;
    
    M_Stats.STDAfterDEVsOrigVsNew = statSTDAfterDEVsOrigVsNew.stat .* statSTDAfterDEVsOrigVsNew.mask;
    M_Stats.STDAfterDEVwOrigVsNew = statSTDAfterDEVwOrigVsNew.stat .* statSTDAfterDEVwOrigVsNew.mask;
    
    M_Stats.OneSTDAfterDEV = statOneSTDAfterDEV.stat .* statOneSTDAfterDEV.mask;
    M_Stats.STDAfterDEV = statSTDAfterDEV.stat .* statSTDAfterDEV.mask;


    %% Save
    
    save(statName, 'M_Contrast', 'M_Stats', 'statSTD', 'statDEV', 'statSTDsw', 'statDEVsw', 'statSTDDEV', 'statSTDDEVsw', 'statOneSTDAfterDEV', 'statSTDAfterDEV', 'statOneSTDAfterDEVsw', 'statSTDAfterDEVsw', ...
        'statSTDAfterDEVsw', 'statorigSTDAfterDEVsw', 'statSTDAfterDEVswOrigVsNew', 'statSTDAfterDEVsOrigVsNew', 'statSTDAfterDEVwOrigVsNew');
    
else
    
    disp('Loading in existing stats')
    disp('Preparing to plot')
    load(statName)
    
end

if Plotting
    

%% Check clusters

try
    figure;
    hist(statSTDsw.negdistribution, 1000); hold on;
    hist(statSTDsw.posdistribution, 1000);
    plot(statSTDsw.posclusters(1).clusterstat, 1, '*r');
    plot(statSTDsw.posclusters(2).clusterstat, 1, '*r');
    plot(statSTDsw.negclusters(1).clusterstat, 1, '*r');
    plot(statSTDsw.negclusters(2).clusterstat, 1, '*r');
    
    statSTDsw.negclusters(1).prob
end

try
    figure;
    hist(statDEVsw.negdistribution, 1000); hold on;
    hist(statDEVsw.posdistribution, 1000);
    plot(statDEVsw.posclusters(1).clusterstat, 1, '*r');
    plot(statDEVsw.posclusters(2).clusterstat, 1, '*r');
    plot(statDEVsw.negclusters(1).clusterstat, 1, '*r');
    plot(statDEVsw.negclusters(2).clusterstat, 1, '*r');
    
    statDEVsw.negclusters(1).prob
end

try
    figure;
    hist(statSTD.negdistribution, 1000); hold on;
    hist(statSTD.posdistribution, 1000);
    plot(statSTD.posclusters(1).clusterstat, 1, '*r');
    plot(statSTD.posclusters(2).clusterstat, 1, '*r');
    plot(statSTD.negclusters(1).clusterstat, 1, '*r');
    plot(statSTD.negclusters(2).clusterstat, 1, '*r');
    
    statSTD.negclusters(1).prob
end


%% Move to plots

    if ERPTFR == 2
        
        
        %% Power plot, Singleplot function
        
        cfg = [];
        %     cfg.colorbar = 'off';
        cfg.ylim = [1 Fq];
        cfg.channel= {'Fz', 'F3', 'F4', 'Cz', 'Pz'};
        cfg.interactive = 'yes';
        cfg.layout = 'EEG1020.lay';
        cfg.interpolation = 'cubic';
        cfg.style= 'straight';
        
        %1
        cfg.xlim = [-.2 .3];
%         cfg.zlim = [-1.5 1.5];
%         cfg.zlim = [-2*10e-6 2*10e-6];

        cfg.parameter = 'STDsw';
        cfg.title = ' ';
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, M_Contrast);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig7= gcf; fig7.Name= cfg.title;
        
        cfg.parameter = 'stat';
        cfg.title = 'STDsw';
        cfg.zlim = [-2 2];
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, statSTDsw);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        cfg.parameter = 'STDsw';
        cfg.title = 'STDsw';
        cfg.xlim = [-.2 .3];
        cfg.zlim = [-3 3];
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, M_Stats);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        %2
        cfg.xlim = [-.2 .3];
        cfg.zlim = [-6 6];
        cfg.parameter = 'DEVsw';
        cfg.title = 'DEVs-w';
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, M_Contrast);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig8= gcf; fig8.Name= cfg.title;
        
        cfg.parameter = 'stat';
        cfg.title = 'DEVs-w';
        cfg.zlim = [-15 15];
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, statDEVsw);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        cfg.parameter = 'DEVsw';
        cfg.title = 'DEVsw';
        cfg.zlim = [-10 10];
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, M_Stats);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        %3
        cfg.xlim = [-.4 .4];
        cfg.zlim = [-2 3];
        cfg.parameter = 'STD';
        cfg.title = 'STD';
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, M_Contrast);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        cfg.parameter = 'stat';
        cfg.title = 'STD';
        cfg.zlim = [-6 6];
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, statSTD);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        cfg.parameter = 'STD';
        cfg.title = ' ';
        cfg.zlim = [-5 5];
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, M_Stats);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        %4
        cfg.xlim = [-.2 .3];
        cfg.zlim = [-3 3];
        
        cfg.parameter = 'STDDEV';
        cfg.title = 'STD - DEV';
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, M_Contrast);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        cfg.parameter = 'stat';
        cfg.title = 'STDDEV';
        cfg.zlim = [-12 12];
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, statSTDDEV);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        cfg.parameter = 'STDDEV';
        cfg.title = 'STDDEV';
        cfg.zlim = [-6 6];
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, M_Stats);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        %5
        cfg.parameter = 'DEV';
        cfg.title = 'DEV';
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, M_Contrast);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        cfg.parameter = 'DEV';
        cfg.title = 'DEV';
%         cfg.zlim = [-3 3];
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, M_Stats);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        %6
        cfg.zlim = [-5 6]
        cfg.parameter = 'STDDEVs';
        cfg.title = 'STD - DEV s';
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, M_Contrast);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        %7
        cfg.parameter = 'STDDEVw';
        cfg.title = 'STD - DEV w';
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, M_Contrast);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
         %8
        cfg.zlim = [-3 3];
        cfg.parameter = 'OneSTDAfterDEV';
        cfg.title = 'One STD After DEV';
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, M_Contrast);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        cfg.parameter = 'stat';
        cfg.title = 'OneSTDAfterDEV';
        cfg.zlim = [-12 12];
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, statOneSTDAfterDEV);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        cfg.parameter = 'OneSTDAfterDEV';
        cfg.title = 'OneSTDAfterDEV';
%         cfg.zlim = [-3 3];
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, M_Stats);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
         %9
        cfg.parameter = 'STDAfterDEV';
        cfg.title = 'STD After DEV';
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, M_Contrast);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        
        %10
        cfg.xlim= [-0.2 0.3];
%         cfg.zlim= [-3 3];
        cfg.parameter = 'OneSTDAfterDEVsw';
        cfg.title = 'One STD After DEV S-w';
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, M_Contrast);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        cfg.parameter = 'stat';
        cfg.title = 'OneSTDAfterDEVsw';
        cfg.zlim = [-15 15];
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, statOneSTDAfterDEVsw);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        cfg.parameter = 'OneSTDAfterDEVsw';
        cfg.title = 'OneSTDAfterDEVsw';
        cfg.zlim = [-10 10];
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, M_Stats);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        %11
        cfg.xlim = [-0.1 0.2]
        cfg.parameter = 'STDAfterDEVsw';
        cfg.title = 'STD After DEV S-w';
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, M_Contrast);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        %12
%         cfg.zlim = [-2 2]
        cfg.parameter = 'STDDEVsw';
        cfg.title = 'STD - DEV s-w';
        
        figure('Color', 'White'); ft_singleplotTFR(cfg, M_Contrast);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        %% Multiplots
        
        cfg = [];
        cfg.ylim = [1 Fq];
        cfg.channel= {'Fz', 'F3', 'F4', 'Cz', 'Pz'};
        cfg.interactive = 'yes';
        cfg.layout = 'EEG1020.lay';
        cfg.comment = 'xlim';
%         cfg.xlim = [-.2 .3];
        
        cfg.interpolation = 'cubic';
        cfg.style= 'straight';
        
        
        %1
        cfg.parameter = 'STDsw';
        cfg.title= 'STDs-w';
        
        figure('Color', 'White'); ft_multiplotTFR(cfg, M_Contrast);
        fig5= gcf; fig5.Name= cfg.title;
        
        cfg.parameter = 'stat';
        cfg.title = 'STDs-w';
        cfg.zlim = [-2 2];
        
        figure('Color', 'White'); ft_multiplotTFR(cfg, statSTDsw);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        cfg.parameter = 'STDsw';
        cfg.title = 'STDsw';
        cfg.zlim = [-3 3];
        
        figure('Color', 'White'); ft_multiplotTFR(cfg, M_Stats);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        % 2
        cfg.parameter = 'DEVsw';
        cfg.title= 'DEVs-w';
        
        figure('Color', 'White'); ft_multiplotTFR(cfg, M_Contrast);
        fig6= gcf; fig6.Name= cfg.title;
        
        cfg.parameter = 'stat';
        cfg.title = 'DEVs-w';
        cfg.zlim = [-15 15];
        
        figure('Color', 'White'); ft_multiplotTFR(cfg, statDEVsw);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        cfg.parameter = 'DEVsw';
        cfg.title = 'DEVsw';
        cfg.zlim = [-10 10];
        
        figure('Color', 'White'); ft_multiplotTFR(cfg, M_Stats);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        %3
        cfg.parameter = 'STD';
        cfg.title= 'STD';
        
        figure('Color', 'White'); ft_multiplotTFR(cfg, M_Contrast);
        fig11= gcf; fig11.Name= cfg.title;
        
        cfg.parameter = 'stat';
        cfg.title = 'STD';
        cfg.zlim = [-6 6];
        
        figure('Color', 'White'); ft_multiplotTFR(cfg, statSTD);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        
        %4
        cfg.parameter = 'DEV';
        cfg.title= 'DEV';
        
        figure('Color', 'White'); ft_multiplotTFR(cfg, M_Contrast);
        fig11= gcf; fig11.Name= cfg.title;
        
        cfg.parameter = 'DEV';
        cfg.title = 'DEV';
%         cfg.zlim = [-3 3];
        
        figure('Color', 'White'); ft_multiplotTFR(cfg, M_Stats);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        %5
        cfg.parameter = 'STDDEV';
        cfg.title= 'STDDEV';
        
        figure('Color', 'White'); ft_multiplotTFR(cfg, M_Contrast);
        fig11= gcf; fig11.Name= cfg.title;
        
        
        cfg.zlim= [-10 10]
        cfg.parameter = 'stat';
        cfg.title= 'STDDEV';
        
        figure('Color', 'White'); ft_multiplotTFR(cfg, statSTDDEV);
        fig11= gcf; fig11.Name= cfg.title;
        
        cfg.parameter = 'STDDEV';
        cfg.title = 'STDDEV';
        cfg.zlim= [-6 6]
        
        figure('Color', 'White'); ft_multiplotTFR(cfg, M_Stats);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        %6
        cfg.parameter = 'stat';
        cfg.title = 'OneSTDAfterDEVsw';
        cfg.zlim = [-12 12];
        
        figure('Color', 'White'); ft_multiplotTFR(cfg, statOneSTDAfterDEVsw);
        fig12= gcf; fig12.Name= cfg.title;
        
        cfg.parameter = 'OneSTDAfterDEVsw';
        cfg.title = 'OneSTDAfterDEVsw';
        cfg.zlim = [-10 10];
        
        figure('Color', 'White'); ft_multiplotTFR(cfg, M_Stats);
        ylabel('Frequency Hz'); xlabel('Time s');
        fig12= gcf; fig12.Name= cfg.title;
        
        %% Topoplots
        
        cfg = [];
        cfg.interactive = 'yes';
        cfg.layout = 'EEG1020.lay';
        cfg.comment = 'xlim';
        cfg.xlim = -0.04 : 0.08 : 0.04;
        
        cfg.interpolation = 'cubic';
        cfg.style= 'straight';
        
        
        % STD s-w
        
        cfg.parameter = 'STDsw';
        
        % Beta %
        
        cfg.title = 'Beta in STDs-w';
        cfg.ylim = [18 23];
        cfg.zlim = [-1.5 1];
        
        figure('Color', 'White'); box off; hold on
        fig1= gcf; fig1.Name= (cfg.title);
        ft_topoplotTFR(cfg, M_Contrast);
        
        % Gamma %
        
        cfg.title = 'Gamma in STDs-w';
        cfg.ylim = [24 40];
        %     cfg.zlim = [-0.01 0.01];
        
        figure('Color', 'White'); box off; hold on
        fig2= gcf; fig2.Name= (cfg.title);
        ft_topoplotTFR(cfg, M_Contrast);
        
        
        % DEV s-w
        
        cfg.parameter = 'DEVsw';
        
        % Beta %
        
        cfg.xlim = -0.05 : 0.05 : 0.15;
        cfg.title = 'Beta in DEVs-w';
        cfg.ylim = [20 25];
        cfg.zlim = [-4 2];
        
        figure('Color', 'White'); box off; hold on
        fig3= gcf; fig3.Name= (cfg.title);
        ft_topoplotTFR(cfg, M_Contrast);
        
        % Gamma %
        
        cfg.title = 'Gamma in DEVs-w';
        cfg.ylim = [30 40];
        cfg.zlim = [-4 2];
        
        figure('Color', 'White'); box off; hold on
        fig4= gcf; fig4.Name= (cfg.title);
        ft_topoplotTFR(cfg, M_Contrast);
        
        % STD against null
        
        cfg.parameter = 'STD';
        
        % Beta %
        
        cfg.title = 'Beta in STD';
        cfg.ylim = [12 20];
        
        figure('Color', 'White'); box off; hold on
        fig9= gcf; fig9.Name= (cfg.title);
        ft_topoplotTFR(cfg, M_Contrast);
        
        % Gamma %
        
        cfg.title = 'Gamma in STD';
        cfg.ylim = [24 40];
        
        figure('Color', 'White'); box off; hold on
        fig10= gcf; fig10.Name= (cfg.title);
        ft_topoplotTFR(cfg, M_Contrast);
        
        
        % STD - DEV
        
        cfg.parameter = 'STDDEV';
        
        % Beta %
        
        cfg.title = 'Beta in STD - DEV';
        cfg.ylim = [15 24];
        
        figure('Color', 'White'); box off; hold on
        fig9= gcf; fig9.Name= (cfg.title);
        ft_topoplotTFR(cfg, M_Contrast);
        
        % Gamma %
        
        cfg.title = 'Gamma in STD - DEV';
        cfg.ylim = [24 40];
        
        figure('Color', 'White'); box off; hold on
        fig10= gcf; fig10.Name= (cfg.title);
        ft_topoplotTFR(cfg, M_Contrast);
        
        
        % STD - DEV S
        
        cfg.parameter = 'STDDEVs';
        
        % Beta %
        
        cfg.title = 'Beta in STD - DEV s';
        cfg.ylim = [12 20];
        cfg.xlim = 0.05 : 0.05 : 0.2;
        
        figure('Color', 'White'); box off; hold on
        fig9= gcf; fig9.Name= (cfg.title);
        ft_topoplotTFR(cfg, M_Contrast);
        
        % Gamma %
        
        cfg.title = 'Gamma in STD - DEV s';
        cfg.ylim = [30 40];
        
        figure('Color', 'White'); box off; hold on
        fig10= gcf; fig10.Name= (cfg.title);
        ft_topoplotTFR(cfg, M_Contrast);
        
        
        % STD - DEV W
        
        cfg.parameter = 'STDDEVw';
        
        % Beta %
        
        cfg.title = 'Beta in STD - DEV w';
        cfg.ylim = [12 15];
        
        figure('Color', 'White'); box off; hold on
        fig9= gcf; fig9.Name= (cfg.title);
        ft_topoplotTFR(cfg, M_Contrast);
        
        % Gamma %
        
        cfg.title = 'Gamma in STD - DEV w';
        cfg.ylim = [30 38];
        
        figure('Color', 'White'); box off; hold on
        fig10= gcf; fig10.Name= (cfg.title);
        ft_topoplotTFR(cfg, M_Contrast);
        
        
        % DEV against null
        
        cfg.parameter = 'DEV';
        
        % Beta %
        
        cfg.title = 'Beta in DEV';
        cfg.ylim = [15 24];
        
        figure('Color', 'White'); box off; hold on
        fig9= gcf; fig9.Name= (cfg.title);
        ft_topoplotTFR(cfg, M_Contrast);
        
        % Gamma %
        
        cfg.title = 'Gamma in DEV';
        cfg.ylim = [24 40];
        
        figure('Color', 'White'); box off; hold on
        fig10= gcf; fig10.Name= (cfg.title);
        ft_topoplotTFR(cfg, M_Contrast);
        
        
         % 1 STD After DEV sw
        
        cfg.parameter = 'OneSTDAfterDEVsw';
        
        % Beta %
        cfg.xlim = [0.1 0.15]
        cfg.zlim = [-3 3]
        cfg.title = 'Beta in OneSTDAfterDEV s-w';
        cfg.ylim = [20 25];
        
        figure('Color', 'White'); box off; hold on
        fig9= gcf; fig9.Name= (cfg.title);
        ft_topoplotTFR(cfg, M_Contrast);
        
        % Gamma %
        
        cfg.title = 'Gamma in OneSTDAfterDEV s-w';
        cfg.ylim = [25 30];
        
        figure('Color', 'White'); box off; hold on
        fig10= gcf; fig10.Name= (cfg.title);
        ft_topoplotTFR(cfg, M_Contrast);
        
        
        % STD After DEV
        
        cfg.parameter = 'STDAfterDEVsw';
        
        % Beta %
        cfg.xlim = 0.15 : 0.05 : 0.2
        cfg.zlim = [-1 1]
        cfg.title = 'Beta in STDAfterDEV s-w';
        cfg.ylim = [25 30];
        
        figure('Color', 'White'); box off; hold on
        fig9= gcf; fig9.Name= (cfg.title);
        ft_topoplotTFR(cfg, M_Contrast);
        
        % Gamma %
        
        cfg.title = 'Gamma in STDAfterDEV s-w';
        cfg.ylim = [24 40];
        
        figure('Color', 'White'); box off; hold on
        fig10= gcf; fig10.Name= (cfg.title);
        ft_topoplotTFR(cfg, M_Contrast);
        
        
    else
        
        % Figures for ERP data
        
        cfg = [];
        cfg.interactive = 'yes';
        cfg.layout = 'EEG1020.lay';
        cfg.comment = 'xlim'; 
        cfg.xlim = 0.05 : 0.03 : 0.18; %all
        cfg.xlim = 0.11 : 0.03 : 0.18; %N100
        cfg.xlim = 0.13 : 0.05 : 0.18; %P200
        
%         cfg.zlim = [-3*10e-7 3*10e-7];
        
        cfg.interpolation = 'cubic';
        cfg.style= 'straight';
        
        figure('Color', 'White');
        cfg.parameter= 'STD'; cfg.title= cfg.parameter;
        ft_topoplotER(cfg, M_Contrast)
        fig12= gcf; fig12.Name= cfg.title;
        
        figure('Color', 'White');
        cfg.parameter= 'DEV'; cfg.title= cfg.parameter;
        ft_topoplotER(cfg, M_Contrast)
        fig12= gcf; fig12.Name= cfg.title;
        
        figure('Color', 'White');
        cfg.parameter= 'STDsw'; cfg.title= 'STD s-w';
        ft_topoplotER(cfg, M_Contrast)
        fig12= gcf; fig12.Name= cfg.title;
        
        figure('Color', 'White');
%         cfg.zlim = [-1 1];
        cfg.parameter= 'STDsw'; cfg.title= 'STD s-w';
        ft_topoplotER(cfg, M_Stats)
        fig12= gcf; fig12.Name= cfg.title;
        
        figure('Color', 'White');
        cfg.zlim = [-1*10e-6 1*10e-6];
        cfg.parameter= 'DEVsw'; cfg.title= 'DEV s-w';
        ft_topoplotER(cfg, M_Contrast)
        fig12= gcf; fig12.Name= cfg.title;
        
        figure('Color', 'White');
        cfg.zlim = [-6 6];
        cfg.parameter= 'DEVsw'; cfg.title= 'DEV s-w';
        ft_topoplotER(cfg, M_Stats)
        fig12= gcf; fig12.Name= cfg.title;
        
        figure('Color', 'White');
%         cfg.zlim = [-6*10e-7 6*10e-7];
        cfg.parameter= 'STDDEV'; cfg.title = 'STD - DEV';
        ft_topoplotER(cfg, M_Contrast)
        fig12= gcf; fig12.Name= cfg.title;
        
        figure('Color', 'White');
        cfg.zlim = [-4 4];
        cfg.parameter= 'STDDEV'; cfg.title = 'STD - DEV';
        ft_topoplotER(cfg, M_Stats)
        fig12= gcf; fig12.Name= cfg.title;
        
        figure('Color', 'White');
        cfg.parameter= 'STDDEVs'; cfg.title = 'STD - DEV s';
        ft_topoplotER(cfg, M_Contrast)
        fig12= gcf; fig12.Name= cfg.title;
        
        figure('Color', 'White');
        cfg.parameter= 'STDDEVw'; cfg.title = 'STD - DEV w';
        ft_topoplotER(cfg, M_Contrast)
        fig12= gcf; fig12.Name= cfg.title;
        
        figure('Color', 'White');
        cfg.zlim = [-5*10e-6 5*10e-6];
        cfg.parameter= 'OneSTDAfterDEV'; cfg.title = 'OneSTDAfterDEV s-w';
        ft_topoplotER(cfg, M_Contrast)
        fig12= gcf; fig12.Name= cfg.title;
        
        figure('Color', 'White');
%         cfg.zlim = [-3*10e-7 7*10e-7];
        cfg.parameter= 'STDAfterDEVsw'; cfg.title = 'STDAfterDEV s-w';
        ft_topoplotER(cfg, M_Contrast)
        fig12= gcf; fig12.Name= cfg.title;
        
        figure('Color', 'White');
        cfg.zlim = [-2*10e-6 2*10e-6];
        cfg.parameter= 'origSTDAfterDEVsw'; cfg.title = 'origSTDAfterDEV s-w';
        ft_topoplotER(cfg, M_Contrast)
        fig12= gcf; fig12.Name= cfg.title;
        
        figure('Color', 'White');
%         cfg.zlim = [-2*10e-6 2*10e-6];
        cfg.parameter= 'STDAfterDEVswOrigVsNew'; cfg.title = 'STDAfterDEVswOrigVsNew';
        ft_topoplotER(cfg, M_Contrast)
        fig12= gcf; fig12.Name= cfg.title;
        
        figure('Color', 'White');
        cfg.zlim = [-5*10e-7 5*10e-7];
        cfg.parameter= 'STDAfterDEVsOrigVsNew'; cfg.title = 'STDAfterDEVsOrigVsNew';
        ft_topoplotER(cfg, M_Contrast)
        fig12= gcf; fig12.Name= cfg.title;
        
        figure('Color', 'White');
        cfg.parameter= 'STDAfterDEVwOrigVsNew'; cfg.title = 'STDAfterDEVwOrigVsNew';
        ft_topoplotER(cfg, M_Contrast)
        fig12= gcf; fig12.Name= cfg.title;
        
        
    end
    
end
