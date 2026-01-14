%% AddLines_AC

% Add lines

plot1=gcf; plot1= plot1.CurrentAxes;

Minvals= [];
Maxvals= [];
Minvals= min(plot1.YLim);
Maxvals= max(plot1.YLim);

ylimit = [min(Minvals) max(Maxvals)];
% ylimit = [min(Minvals)+0.01*min(Minvals) max(Maxvals)+0.01*max(Maxvals)];
ylim(ylimit);

hline = refline([0,0]);
hline.Color = 'k';
line([0,0], ylimit, 'color','black','LineStyle','--');
line([0.3,0.3], ylimit, 'color','black','LineStyle','--');