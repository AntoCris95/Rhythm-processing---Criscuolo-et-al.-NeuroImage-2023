

% This function calculates inter-trial and session phase coherence metrics
% across subjects (single-subject analyses) and comparing STD tones pre- VS
% post-DEV.
% Uses trials covering the whole auditory sequence and focuses on brain
% activity in the beta-band frequency range (12-25Hz).
% Data are fq filtered, hilbert transformed and then undergo ITPC analyses.
% Next, permutation testing is used to compare STD tones pre- VS post-DEV
% and results are displayed in subplots per each subject. Pvalue is
% provided individually in the plots.

% Created in June 2021
% Written by Antonio Criscuolo


function ITPC_AC(sess, FQ)

if nargin < 2
    sess = input('Session number?');
    FQ = input('Frequency of interest: Delta, Theta, Alpha, Low-Beta, Beta, Gamma? (1-6)');
end

% Prepare data

datadir = getSessDir(sess);
outdir = fullfile(datadir.sess, 'DATAproc'); %, 'TFR');
outdir1 = fullfile(outdir, 'FFT');
outdir2 = fullfile(outdir, 'ITPC');

if ~exist(outdir2)
    mkdir(outdir2)
end

files = dir(fullfile(outdir1, 'ep4FFT *.mat'));
if isempty(files)
    error('Call Data4FFT first')
end

% Set up parameters

if FQ == 1
    FQ = 'Delta';
    FqOI = [1 4]; % for extraction
elseif FQ == 2
    FQ = 'Theta';
    FqOI = [4 8]; % for extraction
elseif FQ == 3
    FQ = 'Alpha';
    FqOI = [8 12]; % for extraction
elseif FQ == 4
    FQ = 'LowBeta';
    FqOI = [12 20]; % for extraction
elseif FQ == 5
    FQ = 'Beta';
    FqOI = [12 25]; % for extraction
elseif FQ == 6
    FQ = 'Gamma';
    FqOI = [25 40]; % for extraction
end

%Set up parameters

% Retrieve time info from segmented data

load(fullfile(outdir1, files(1).name));
Time = data.time{1};
StimRate = data.stimRate_Hz; %Hz
ISO = round(1/StimRate,2); %s
Samp = 1/data.fsample;

Ntones = data.Ntones; % max length of sequence
TonesOI = 2:7; % STD
TonesOI2 = 8:13; %post-DEV; tot of 13tones

SeqTime = (1:Ntones)*ISO - ISO; % From first onset (0) til 13th tone onset
TimeOI_Start = (TonesOI(1)-1)*ISO /Samp; % TimeInd for the beginning of the seq


%NB: the N of pre-/post-DEV tones is equal

Pad = 0.01; % padding around tone onset - for phase extraction
PlotBins = 7;

chs_OI = {'AFz', 'AF3', 'AF4', 'AF7', 'AF8', ...
    'Fz', 'F1', 'F2', 'F3', 'F4', 'F5', 'F6', ...
    'FCz', 'FC3', 'FC4', 'FC5', 'FC6'};


%% Here we go

% Starting from Single-subj

n = 1;

for ff = 1:2:length(files)
    
    fprintf('\nWorking on Subj %d\n', n)
    
    % Savename
    saveName = sprintf('hilbert %s Subj%d.mat', FQ, n);
    saveName = fullfile(outdir2, saveName);
    
    saveName2 = sprintf('ITC %s Subj%d.mat', FQ, n);
    saveName2 = fullfile(outdir2, saveName2);
    
    if ~exist(saveName2)
        if ~exist(saveName)
            
            % Load 2 sess for each subj
            load(fullfile(outdir1, files(ff).name));
            Time = data.time{1};
            
            % Freq filter
            
            cfg=[];
            cfg.continuous = 'yes';
            cfg.bpfilter = 'yes'; % band-pass; other options: lp/hp/bs filters
            cfg.bpfreq = FqOI; % according to what's up: bp/lp/hp freq
            cfg.bpfiltord = 4;
            
            data1 = ft_preprocessing(cfg, data);
            clear data
            
            % And sess2
            load(fullfile(outdir1, files(ff+1).name));
            
            % Freq filter
            
            cfg=[];
            cfg.continuous = 'yes';
            cfg.bpfilter = 'yes'; % band-pass; other options: lp/hp/bs filters
            cfg.bpfreq = FqOI; % according to what's up: bp/lp/hp freq
            cfg.bpfiltord = 4;
            
            data = ft_preprocessing(cfg, data);
            
            % Concatenate 2 sessions
            cfg = [];
            data = ft_appenddata(cfg, data1,data);
            
            % Create FC avg
            
            Labels = data.label;
            indch = [];
            
            for cc = 1:length(chs_OI)
                inds = find(strcmp(Labels, chs_OI{cc}));
                indch = [indch inds];
            end
            
            % Move to 3D Data matrix
            Data = zeros([length(data.trial),length(data.time{1})]);
            
            for tt = 1:length(data.trial)
                Data(tt,:) = nanmean(data.trial{tt}(indch,:),1);
            end
            
            % Hilbert and envelope
            
            Data = hilbert(Data);
            
            %     figure; plot(real(Data)')
            %     figure; plot(imag(Data)')
            %     figure; plot(angle(Data)')
            
            
            clear data; data = Data;
            
            save(saveName, 'data')
            
        else
            load(saveName)
        end
        
        
        % Define Time-windows OI
        
        StdOnset = TonesOI*ISO - ISO;
        Onsets = find(ismember(round(Time,3), round(StdOnset,3)));
        StdOnset = find(Time >= StdOnset(1) & Time <= StdOnset(end));
        
        DevOnset = TonesOI2*ISO - ISO;
        %     find(ismember(round(Time,3), round(DevOnset,3)))
        DevOnset = find(Time >= DevOnset(1) & Time <= DevOnset(end));
        
        % Calculate inter-trial phase coh
        
        [ITC1, ITLC1]= get_ITC_AC(data(:,StdOnset(1):StdOnset(end)));
        [ITC2, ITLC2]= get_ITC_AC(data(:,DevOnset(1):DevOnset(end)));

        
        % Prepare plots
        
        [ITC_upEnvPre, lowEnv] = envelope(ITC1,30, 'peak');
        [ITLC_upEnvPre, lowEnv] = envelope(ITLC1,30, 'peak');

        [ITC_upEnvPost, lowEnv] = envelope(ITC2,30, 'peak');
        [ITLC_upEnvPost, lowEnv] = envelope(ITC2,30, 'peak');
        
        save(saveName2, 'ITC1', 'ITC2', 'ITC_upEnvPre', 'ITLC_upEnvPre', 'ITC_upEnvPost', 'ITLC_upEnvPost', 'Onsets')
        
    end

    % Prepare for ssubj plots
    
    SSubj_plot_ITC_AC(saveName2, n, TimeOI_Start);
    
        
    % Permutation testing of the phase diff
    
    %     permutations = 1000;
    %     [p, obsdiff, effectsize] = permutationTest(ITC1, ITC2, permutations);
    %
    %     % Store into a cell struct
    %     Stats{1,1} = 'pvals'; Stats{1,2} = 'Obs Diff'; Stats{1,3} = 'Eff Size';
    %     Stats{n+1,1} = p; Stats{n+1,2} = obsdiff; Stats{n+1,3} = effectsize;
    %
    %     % Add text
    %     if Stats{n+1,1} < .001
    %         text2add = 'p < .001';
    %     else
    %         text2add = ['p = ' string(round(Stats{n+1,1},3))];
    %     end
    %     t = text(0.15,400, text2add); t.FontWeight = 'bold';
    %
    %     title(sprintf('Subj%d', n))
    
    
    n = n+1;
    
end


%% Group plots

clear data

Name2Load = sprintf('ITC %s *.mat', FQ);
files = dir(fullfile(outdir2, Name2Load));

for ff = 1:length(files)
    data.(sprintf('Subj%d', ff))= load(fullfile(outdir2, files(ff).name));
end

GA_plot_ITC_AC(data, TimeOI_Start);
    
    


%
% %% Plot according to trend categorization in the TF domain
%
% % you can choose between Alpha and LowBeta
%
% GroupFile = fullfile(datadir.output, 'TFR', 'meancorr', 'Results', 'Alpha TFR GroupTrends.mat');
% Trends = {'Linear trend', 'Binary group', 'Triplet group', 'Other'};
%
% if exist(GroupFile)
%
%     load(GroupFile);
%
%     for gg = [2,4]
%
%         n = 1;
%         figure('color', 'white');
%
%         for ff = Groups{gg}
%
%             % SSubj file
%             loadName = sprintf('hilbert %s Subj%d.mat', FQ, ff);
%             loadName = fullfile(outdir2, loadName);
%             load(loadName)
%
%             % Time
%
%             Time = linspace(PreStim, PostStim, length(data));
%             Samp = round(Time(2)-Time(1),3);
%
%             % Calculate inter-trial phase coh
%
%             DevOnset = 8/StimRate;
%             DevOnset = find(Time >= DevOnset);
%
%             [ITC1, ITLC1]= get_ITC_AC(data(:,1:DevOnset-1));
%             [ITC2, ITLC2]= get_ITC_AC(data(:,DevOnset:end));
%
%             % Prepare plots
%
%             NBins = 10;
%             subplot(3,4,n)
%
%             %% PLOT THE TIME COURSE, DO NOT USE HISTOGRAMS %%
%
%             histogram(ITC1, NBins,'FaceColor', 'b'); hold on
%             histogram(ITC2, NBins,'FaceColor', 'r')
%             set(gca, 'YLim', [0 1100]);
%             box off
%             l = legend; l.String = {'preDEV', 'postDEV'};
%             legend boxoff
%
%             % Permutation testing of the phase diff
%
%             permutations = 1000;
%
%             [p, obsdiff, effectsize] = permutationTest(ITC1, ITC2, permutations);
%
%             % Store into a cell struct
%             Stats{1,1} = 'pvals'; Stats{1,2} = 'Obs Diff'; Stats{1,3} = 'Eff Size';
%             Stats{n+1,1} = p; Stats{n+1,2} = obsdiff; Stats{n+1,3} = effectsize;
%
%             % Add text
%             if Stats{n+1,1} < .001
%                 text2add = 'p < .001';
%             else
%                 text2add = ['p = ' string(round(Stats{n+1,1},3))];
%             end
%             t = text(0.15,400, text2add); t.FontWeight = 'bold';
%
%             title(sprintf('Subj%d', ff))
%
%             if gg == 2
%                 Group{1}(n,:) = ITC1;
%                 Group{2}(n,:) = ITC2;
%             elseif gg == 4
%                 Group{3}(n,:) = ITC1;
%                 Group{4}(n,:) = ITC2;
%             end
%             n = n+1;
%
%         end
%
%         if gg == 2
%             figure('color', 'white');
%             GrPlot = 1;
%             N = [1,2];
%         elseif gg == 4
%             GrPlot = 2;
%             N = [3,4];
%         end
%
%         figure(2)
%         subplot(1,2,GrPlot)
%         histogram(nanmean(Group{N(1)}), NBins,'FaceColor', 'b'); hold on
%         histogram(nanmean(Group{N(2)}), NBins,'FaceColor', 'r')
%         set(gca, 'YLim', [0 1500]);
%         box off
%         l = legend; l.String = {'preDEV', 'postDEV'};
%         legend boxoff
%
%         % Permutation testing of the phase diff
%
%         permutations = 1000;
%
%         [p, obsdiff, effectsize] = permutationTest(nanmean(Group{1}), nanmean(Group{2}), permutations);
%
%         % Add text
%         if p < .001
%             text2add = 'p < .001';
%         else
%             text2add = ['p = ' string(round(p,3))];
%         end
%         t = text(0.1,400, text2add); t.FontWeight = 'bold';
%
%         title(Trends{gg})
%
%     end
% end
%


