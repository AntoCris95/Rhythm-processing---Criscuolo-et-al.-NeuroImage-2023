
function data = get_TFR_AC(data, datatype, FQS, chs_OI)

% Set up params

if ~exist('FQS', 'var')
    FQStep = 1;
    FQS = 1 : FQStep : 40;
end
if length(FQS) == 2
    FQStep = 1;
    FQS = FQS(1) : FQStep : FQS(2);
end

Method = 'mtmconvol'; % options: mtmconvol, tfr, wavelet, fftcwt

windowsize = .02; 
TOI = data.time{1}(1) + (windowsize) : windowsize : data.time{1}(end) - (windowsize);


% Procede to time-frequency analysis

cfg = [];
cfg.method = Method;

if datatype
    cfg.output = 'fourier'; % complex spectra
else
    cfg.output = 'pow';
end

% Standard params
if exist('chs_OI', 'var')
    cfg.channel = chs_OI;
% else
%     cfg.channel         = {'EEG'};
end
cfg.keeptrials      = 'yes';
cfg.pad             = 'nextpow2';
cfg.polyremoval     = 0; % the 0 order polyn (mean subtraction; the 1st order (detrending + demean)
cfg.toi             = TOI;
cfg.foi             = FQS;

% Method-specific params

if strcmp(cfg.method, 'mtmconvol')
    
    smoothing       = 2; % only effective
    cfg.taper       = 'hanning';
    cfg.tapsmofrq   = smoothing;
    cfg.t_ftimwin   = ones(length(cfg.foi),1); % 1x numfoi - length of the time-window, in seconds
    
    data = ft_freqanalysis(cfg, data);
    
else % continuous wavelet transform
    
    data = call2wavelet_AC(cfg, data);
    
end



