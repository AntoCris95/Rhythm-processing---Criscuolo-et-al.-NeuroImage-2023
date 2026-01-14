

%% new script to extract goodness of fit from Beat models

path2load = 'E:\DATA\Humans - Beatit\DATAproc\TFR\meancorr\Results';
load(fullfile(path2load, 'lowbeta RegrModels.mat'));

SubNames = fieldnames(Models);

for ss = 1:length(SubNames)
    for tr = 1:length(Models.(SubNames{ss}).mdl)
        Rsquared(ss,tr) = Models.(SubNames{ss}).mdl{tr}.Rsquared.Ordinary;
        AdjRsquared(ss,tr) = Models.(SubNames{ss}).mdl{tr}.Rsquared.Adjusted;
    end
end
    
% The non-modelled trials will have zero
% replace with nans before calculating the nanmean

indi = Rsquared  == 0;
Rsquared(indi) = nan;

indi = AdjRsquared  == 0;
AdjRsquared(indi) = nan;

% create tables with goodness of fit

T = table(nanmean(Rsquared,2), nanmean(AdjRsquared,2), 'VariableNames', {'Rsquared', 'AdjRsq'})


