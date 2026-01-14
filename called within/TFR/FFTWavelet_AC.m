
% Time-frequency analysis by combination of FFT and Wavelet transform.
% Works on 2D data: Ntrials x Time
% Call it in a loop if you want to use it over channels as well.

% Use as follows:
% [TF_data] = FFTWavelet_AC(data, Time, Fq_OI)

% With:
% data being a 2D data mat
% Time being a time-vector 1xN
% Fq_OI being a 1xN vector with frequencies of interest or a 1x2 vector
% with first and end Fq of interest. 



function [TF_data] = FFTWavelet_AC(data, Time, Fq_OI)

% Avoid NaN values
if find(isnan(data))
    data = fillmissing(data, 'pchip');
    if isnan(data)
        error('NaN values in the data')
    end
end

% Keep NxTime
if size(data,1) == length(Time)
    data = data';
end

% Set up parameters

TimeSteps = mean(diff(Time));
Fs = 1 / TimeSteps; % Hz, Sampling frequency = inverse of the interval between time-samples
Fq_Steps = round(1 / (abs(Time(1)) + Time(end)),3); % Frequency resolution = inverse of the period

if numel(Fq_OI) == 2
    Fq_OI = Fq_OI(1) : Fq_Steps : Fq_OI(2);
end

cycles = [3 10]; % from 3 to 10 cycles
nCycles = round(linspace(cycles(1), cycles(2), length(Fq_OI))); % N of cycles gradually changes across frequencies

WavTime = -1 : TimeSteps : 1; % this time does not need to match with data time
nConv = length(WavTime) + numel(data)-1; %number of convolutions
WaveLength = round((length(WavTime)-1)/2);

% Here we go

% 1. Calculate fft data

% We can concatenate multiple trials and perform fft once
if size(data,1) > 1
    fft_data = fft(reshape(data', 1,[]),nConv); % nConv used to zero-pad the remaining data
else
    fft_data = fft(data, nConv);
end

% 2. Wavelet transform
% Loop over frequencies

TF_data = zeros([size(data,1), length(Fq_OI), size(data,2)]); % pre-allocate
ThirdD = size(data,2);

for ff = 1:length(Fq_OI)
    
    % Create time-domain wavelet
    Width = nCycles(ff) / (2*pi*Fq_OI(ff)); % the width changes across frequencies and according to N of cycles
    Gaussian = exp(-(WavTime).^2./(2*Width^2)); 
    
    complexSineWave = exp(1i*2*pi*Fq_OI(ff)*WavTime);
    Wavelet = complexSineWave .* Gaussian;
    
    % Compute Fourier coefficients of wavelet 
    fft_Wavelet = fft(Wavelet, nConv); 
    fft_Wavelet = fft_Wavelet./ max(fft_Wavelet); % normalize amplitude
    
    % Multiply fft_data with fft_Wavelet
    tmp = fft_data .* fft_Wavelet;
    
    % Inverse Fourier transform
    tmp = ifft(tmp, nConv);
    
    % Truncate edges
    tmp = tmp((WaveLength):end-WaveLength);
    
    % Reverse concatenation -> Back to trial-by-trial
    try
        if size(data,1) > 1
            tmp = reshape(tmp, size(data,2), size(data,1))';
        end
    catch
        tmp(end) = [];
        if size(data,1) > 1
            tmp = reshape(tmp, size(data,2), size(data,1))';
        end
    end
     % Transpose if necessary
    if size(tmp,1) ~= size(data,1) 
        tmp = tmp';
    end
    
    % Create a 3D data mat
    
%     TF_data(:,ff,:) = tmp; % complex exponentials
%     TF_phase(:,ff,:) = angle(tmp); % phase
%     TF_power(:,ff,:) = (abs(tmp)).*2;

% We shouldn't trust the phase estimates of this signal, so for our
% purpose, we take the power:
    
    TF_data(:,ff,:) = single((abs(tmp(:,1:ThirdD))).*2); 
    
end

