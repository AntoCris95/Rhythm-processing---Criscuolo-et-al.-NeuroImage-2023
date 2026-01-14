

function violinplot_ERPsw_Binary(DATA, SubName, ERPLabel)

Colors = {'b', 'm'};


EVENpos = [DATA{1}.(SubName).(ERPLabel); DATA{3}.(SubName).(ERPLabel)];
ODDpos = [DATA{2}.(SubName).(ERPLabel); DATA{4}.(SubName).(ERPLabel)];

% Adjust length
L1 = length(EVENpos);
L2 = length(ODDpos);

maxN = max([L1,L2]);

EVENpos(end+1:maxN) = nan;
ODDpos(end+1:maxN) = nan;

distributionPlot([EVENpos, ODDpos], 'color', Colors);
hold on;

% Legend

leg = legend({'Even', 'Odd'});

leg.AutoUpdate = 'off';
leg.Box = 'off';

% Statistical testing

alpha = .05; %alpha/nperm
permutations = 1000;

[H,P,CI,STATS] = ttest(EVENpos, ODDpos);

% Plot stats

if P < alpha
    
    ylimit = get(gca, 'ylim');
    
    Stars = nan([1,2]);
    Stars(1) = ylimit(2)*0.9;
    plot(Stars, '*k');
    legend({'Even', 'Odd', 'pAdj <.05'});
end
