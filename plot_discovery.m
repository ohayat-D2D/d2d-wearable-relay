%% plot_discovery.m — Fig 8
clear; clc;
S = load('discovery_metrics.mat');
labels = {'Nearest','Max-CSI','Energy','Proposed'};
nS = numel(S.schemes);
tcrit = 2.262;
ci = @(v) tcrit * std(v) / sqrt(numel(v));

mR = mean(S.disc_rate, 2);  cR = arrayfun(@(s) ci(S.disc_rate(s,:)), 1:nS)';
mO = mean(S.disc_over, 2);  cO = arrayfun(@(s) ci(S.disc_over(s,:)), 1:nS)';

fig = figure('Units','centimeters','Position',[1 1 17 6.5],'Color','w');

subplot(1,2,1);
b = bar(1:nS, mR, 0.55, 'FaceColor', [0.55 0.72 0.92]); hold on;
errorbar(1:nS, mR, cR, 'k.', 'HandleVisibility','off');
b.FaceColor = 'flat';
b.CData(4,:) = [0.20 0.36 0.65];   % Proposed highlighted
set(gca,'XTick',1:nS,'XTickLabel',labels,'XTickLabelRotation',15);
ylabel('Discovery event rate (%)'); title('(a) Discovery event rate','FontSize',9);
ylim([0 110]); grid on; box on;

subplot(1,2,2);
b = bar(1:nS, mO, 0.55, 'FaceColor', [0.55 0.72 0.92]); hold on;
errorbar(1:nS, mO, cO, 'k.', 'HandleVisibility','off');
b.FaceColor = 'flat';
b.CData(4,:) = [0.20 0.36 0.65];
set(gca,'XTick',1:nS,'XTickLabel',labels,'XTickLabelRotation',15);
ylabel('Discovery overhead (messages / delivered pkt)');
title('(b) Discovery overhead','FontSize',9);
grid on; box on;

saveas(fig,'Fig8_discovery_v2.pdf'); saveas(fig,'Fig8_discovery_v2.png');
fprintf('Saved Fig8_discovery_v2.pdf / .png\n');