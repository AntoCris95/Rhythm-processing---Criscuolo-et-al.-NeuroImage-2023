

% load('\\fdpmw2527.wired.unimaas.local\ACriscuolo\DATA\Humans - Beatit\DATAproc\ERP\meancorr\Results\old_DEV_Beat.mat')
fig2save = fullfile('C:\Users\anton\OneDrive\Work\UM\BAND\Writing\Subjective Rhythmization\Humans - BeatIt\New Figures', 'ERP DEV S-w');


data2use = TwoBinaryData;

Time = linspace(-.1, .35, length(data2use.ERP));

figure; set(gcf, 'Position', [10 398.5000 1479 323], 'color', 'white');

subplot(1,4,1:2); hold on
plot(Time, squeeze(nanmean(nanmean(data2use.ERP(:,[1,3],:)))), 'linewidth', 2);
plot(Time, squeeze(nanmean(nanmean(data2use.ERP(:,[2,4],:)))), 'linewidth', 2)
AdjAxes_AC; legend({'Even', 'Odd'}); legend boxoff

% Extract ERP peaks

timeOI = [.15 .18];
timeInd = Time >= timeOI(1) & Time <= timeOI(2);

[m1,lat1] = max(data2use.ERP(:,[1,3], timeInd),[],3); 
[m2,lat2] = max(data2use.ERP(:,[2,4], timeInd),[],3); 

subplot(1,4,3)
distributionPlot([m1(:), m2(:)], 'color', {'b', 'r'})
AdjAxes_AC; a = gca; title('Peak')

% Stats w permutation tests
permutations = 1000;
[p, obsdiff, effectsize] = permutationTest(m1(:),m2(:), permutations);

a = gca;
if p < .001
    p2show = 'p < .001';
else
    p2show = sprintf('p = %s', num2str(round(p,3)));
end
text(a.XLim(2)*.5, a.YLim(2)*.7, p2show, 'fontsize', 12, 'fontweight', 'bold', 'color', 'k');


subplot(1,4,4)
distributionPlot([lat1(:), lat2(:)], 'color', {'b', 'r'})
AdjAxes_AC; a = gca; title('Peak lat')

% Stats w permutation tests
permutations = 1000;
[p, obsdiff, effectsize] = permutationTest(lat1(:),lat2(:), permutations);

a = gca;
if p < .001
    p2show = 'p < .001';
else
    p2show = sprintf('p = %s', num2str(round(p,3)));
end
text(a.XLim(2)*.5, a.YLim(2)*.7, p2show, 'fontsize', 12, 'fontweight', 'bold', 'color', 'k');


saveFigures_AC(fig2save)

