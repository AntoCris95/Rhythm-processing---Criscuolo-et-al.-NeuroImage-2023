
function Quantify_BetaDynamics(sess, BSLcorr)

% Quantify Beta ERD and ERS

% Created in May 2020
% Written by Antonio Criscuolo


% Set up

if nargin < 1
    sess = input('Session number?');
    BSLcorr= input('Use BSL-corrected data? 0= No, 1= Yes');
end

datadir = getSessDir(sess);
datadir.output = fullfile(datadir.sess, 'DATAproc');

if BSLcorr == 1
    
    outdir= fullfile(datadir.output, 'TFR', 'BSLcorr');
    files = dir(fullfile(outdir, 'bl cwt*.mat'));
    
else
    
    outdir= fullfile(datadir.output, 'TFR', 'meancorr');
    files = dir(fullfile(outdir, 'avg *.mat'));
    
end

lwdata= load(fullfile(datadir.main, 'TFRheader.mat'));
header = lwdata.header; clear lwdata

% Set up

saveName= fullfile(outdir, 'Results', 'BetaDynamics.mat');
ExcelName= fullfile(outdir, 'Results', 'BetaDynamics.xlsx');
loadName = fullfile(outdir, 'Results', 'SSData_MAT.mat');

if ~exist(saveName)
    
    if ~exist(loadName)
        Pack_TFR_SSdata(sess, BSLcorr);
        load(loadName)
    else
        load(loadName)
    end
    
        
    %% Quantify Beta dynamics
    
    % First, let's define the pre- and post- stimulus windows relative to the
    % stim onset
    
    Time = STD.alpha.time;
    
    Prestim= find(Time < 0);
    Postim= find(Time > 0 & Time <= 0.2);
    PostERS= find(Time >= 0.2);
    
    % We use these two windows to find peaks and latencies of 
    % ERD and ERS
    
    ThreshFact= 1;
    NElements = size(STD.alpha.nanmean,1);
    
    for ss = 1:NElements
        
        %% STDs
        
        % Beta
        
        ERDmaxPre= find(STDs.beta.nanmean(ss,Prestim) == min(STDs.beta.nanmean(ss,Prestim)),1);
        STDs.beta.ERDmaxPre(ss)= STDs.beta.nanmean(ss,Prestim(ERDmaxPre));
        STDs.beta.ERDLatPre(ss)= Time(Prestim(ERDmaxPre));
        
        ERSmax= find(STDs.beta.nanmean(ss,Postim) == max(STDs.beta.nanmean(ss,Postim)),1);
        STDs.beta.ERSmax(ss)= STDs.beta.nanmean(ss,Postim(ERSmax));
        STDs.beta.ERSLat(ss)= Time(Postim(ERSmax));
        
        ERDonsetPost= find(STDs.beta.nanmean(ss,PostERS) <= - ThreshFact*nanmean(STDs.beta.SE),1);
        try STDs.beta.ERDonsetPost(ss)= Time(PostERS(ERDonsetPost));
        catch STDs.beta.ERDonsetPost(ss)= nan; end
        
        ERDmaxPost= find(STDs.beta.nanmean(ss,PostERS) == min(STDs.beta.nanmean(ss,PostERS)),1);
        STDs.beta.ERDmaxPost(ss)= STDs.beta.nanmean(ss,PostERS(ERDmaxPost));
        STDs.beta.ERDLatPost(ss)= Time(PostERS(ERDmaxPost));
        
        
        % Lowbeta
        
        ERDmaxPre= find(STDs.lowbeta.nanmean(ss,Prestim) == min(STDs.lowbeta.nanmean(ss,Prestim)),1);
        STDs.lowbeta.ERDmaxPre(ss)= STDs.lowbeta.nanmean(ss,Prestim(ERDmaxPre));
        STDs.lowbeta.ERDLatPre(ss)= Time(Prestim(ERDmaxPre));
        
        ERSmax= find(STDs.lowbeta.nanmean(ss,Postim) == max(STDs.lowbeta.nanmean(ss,Postim)),1);
        STDs.lowbeta.ERSmax(ss)= STDs.lowbeta.nanmean(ss,Postim(ERSmax));
        STDs.lowbeta.ERSLat(ss)= Time(Postim(ERSmax));
        
        ERDonsetPost= find(STDs.lowbeta.nanmean(ss,PostERS) <= - ThreshFact*nanmean(STDs.lowbeta.SE),1);
        try STDs.lowbeta.ERDonsetPost(ss)= Time(PostERS(ERDonsetPost));
        catch STDs.lowbeta.ERDonsetPost(ss)= nan; end
        
        ERDmaxPost= find(STDs.lowbeta.nanmean(ss,PostERS) == min(STDs.lowbeta.nanmean(ss,PostERS)),1);
        STDs.lowbeta.ERDmaxPost(ss)= STDs.lowbeta.nanmean(ss,PostERS(ERDmaxPost));
        STDs.lowbeta.ERDLatPost(ss)= Time(PostERS(ERDmaxPost));
        
        
        % Highbeta
        
        ERDmaxPre= find(STDs.highbeta.nanmean(ss,Prestim) == min(STDs.highbeta.nanmean(ss,Prestim)),1);
        STDs.highbeta.ERDmaxPre(ss)= STDs.highbeta.nanmean(ss,Prestim(ERDmaxPre));
        STDs.highbeta.ERDLatPre(ss)= Time(Prestim(ERDmaxPre));
        
        ERSmax= find(STDs.highbeta.nanmean(ss,Postim) == max(STDs.highbeta.nanmean(ss,Postim)),1);
        STDs.highbeta.ERSmax(ss)= STDs.highbeta.nanmean(ss,Postim(ERSmax));
        STDs.highbeta.ERSLat(ss)= Time(Postim(ERSmax));
        
        ERDonsetPost= find(STDs.highbeta.nanmean(ss,PostERS) <= - ThreshFact*nanmean(STDs.highbeta.SE),1);
        try STDs.highbeta.ERDonsetPost(ss)= Time(PostERS(ERDonsetPost));
        catch STDs.highbeta.ERDonsetPost(ss)= nan; end
        
        ERDmaxPost= find(STDs.highbeta.nanmean(ss,PostERS) == min(STDs.highbeta.nanmean(ss,PostERS)),1);
        STDs.highbeta.ERDmaxPost(ss)= STDs.highbeta.nanmean(ss,PostERS(ERDmaxPost));
        STDs.highbeta.ERDLatPost(ss)= Time(PostERS(ERDmaxPost));
        
        
        
        %% STDw
        
        % Beta
        
        ERDmaxPre= find(STDw.beta.nanmean(ss,Prestim) == min(STDw.beta.nanmean(ss,Prestim)),1);
        STDw.beta.ERDmaxPre(ss)= STDw.beta.nanmean(ss,Prestim(ERDmaxPre));
        STDw.beta.ERDLatPre(ss)= Time(Prestim(ERDmaxPre));
        
        ERSmax= find(STDw.beta.nanmean(ss,Postim) == max(STDw.beta.nanmean(ss,Postim)),1);
        STDw.beta.ERSmax(ss)= STDw.beta.nanmean(ss,Postim(ERSmax));
        STDw.beta.ERSLat(ss)= Time(Postim(ERSmax));
        
        ERDonsetPost= find(STDw.beta.nanmean(ss,PostERS) <= - ThreshFact*nanmean(STDw.beta.SE),1);
        try STDw.beta.ERDonsetPost(ss)= Time(PostERS(ERDonsetPost));
        catch STDw.beta.ERDonsetPost(ss)= nan; end
        
        ERDmaxPost= find(STDw.beta.nanmean(ss,PostERS) == min(STDw.beta.nanmean(ss,PostERS)),1);
        STDw.beta.ERDmaxPost(ss)= STDw.beta.nanmean(ss,PostERS(ERDmaxPost));
        STDw.beta.ERDLatPost(ss)= Time(PostERS(ERDmaxPost));
        
        
        % Lowbeta
        
        ERDmaxPre= find(STDw.lowbeta.nanmean(ss,Prestim) == min(STDw.lowbeta.nanmean(ss,Prestim)),1);
        STDw.lowbeta.ERDmaxPre(ss)= STDw.lowbeta.nanmean(ss,Prestim(ERDmaxPre));
        STDw.lowbeta.ERDLatPre(ss)= Time(Prestim(ERDmaxPre));
        
        ERSmax= find(STDw.lowbeta.nanmean(ss,Postim) == max(STDw.lowbeta.nanmean(ss,Postim)),1);
        STDw.lowbeta.ERSmax(ss)= STDw.lowbeta.nanmean(ss,Postim(ERSmax));
        STDw.lowbeta.ERSLat(ss)= Time(Postim(ERSmax));
        
        ERDonsetPost= find(STDw.lowbeta.nanmean(ss,PostERS) <= - ThreshFact*nanmean(STDw.lowbeta.SE),1);
        try STDw.lowbeta.ERDonsetPost(ss)= Time(PostERS(ERDonsetPost));
        catch STDw.lowbeta.ERDonsetPost(ss)= nan; end
        
        ERDmaxPost= find(STDw.lowbeta.nanmean(ss,PostERS) == min(STDw.lowbeta.nanmean(ss,PostERS)),1);
        STDw.lowbeta.ERDmaxPost(ss)= STDw.lowbeta.nanmean(ss,PostERS(ERDmaxPost));
        STDw.lowbeta.ERDLatPost(ss)= Time(PostERS(ERDmaxPost));
        
        
        % Highbeta
        
        ERDmaxPre= find(STDw.highbeta.nanmean(ss,Prestim) == min(STDw.highbeta.nanmean(ss,Prestim)),1);
        STDw.highbeta.ERDmaxPre(ss)= STDw.highbeta.nanmean(ss,Prestim(ERDmaxPre));
        STDw.highbeta.ERDLatPre(ss)= Time(Prestim(ERDmaxPre));
        
        ERSmax= find(STDw.highbeta.nanmean(ss,Postim) == max(STDw.highbeta.nanmean(ss,Postim)),1);
        STDw.highbeta.ERSmax(ss)= STDw.highbeta.nanmean(ss,Postim(ERSmax));
        STDw.highbeta.ERSLat(ss)= Time(Postim(ERSmax));
        
        ERDonsetPost= find(STDw.highbeta.nanmean(ss,PostERS) <= - ThreshFact*nanmean(STDw.highbeta.SE),1);
        try STDw.highbeta.ERDonsetPost(ss)= Time(PostERS(ERDonsetPost));
        catch STDw.highbeta.ERDonsetPost(ss)= nan; end
        
        ERDmaxPost= find(STDw.highbeta.nanmean(ss,PostERS) == min(STDw.highbeta.nanmean(ss,PostERS)),1);
        STDw.highbeta.ERDmaxPost(ss)= STDw.highbeta.nanmean(ss,PostERS(ERDmaxPost));
        STDw.highbeta.ERDLatPost(ss)= Time(PostERS(ERDmaxPost));
        
        
        %% DEVs
        
        % Beta
        
        ERDmaxPre= find(DEVs.beta.nanmean(ss,Prestim) == min(DEVs.beta.nanmean(ss,Prestim)),1);
        DEVs.beta.ERDmaxPre(ss)= DEVs.beta.nanmean(ss,Prestim(ERDmaxPre));
        DEVs.beta.ERDLatPre(ss)= Time(Prestim(ERDmaxPre));
        
        ERSmax= find(DEVs.beta.nanmean(ss,Postim) == max(DEVs.beta.nanmean(ss,Postim)),1);
        DEVs.beta.ERSmax(ss)= DEVs.beta.nanmean(ss,Postim(ERSmax));
        DEVs.beta.ERSLat(ss)= Time(Postim(ERSmax));
        
        ERDonsetPost= find(DEVs.beta.nanmean(ss,PostERS) <= - ThreshFact*nanmean(DEVs.beta.SE),1);
        try DEVs.beta.ERDonsetPost(ss)= Time(PostERS(ERDonsetPost));
        catch DEVs.beta.ERDonsetPost(ss)= nan; end
        
        ERDmaxPost= find(DEVs.beta.nanmean(ss,PostERS) == min(DEVs.beta.nanmean(ss,PostERS)),1);
        DEVs.beta.ERDmaxPost(ss)= DEVs.beta.nanmean(ss,PostERS(ERDmaxPost));
        DEVs.beta.ERDLatPost(ss)= Time(PostERS(ERDmaxPost));
        
        
        % Lowbeta
        
        ERDmaxPre= find(DEVs.lowbeta.nanmean(ss,Prestim) == min(DEVs.lowbeta.nanmean(ss,Prestim)),1);
        DEVs.lowbeta.ERDmaxPre(ss)= DEVs.lowbeta.nanmean(ss,Prestim(ERDmaxPre));
        DEVs.lowbeta.ERDLatPre(ss)= Time(Prestim(ERDmaxPre));
        
        ERSmax= find(DEVs.lowbeta.nanmean(ss,Postim) == max(DEVs.lowbeta.nanmean(ss,Postim)),1);
        DEVs.lowbeta.ERSmax(ss)= DEVs.lowbeta.nanmean(ss,Postim(ERSmax));
        DEVs.lowbeta.ERSLat(ss)= Time(Postim(ERSmax));
        
        ERDonsetPost= find(DEVs.lowbeta.nanmean(ss,PostERS) <= - ThreshFact*nanmean(DEVs.lowbeta.SE),1);
        try DEVs.lowbeta.ERDonsetPost(ss)= Time(PostERS(ERDonsetPost));
        catch DEVs.lowbeta.ERDonsetPost(ss)= nan; end
        
        ERDmaxPost= find(DEVs.lowbeta.nanmean(ss,PostERS) == min(DEVs.lowbeta.nanmean(ss,PostERS)),1);
        DEVs.lowbeta.ERDmaxPost(ss)= DEVs.lowbeta.nanmean(ss,PostERS(ERDmaxPost));
        DEVs.lowbeta.ERDLatPost(ss)= Time(PostERS(ERDmaxPost));
        
        
        % Highbeta
        
        ERDmaxPre= find(DEVs.highbeta.nanmean(ss,Prestim) == min(DEVs.highbeta.nanmean(ss,Prestim)),1);
        DEVs.highbeta.ERDmaxPre(ss)= DEVs.highbeta.nanmean(ss,Prestim(ERDmaxPre));
        DEVs.highbeta.ERDLatPre(ss)= Time(Prestim(ERDmaxPre));
        
        ERSmax= find(DEVs.highbeta.nanmean(ss,Postim) == max(DEVs.highbeta.nanmean(ss,Postim)),1);
        DEVs.highbeta.ERSmax(ss)= DEVs.highbeta.nanmean(ss,Postim(ERSmax));
        DEVs.highbeta.ERSLat(ss)= Time(Postim(ERSmax));
        
        ERDonsetPost= find(DEVs.highbeta.nanmean(ss,PostERS) <= - ThreshFact*nanmean(DEVs.highbeta.SE),1);
        try DEVs.highbeta.ERDonsetPost(ss)= Time(PostERS(ERDonsetPost));
        catch DEVs.highbeta.ERDonsetPost(ss)= nan; end
        
        ERDmaxPost= find(DEVs.highbeta.nanmean(ss,PostERS) == min(DEVs.highbeta.nanmean(ss,PostERS)),1);
        DEVs.highbeta.ERDmaxPost(ss)= DEVs.highbeta.nanmean(ss,PostERS(ERDmaxPost));
        DEVs.highbeta.ERDLatPost(ss)= Time(PostERS(ERDmaxPost));
        
        
        
        %% DEVw
        
        % Beta
        
        ERDmaxPre= find(DEVw.beta.nanmean(ss,Prestim) == min(DEVw.beta.nanmean(ss,Prestim)),1);
        DEVw.beta.ERDmaxPre(ss)= DEVw.beta.nanmean(ss,Prestim(ERDmaxPre));
        DEVw.beta.ERDLatPre(ss)= Time(Prestim(ERDmaxPre));
        
        ERSmax= find(DEVw.beta.nanmean(ss,Postim) == max(DEVw.beta.nanmean(ss,Postim)),1);
        DEVw.beta.ERSmax(ss)= DEVw.beta.nanmean(ss,Postim(ERSmax));
        DEVw.beta.ERSLat(ss)= Time(Postim(ERSmax));
        
        ERDonsetPost= find(DEVw.beta.nanmean(ss,PostERS) <= - ThreshFact*nanmean(DEVw.beta.SE),1);
        try DEVw.beta.ERDonsetPost(ss)= Time(PostERS(ERDonsetPost));
        catch DEVw.beta.ERDonsetPost(ss)= nan; end
        
        ERDmaxPost= find(DEVw.beta.nanmean(ss,PostERS) == min(DEVw.beta.nanmean(ss,PostERS)),1);
        DEVw.beta.ERDmaxPost(ss)= DEVw.beta.nanmean(ss,PostERS(ERDmaxPost));
        DEVw.beta.ERDLatPost(ss)= Time(PostERS(ERDmaxPost));
        
        
        % Lowbeta
        
        ERDmaxPre= find(DEVw.lowbeta.nanmean(ss,Prestim) == min(DEVw.lowbeta.nanmean(ss,Prestim)),1);
        DEVw.lowbeta.ERDmaxPre(ss)= DEVw.lowbeta.nanmean(ss,Prestim(ERDmaxPre));
        DEVw.lowbeta.ERDLatPre(ss)= Time(Prestim(ERDmaxPre));
        
        ERSmax= find(DEVw.lowbeta.nanmean(ss,Postim) == max(DEVw.lowbeta.nanmean(ss,Postim)),1);
        DEVw.lowbeta.ERSmax(ss)= DEVw.lowbeta.nanmean(ss,Postim(ERSmax));
        DEVw.lowbeta.ERSLat(ss)= Time(Postim(ERSmax));
        
        ERDonsetPost= find(DEVw.lowbeta.nanmean(ss,PostERS) <= - ThreshFact*nanmean(DEVw.lowbeta.SE),1);
        try DEVw.lowbeta.ERDonsetPost(ss)= Time(PostERS(ERDonsetPost));
        catch DEVw.lowbeta.ERDonsetPost(ss)= nan; end
        
        ERDmaxPost= find(DEVw.lowbeta.nanmean(ss,PostERS) == min(DEVw.lowbeta.nanmean(ss,PostERS)),1);
        DEVw.lowbeta.ERDmaxPost(ss)= DEVw.lowbeta.nanmean(ss,PostERS(ERDmaxPost));
        DEVw.lowbeta.ERDLatPost(ss)= Time(PostERS(ERDmaxPost));
        
        
        % Highbeta
        
        ERDmaxPre= find(DEVw.highbeta.nanmean(ss,Prestim) == min(DEVw.highbeta.nanmean(ss,Prestim)),1);
        DEVw.highbeta.ERDmaxPre(ss)= DEVw.highbeta.nanmean(ss,Prestim(ERDmaxPre));
        DEVw.highbeta.ERDLatPre(ss)= Time(Prestim(ERDmaxPre));
        
        ERSmax= find(DEVw.highbeta.nanmean(ss,Postim) == max(DEVw.highbeta.nanmean(ss,Postim)),1);
        DEVw.highbeta.ERSmax(ss)= DEVw.highbeta.nanmean(ss,Postim(ERSmax));
        DEVw.highbeta.ERSLat(ss)= Time(Postim(ERSmax));
        
        ERDonsetPost= find(DEVw.highbeta.nanmean(ss,PostERS) <= - ThreshFact*nanmean(DEVw.highbeta.SE),1);
        try DEVw.highbeta.ERDonsetPost(ss)= Time(PostERS(ERDonsetPost));
        catch DEVw.highbeta.ERDonsetPost(ss)= nan; end
        
        ERDmaxPost= find(DEVw.highbeta.nanmean(ss,PostERS) == min(DEVw.highbeta.nanmean(ss,PostERS)),1);
        DEVw.highbeta.ERDmaxPost(ss)= DEVw.highbeta.nanmean(ss,PostERS(ERDmaxPost));
        DEVw.highbeta.ERDLatPost(ss)= Time(PostERS(ERDmaxPost));
        
        
    end
    
    
    
    %% Run stats on lowbeta dynamics
    
    % ERD amp
    [h, p, ci, stats] = ttest(STDs.lowbeta.ERDmaxPre, STDw.lowbeta.ERDmaxPre);
    
    TStats.STDsw.ERDamp.P= p;
    TStats.STDsw.ERDamp.TStat= stats.tstat;
    TStats.STDsw.ERDamp.DF= stats.df;
    TStats.STDsw.ERDamp.SD= stats.sd;
    TStats.STDsw.ERDamp.CI= ci;
    
    % ERD latency
    [h, p, ci, stats] = ttest(STDs.lowbeta.ERDLatPre, STDw.lowbeta.ERDLatPre);
    
    TStats.STDsw.ERDlat.P= p;
    TStats.STDsw.ERDlat.TStat= stats.tstat;
    TStats.STDsw.ERDlat.DF= stats.df;
    TStats.STDsw.ERDlat.SD= stats.sd;
    TStats.STDsw.ERDlat.CI= ci;
    
    % ERS amp
    [h, p, ci, stats] = ttest(STDs.lowbeta.ERSmax, STDw.lowbeta.ERSmax);
    
    TStats.STDsw.ERSamp.P= p;
    TStats.STDsw.ERSamp.TStat= stats.tstat;
    TStats.STDsw.ERSamp.DF= stats.df;
    TStats.STDsw.ERSamp.SD= stats.sd;
    TStats.STDsw.ERSamp.CI= ci;
    
    % ERS latency
    [h, p, ci, stats] = ttest(STDs.lowbeta.ERSLat, STDw.lowbeta.ERSLat);
    
    TStats.STDsw.ERSlat.P= p;
    TStats.STDsw.ERSlat.TStat= stats.tstat;
    TStats.STDsw.ERSlat.DF= stats.df;
    TStats.STDsw.ERSlat.SD= stats.sd;
    TStats.STDsw.ERSlat.CI= ci;
    
    
    % ERD Post amp
    [h, p, ci, stats] = ttest(STDs.lowbeta.ERDmaxPost, STDw.lowbeta.ERDmaxPost);
    
    TStats.STDsw.ERDampPost.P= p;
    TStats.STDsw.ERDampPost.TStat= stats.tstat;
    TStats.STDsw.ERDampPost.DF= stats.df;
    TStats.STDsw.ERDampPost.SD= stats.sd;
    TStats.STDsw.ERDampPost.CI= ci;
    
    % ERD Post latency
    [h, p, ci, stats] = ttest(STDs.lowbeta.ERDLatPost, STDw.lowbeta.ERDLatPost);
    
    TStats.STDsw.ERDlatPost.P= p;
    TStats.STDsw.ERDlatPost.TStat= stats.tstat;
    TStats.STDsw.ERDlatPost.DF= stats.df;
    TStats.STDsw.ERDlatPost.SD= stats.sd;
    TStats.STDsw.ERDlatPost.CI= ci;
    
    % ERD Post onset
    [h, p, ci, stats] = ttest(STDs.lowbeta.ERDonsetPost, STDw.lowbeta.ERDonsetPost);
    
    TStats.STDsw.ERDonsetPost.P= p;
    TStats.STDsw.ERDonsetPost.TStat= stats.tstat;
    TStats.STDsw.ERDonsetPost.DF= stats.df;
    TStats.STDsw.ERDonsetPost.SD= stats.sd;
    TStats.STDsw.ERDonsetPost.CI= ci;
    
    
    %% Show tab with results
    
    % Mean STD
    
    STD.ERDmax(1,1)= nanmean(STDs.lowbeta.ERDmaxPre);
    STD.ERDlat(1,1)= nanmean(STDs.lowbeta.ERDLatPre);
    STD.ERSmax(1,1)= nanmean(STDs.lowbeta.ERSmax);
    STD.ERSlat(1,1)= nanmean(STDs.lowbeta.ERSLat);
    STD.ERDonsetPost(1,1)= nanmean(STDs.lowbeta.ERDonsetPost);
    STD.ERDmaxPost(1,1)= nanmean(STDs.lowbeta.ERDmaxPost);
    STD.ERDlatPost(1,1)= nanmean(STDs.lowbeta.ERDLatPost);
    
    STD.ERDmax(2,1)= nanmean(STDw.lowbeta.ERDmaxPre);
    STD.ERDlat(2,1)= nanmean(STDw.lowbeta.ERDLatPre);
    STD.ERSmax(2,1)= nanmean(STDw.lowbeta.ERSmax);
    STD.ERSlat(2,1)= nanmean(STDw.lowbeta.ERSLat);
    STD.ERDonsetPost(2,1)= nanmean(STDw.lowbeta.ERDonsetPost);
    STD.ERDmaxPost(2,1)= nanmean(STDw.lowbeta.ERDmaxPost);
    STD.ERDlatPost(2,1)= nanmean(STDw.lowbeta.ERDLatPost);
    
    STD= struct2table(STD)
    
    % Mean DEV
    
    stdERD= std(DEVs.lowbeta.ERDmaxPre);
    DEVs.lowbeta.ERDmaxPre(find(abs(DEVs.lowbeta.ERDmaxPre) >= stdERD))= nan;
    DEVs.lowbeta.ERDLatPre(find(abs(DEVs.lowbeta.ERDmaxPre) >= stdERD))= nan;
    
    DEV.ERDmax(1,1)= nanmean(DEVs.lowbeta.ERDmaxPre);
    DEV.ERDlat(1,1)= nanmean(DEVs.lowbeta.ERDLatPre);
    
    stdERS= std(DEVs.lowbeta.ERSmax);
    DEVs.lowbeta.ERSmax(find(abs(DEVs.lowbeta.ERSmax) >= stdERS))= nan;
    DEVs.lowbeta.ERSLat(find(abs(DEVs.lowbeta.ERSmax) >= stdERS))= nan;
    
    DEV.ERSmax(1,1)= nanmean(DEVs.lowbeta.ERSmax);
    DEV.ERSlat(1,1)= nanmean(DEVs.lowbeta.ERSLat);
    
    stdERD= std(DEVs.lowbeta.ERDmaxPost);
    DEVs.lowbeta.ERDmaxPost(find(abs(DEVs.lowbeta.ERDmaxPost) >= stdERD))= nan;
    DEVs.lowbeta.ERDLatPost(find(abs(DEVs.lowbeta.ERDmaxPost) >= stdERD))= nan;
    
    DEV.ERDonsetPost(1,1)= nanmean(DEVs.lowbeta.ERDonsetPost);
    DEV.ERDmaxPost(1,1)= nanmean(DEVs.lowbeta.ERDmaxPost);
    DEV.ERDlatPost(1,1)= nanmean(DEVs.lowbeta.ERDLatPost);
    
    stdERD= std(DEVw.lowbeta.ERDmaxPre);
    DEVw.lowbeta.ERDmaxPre(find(abs(DEVw.lowbeta.ERDmaxPre) >= stdERD))= nan;
    DEVw.lowbeta.ERDLatPre(find(abs(DEVw.lowbeta.ERDmaxPre) >= stdERD))= nan;
    
    DEV.ERDmax(2,1)= nanmean(DEVw.lowbeta.ERDmaxPre);
    DEV.ERDlat(2,1)= nanmean(DEVw.lowbeta.ERDLatPre);
    
    stdERS= std(DEVw.lowbeta.ERSmax);
    DEVw.lowbeta.ERSmax(find(abs(DEVw.lowbeta.ERSmax) >= stdERS))= nan;
    DEVw.lowbeta.ERSLat(find(abs(DEVw.lowbeta.ERSmax) >= stdERS))= nan;
    
    DEV.ERSmax(2,1)= nanmean(DEVw.lowbeta.ERSmax);
    DEV.ERSlat(2,1)= nanmean(DEVw.lowbeta.ERSLat);
    
    stdERD= std(DEVw.lowbeta.ERDmaxPost);
    DEVw.lowbeta.ERDmaxPost(find(abs(DEVw.lowbeta.ERDmaxPost) >= stdERD))= nan;
    DEVw.lowbeta.ERDLatPost(find(abs(DEVw.lowbeta.ERDmaxPost) >= stdERD))= nan;
    
    DEV.ERDonsetPost(2,1)= nanmean(DEVw.lowbeta.ERDonsetPost);
    DEV.ERDmaxPost(2,1)= nanmean(DEVw.lowbeta.ERDmaxPost);
    DEV.ERDlatPost(2,1)= nanmean(DEVw.lowbeta.ERDLatPost);
    
    DEV= struct2table(DEV)
    
    %% Save
    
    if Saveit
        save(saveName, 'TStats', 'STDs', 'STDw', 'DEVs', 'DEVw', 'STD', 'DEV');
        writetable(STD, ExcelName, 'Sheet', 'STD');
        writetable(DEV, ExcelName, 'Sheet', 'DEV');
    end
    
else
    
    load(saveName)
end

STD
DEV

