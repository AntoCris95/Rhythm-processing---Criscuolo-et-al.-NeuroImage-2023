

% % Artifact suppresion (AS) % %

% We will perform AS on a single-channel and -trial level.
% Outliers are estimated based on a thresh criterion:
% - the data-driven threshold is either 6*abs(mean) or based on derivatives;
% - using a fixed amplitude threshold is possible, currenlty set at 100uV;
% - data can either be raw amp or normalized amp.

% Written by Antonio Criscuolo


function [data, Artifacts] = ArtSuppression_AC(data, Normalize, opt)

if ~exist('Normalize', 'var')
    Normalize = 1; 
end
if ~exist('opt', 'var')
    opt = 2;
end

% Looping through trials and channels

for tr = 1:length(data.trial)
    
    % Start at the beginning of the trial
    timeOI = [0 data.time{tr}(end)-1];
    
    timeInd = findWithin_AC(timeOI, data.time{tr});
    tmpdata = data.trial{tr};
    
    for cc = 1:size(tmpdata,1)
        
        if Normalize
            tmpdata(cc,:) = normalize(tmpdata(cc,:),2);
        end
        
        if opt == 1 && Normalize == 0
            
            % Set fixed thresh
            thresh = 100; % uV
            outliers = find(abs(tmpdata(cc,:)) >= thresh);
            
        elseif opt == 2 
            
            % Set data-driven thresh
            MultFact = 4;
            thresh = mean(abs(tmpdata(cc,abs(tmpdata(cc,:))>1)))*MultFact;
            outliers = find(abs(tmpdata(cc,:)) >= thresh);
            
        elseif opt == 3
            
            % New thresh based on deriv
            Diff = diff(tmpdata(cc,:));
            deriv = Diff./nanmean(Diff);
            deriv = normalize(deriv,2);
            
            MultFact = 4;
            thresh = mean(abs(deriv(deriv>1)),'omitnan')*MultFact;
            outliers = find(abs(deriv) >= thresh);
        end

        % Interpolate also in neighboring windows
        pad = round(.02*data.fsample);
        outliers = addNaNs_AC(outliers, pad);
        
        % Make sure we're in the time-window of interest
        outliers = outliers(findWithin_AC([timeInd(1), timeInd(end)], outliers));
        
        % Replace outliers with NaNs
        data.trial{tr}(cc,outliers) = nan;
        
        % Store info on the outliers
        Artifacts.Length(tr,cc) = length(outliers) / data.fsample;
        Artifacts.Thresh(cc) = thresh;
    end
end

% Use interpolation to replace NaNs %

data = interpolate_AC(data);

% Check threshold
% figure; fullScreenFig  
% set(gcf, 'Position', [141 299 1633 420])
% 
% thresh = ones([1 length(tmpdata)])*thresh;
% plot(data.time{1}, tmpdata(cc,:)); hold on
% th = plot(data.time{1}, thresh, '--');
% plot(data.time{1}, -thresh, '--')
% legend(th, 'thresh'); legend boxoff
% AdjAxes_AC

