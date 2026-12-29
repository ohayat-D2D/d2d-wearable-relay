%% plot_tcache_sweep_v2.m — regenerated tcache figure
% Reads: sweep_tcache.mat (PDR, LAT, DSEL [5x10], TCACHE_VAL [1x5])
clear; clc;

if ~exist('sweep_tcache.mat','file')
    error('sweep_tcache.mat not found. Run sweep_tcache first.');
end
S = load('sweep_tcache.mat');

if isfield(S, 'TCACHE_VAL')
    tcache_vals = S.TCACHE_VAL;
else
    tcache_vals = [1 2 5 10 20];
end
PDR  = S.PDR;
LAT  = S.LAT;
DSEL = S.DSEL;

nR = size(PDR, 2);
if exist('tinv','file') == 2
    tcrit = tinv(0.975, nR-1);
else
    tcrit = 2.262;
end
ci = @(v) tcrit * std(v) / sqrt(numel(v));

mPDR  = mean(PDR,  2);
cPDR  = arrayfun(@(i) ci(PDR(i,:)),  1:numel(tcache_vals))';
mDSEL = mean(DSEL, 2);
cDSEL = arrayfun(@(i) ci(DSEL(i,:)), 1:numel(tcache_vals))';

fig = figure('Units','centimeters','Position',[1 1 17 6.5],'Color','w');

% (a) PDR — categorical bar chart (5s highlighted as optimum)
subplot(1,2,1);
xb = 1:numel(tcache_vals);
bars = bar(xb, mPDR, 0.55, 'FaceColor', [0.55 0.72 0.92]);
hold on;
errorbar(xb, mPDR, cPDR, 'k.', 'HandleVisibility','off');
bars.FaceColor = 'flat';
bars.CData(3, :) = [0.20 0.36 0.65];   % 5s row highlighted
set(gca, 'XTick', xb, 'XTickLabel', {'1','2','5','10','20'});
xlabel('T_{cache} (s)');
ylabel('PDR (%)');
ylim([92.5 94.5]);
grid on; box on;
title('(a) PDR vs T_{cache}', 'FontSize', 9);
text(3, mPDR(3)+0.15, sprintf('%.2f%%', mPDR(3)), ...
    'HorizontalAlignment','center', 'FontSize', 7);

% (b) D_sel — errorbar on log-x (errorbar handles color natively)
subplot(1,2,2);
errorbar(tcache_vals, mDSEL, cDSEL, 'o-', 'LineWidth', 1.4, ...
    'Color', [0.20 0.36 0.65], ...
    'MarkerFaceColor', [0.20 0.36 0.65], 'MarkerSize', 6);
set(gca, 'XScale', 'log', 'XTick', tcache_vals, ...
    'XTickLabel', {'1','2','5','10','20'});
xlabel('T_{cache} (s)');
ylabel('D_{sel} (ms)');
grid on; box on;
title('(b) Discovery-to-selection latency', 'FontSize', 9);

saveas(fig, 'Fig_tcache_v2.pdf');
saveas(fig, 'Fig_tcache_v2.png');
fprintf('Saved Fig_tcache_v2.pdf / .png\n');

% Numeric summary
fprintf('\n T_cache | PDR    CI     | D_sel  CI\n');
fprintf('--------------------------------------\n');
for i = 1:numel(tcache_vals)
    fprintf(' %5.1f   | %5.2f  %4.2f   | %5.2f  %4.2f\n', ...
        tcache_vals(i), mPDR(i), cPDR(i), mDSEL(i), cDSEL(i));
end