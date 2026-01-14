

load('E:\DATA\Humans - Beatit\DATAproc\Entrainment\Phase Stats StimFreq.mat')
load('E:\DATA\Humans - Beatit\DATAproc\Entrainment\GroupData StimFreq.mat')

%%

figure; fullScreenFig

for tr = 1:20
    subplot(4,5,tr);
    polarhistogram(ANGLES1(1,tr,abs(ANGLES1(1,tr,:)) >0), 10, 'facecolor', 'b'); hold on
    polarhistogram(ANGLES2(1,tr,abs(ANGLES2(1,tr,:)) >0), 10, 'facecolor', 'r');
end

%% 

figure;  set(gcf, 'color', 'white')
histogram(nanmean(MVLavg), 7, 'facecolor','b'); hold on
histogram(nanmean(MVLavgPost), 7, 'facecolor','r'); box off
title('MVL')
legend('pre-DEV', 'postDEV'); legend boxoff
set(gca, 'fontsize', 12, 'fontweight', 'bold')

%%

for ss = 1:size(ANGLES1,1)
    for tr = 1:size(ANGLES1,2)
        
        angles1 = squeeze(ANGLES1(ss,tr,:)); angles1 = angles1(abs(angles1) > 0);
        angles2 = squeeze(ANGLES2(ss,tr,:)); angles2 = angles2(abs(angles2) > 0);
        
        L1 = length(angles1); L2 = length(angles2);
        if L1 > L2
            angles1 = angles1(1:L2);
        elseif L2 > L1
            angles2 = angles2(1:L1);
        end
        
        [pval, table] = circ_wwtest(angles1, angles2);
        
        % Store into a cell struct
        TrlStats{ss}.pval(tr) = pval;
        TrlStats{ss}.F(tr) = table{2,5};
        
    end
    
    TrlStats{ss}.percent = round((sum(TrlStats{ss}.pval <.05) / length(TrlStats{ss}.pval)) *100,2);
    Percent(ss,1) = TrlStats{ss}.percent;
end

