
function go_FastTFR_AC(subj)

%% Set up

if nargin < 1
    subj= input('Subj number?');
end

datadir = getSubjDir(subj);
outdir= fullfile(datadir.subj, 'TFR');

load(fullfile(datadir.main, 'TFRheader.mat'));
files = dir(fullfile(outdir, 'but2*.mat')); 

Fq_OI= [1 40];


%% Here we go

for ff = 1:length(files)
    
    fprintf('\n Preparing file %d / %d for TFR', ff, length(files))
    
    load(fullfile(outdir, files(ff).name));
    
    Time = data.time{1};
    FQStep= round(1 / (abs(Time(1)) + Time(end)),3); % Frequency resolution = inverse of the period
    FqAll = Fq_OI(1) : FQStep : Fq_OI(2);
    
    % Check Events
    
    TotNEvents = length(data.events);
    for ee = 1:TotNEvents
        ALLEvents{ee} = data.events(ee).code;
    end
    Events = unique(ALLEvents);
    NEvents = length(Events);
    
    DATA = data;
    
    fprintf('\n Using parallel computing for TFR')
            
    for ee = 1:NEvents
        
        fprintf('\n Looping over Event %d / %d', ee, NEvents)
        
        trials2use = find(ismember(ALLEvents, Events{ee}));
        saveName= ['fftcwt ' Events{ee} ' ' files(ff).name];
        
        if ~exist(fullfile(outdir, saveName))
            
            Data = zeros([length(trials2use), size(DATA.trial{1},1), size(DATA.trial{1},2)]); % Trials x Chs X Time
            
            for tt = 1:length(trials2use)
                for cc = 1:size(DATA.trial{1},1)
                    Data(tt,cc,:) = DATA.trial{trials2use(tt)}(cc,:);
                end
            end
            
            
            % % Initiate parallel loops % %
            try, parpool, end
            
            % Iterate through channels %
            
            TF_Data = zeros([size(Data,1), size(Data,2), length(FqAll), size(Data,3)]);
            
            parfor cc = 1:size(Data,2)
                TF_Data(:,cc,:,:) = FFTWavelet_AC(squeeze(Data(:,cc,:)), Time, Fq_OI)
            end
            
            
            % Prepare for letswave data structure
            
            % Create FC chan
            
            Labels = DATA.label;
            
            indch = 1:4;
            clear data Data % letswave will need 'data' when saving
            
            % Reduce time dimension
            
            TOF = [-1 1];
            tind = find(Time >= TOF(1) & Time <= TOF(2));
            
            Data = [];
            Data = zeros([size(TF_Data,1), size(TF_Data,2)+1, size(TF_Data,3), length(tind)]);
            Data = TF_Data(:,:,:,tind);
            Data(:,6,:,:) = nanmean(TF_Data(:,indch,:,tind),2);
            
            
            % Bring into letswave format
            
            Nrep= size(Data, 1);
            Nch= size(Data, 2);
            Nfqs= size(Data, 3);
            Ntpoints= size(Data, 4);
            
            data(1:Nrep,1:Nch,1,1,1:Nfqs,1:Ntpoints)= Data;
            data = single(data);
            
            % Simulate header structure for letswave
            
            headName= strsplit(saveName, '.');  headName= headName{1};
            header.name = headName;
            header.datasize = size(data);
            header.xstart = TOF(1);
            header.ystart = Fq_OI(1);
            header.xstep = Time(2) - Time(1);
            header.xend = TOF(2);
            
            header.chanlocs(6:end)= [];
            header.chanlocs(5).labels = 'Pz';
            header.chanlocs(6).labels = 'FC';
            
            header.events= [];
            header.events.code= Events{ee};
            header.events.latency= 0;
            header.events.epoch= 1;
            
            %% Save
            
            fprintf('\n And saving!')
            
            save(fullfile(outdir, saveName), 'data', '-v7.3');
            save(fullfile(outdir, [headName '.lw6']), 'header');
            
            clear data Data
            
        end
    end
end



