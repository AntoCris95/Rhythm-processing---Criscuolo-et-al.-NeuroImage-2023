
function MockBinarySeq

Pos = 1:8;
NSeq = 192;
Max = 30;
Add = 10;

data1 = randi(Max,[NSeq,length(Pos)]); 
data1(:,1:2:end) = data1(:,1:2:end) + Add;
data1(:,2:2:end) = data1(:,2:2:end) - Add;

data2 = randi(Max,[NSeq,length(Pos)]); 
data2(:,1:2:end) = data2(:,1:2:end) - Add;
data2(:,2:2:end) = data2(:,2:2:end) + Add;

figure; 
plot(Pos, data1, 'b', 'LineWidth', 1); hold on
plot(Pos, data2, 'c', 'LineWidth', 1);

set(gcf, 'color', 'white')
set(gca, 'fontsize', 14, 'FontWeight', 'bold')
box off; a = gca; a.YAxis.Color = [1 1 1]; 