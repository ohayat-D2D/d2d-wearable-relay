%% plot_shadowing.m — Fig 5
clear; clc;
S = load('shadowing_results.mat');
labels = {'Direct','Nearest','Max-CSI','Energy','Proposed'};
nX = size(S.CRIT, 1); nS = size(S.CRIT, 2);
tcrit = 2.262;
ci = @(v) tcrit * std(squeeze(v)) / sqrt(numel(squeeze(v)));

mC = zeros(nS, nX); cC = mC;
for sc = 1:nS
    for x = 1:nX
        mC(sc,x) = mean(S.CRIT(x,sc,:));
        cC(sc,x) = ci(S.CRIT(x,sc,:));
    end
end

colors = [0.55 0.72 0.92; 0.80 0.80 0.80; 0.20 0.36 0.65; 0.45 0.55 0.35; 0.72 0.55 0.35];
markers = {'o-','s-','d-','^-','v-'};

fig = figure('Units','centimeters','Position',[1 1 12 7],'Color','w'); hold on;
for sc = 1:nS
    errorbar(1:nX, mC(sc,:), cC(sc,:), markers{sc}, ...
        'Color', colors(sc,:), 'LineWidth',1.3, 'MarkerFaceColor',colors(sc,:), 'MarkerSize',5);
end
set(gca,'XTick',1:nX,'XTickLabel',{'favorable','moderate','severe'});
xlabel('Body shadowing severity'); ylabel('Critical-packet PDR (%)');
title('Critical PDR vs body shadowing','FontSize',9);
ylim([0 105]); grid on; box on;
legend(labels,'Location','southwest','FontSize',7,'Box','off');
saveas(fig,'Fig5_shadowing_v2.pdf'); saveas(fig,'Fig5_shadowing_v2.png');
fprintf('Saved Fig5_shadowing_v2.pdf / .png\n');