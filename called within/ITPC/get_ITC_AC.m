


function [ITC, ITLC] = get_ITC_AC(data, ch)

if isstruct(data)

    if ~exist('ch', 'var')
        ch = 1:size(data.trial{1},1);
    end

    Data = nan(length(data.trial), length(data.trial{1})); % pre-allocate
    for tt = 1:length(data.trial)
        try 
            Data(tt,:) = nanmean(real(data.trial{tt}(ch,:)),1);
        catch
            if size(Data,2) > size(data.trial{tt},2)
                Data(tt,1:size(data.trial{tt},2)) = nanmean(real(data.trial{tt}(ch,:)),1);
            else
                Data(tt,:) = nanmean(real(data.trial{tt}(ch,1:size(Data,2))),1);
            end
        end
    end
    data = Data;

elseif length(size(data)) > 2

    if ~exist('ch', 'var')
        ch = 1:size(data,2);
    end
    data = squeeze(nanmean(data(:,ch,:),2)); % average channels
end

% Interpolate missing data if necessary, otherwise get nans
data = fillmissing(data, 'pchip');

N = size(data,1);               % number of trials
if isreal(data)
    data = hilbert(data);           % analytic signal
end

% compute inter-trial phase coherence
ITC      = data./abs(data);     % divide by amplitude
ITC      = sum(ITC,1);          % sum angles
ITC      = abs(ITC)/N;          % take the absolute value and normalize
ITC      = squeeze(ITC);        % remove the first singleton dimension

% compute inter-trial linear coherence (itlc)
ITLC      = sum(data) ./ (sqrt(N*sum(abs(data).^2)));
ITLC      = abs(ITLC);          % take the absolute value, i.e. ignore phase
ITLC      = squeeze(ITLC);      % remove the first singleton dimension
