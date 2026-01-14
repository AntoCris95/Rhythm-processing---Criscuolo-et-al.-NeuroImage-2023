

function violinplot_ERP_Binary(DATA, SubName, ERPLabel)

Colors = {'b', 'c', 'g', 'm'};
Positions = {'8th', '9th', '10th', '11th'};

L1 = length(DATA{1}.(SubName).(ERPLabel));
L2 = length(DATA{2}.(SubName).(ERPLabel));
L3 = length(DATA{3}.(SubName).(ERPLabel));
L4 = length(DATA{4}.(SubName).(ERPLabel));

maxN = max([L1,L2,L3,L4]);

for dd = 1:4 
    DATA{dd}.(SubName).(ERPLabel)(end+1:maxN) = nan;
    if isrow(DATA{dd}.(SubName).(ERPLabel))
        DATA{dd}.(SubName).(ERPLabel) = DATA{dd}.(SubName).(ERPLabel)';
    end
end

distributionPlot([DATA{1}.(SubName).(ERPLabel), DATA{2}.(SubName).(ERPLabel), DATA{3}.(SubName).(ERPLabel), DATA{4}.(SubName).(ERPLabel)], 'color', Colors);

% Legend

% h = gca; h = h.Children(13); % first event
% h2 = gca; h2 = h2.Children(9); % second event
% h3 = gca; h3 = h3.Children(5); % second event
% h4 = gca; h4 = h4.Children(1); % second event
% 
% leg = legend([h, h2, h3, h4],Positions);
leg = legend(Positions);
leg.AutoUpdate = 'off';
leg.Box = 'off';

