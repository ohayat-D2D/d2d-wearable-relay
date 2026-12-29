%% plot_mobility.m — Fig 4
clear; clc;
S = load('mobility_results.mat');
labels = {'Direct','Nearest','Max-CSI','Energy','Proposed'};
nM = size(S.PDR, 1); nS = size(S.PDR, 2);
tcrit = 2.262;
ci = @(v) tcrit * std(squeeze(v)) / sqrt(numel(squeeze(v)));

mP = zeros(nS, nM); cP = mP;
for sc = 1:nS
    for m = 1:nM
        mP(sc,m) = mean(S.PDR(m,sc,:));
        cP(sc,m) = ci(S.PDR(m,sc,:));
    end
end

colors = [0.55 0.72 0.92; 0.80 0.80 0.80; 0.20 0.36 0.65; 0.45 0.55 0.35; 0.72 0.55 0.35];
markers = {'o-','s-','d-','^-','v-'};

fig = figure('Units','centimeters','Position',[1 1 12 7],'Color','w'); hold on;
for sc = 1:nS
    errorbar(1:nM, mP(sc,:), cP(sc,:), markers{sc}, ...
        'Color', colors(sc,:), 'LineWidth',1.3, 'MarkerFaceColor',colors(sc,:), 'MarkerSize',5);
end
set(gca,'XTick',1:nM,'XTickLabel',{'static','walking','hurried'});
xlabel('Patient mobility mode'); ylabel('PDR (%)');
title('PDR vs patient mobility','FontSize',9);
ylim([0 105]); grid on; box on;
legend(labels,'Location','southeast','FontSize',7,'Box','off');
saveas(fig,'Fig4_mobility_v2.pdf'); saveas(fig,'Fig4_mobility_v2.png');
fprintf('Saved Fig4_mobility_v2.pdf / .png\n');