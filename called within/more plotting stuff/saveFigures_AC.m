
function saveFigures_AC(outdir)

if ~exist(fullfile(outdir, 'MATfigures'))
    mkdir(outdir)
    mkdir(fullfile(outdir, 'MATfigures'))
end

Nfigs = get(gcf, 'number');
for figsN = 1:Nfigs
    
    figX = figure(figsN); Num = figX.Number; Name = figX.Name;
    try
        exportgraphics(figX, fullfile(outdir, sprintf('Fig%d %s.tiff', Num, Name)), 'Resolution',300)
    catch
        saveas(figX, fullfile(outdir, sprintf('Fig%d %s', Num, Name)), 'tiff')
    end
    saveas(figX, fullfile(outdir, 'MATfigures', sprintf('Fig%d %s', Num, Name)), 'fig')
end