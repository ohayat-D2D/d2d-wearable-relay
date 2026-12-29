%% plot_load_sweep_v2.m — regenerated Fig 6
clear; clc;
S = load('sweep_load.mat');
R = S.R; scales = S.scales; schemes = S.schemes;
labels = {'Direct','Nearest','Max-CSI','Energy','Proposed'};
nSc = numel(schemes); nS = numel(scales); nR = size(R.pdr, 3);

tcrit = 2.262;   % n=10 t-value for 95% CI
ci = @(v) tcrit * std(squeeze(v)) / sqrt(numel(squeeze(v)));

mPDR = zeros(nSc, nS); mCRIT = mPDR; mLAT = mPDR;
cPDR = mPDR; cLAT = mPDR;
for sc = 1:nSc
    for si = 1:nS
        mPDR(sc,si)  = mean(squeeze(R.pdr(sc,si,:)));
        mCRIT(sc,si) = mean(squeeze(R.crit(sc,si,:)));
        mLAT(sc,si)  = mean(squeeze(R.lat(sc,si,:)));
        cPDR(sc,si)  = ci(R.pdr(sc,si,:));
        cLAT(sc,si)  = ci(R.lat(sc,si,:));
    end
end

colors = [0.55 0.72 0.92; 0.80 0.80 0.80; 0.20 0.36 0.65; 0.45 0.55 0.35; 0.72 0.55 0.35];
markers = {'o-','s-','d-','^-','v-'};

fig = figure('Units','centimeters','Position',[1 1 17 7],'Color','w');
subplot(1,2,1); hold on;
for sc = 1:nSc
    errorbar(scales, mPDR(sc,:), cPDR(sc,:), markers{sc}, ...
        'Color', colors(sc,:), 'LineWidth',1.3, 'MarkerFaceColor', colors(sc,:), 'MarkerSize',5);
end
set(gca,'XTick',scales,'XTickLabel',{'0.5','1','2','3','5'});
xlabel('Offered load (\times nominal)'); ylabel('PDR (%)');
title('(a) PDR vs load','FontSize',9); ylim([50 100]); grid on; box on;
legend(labels,'Location','southwest','FontSize',7,'Box','off');

subplot(1,2,2); hold on;
for sc = 1:nSc
    errorbar(scales, mLAT(sc,:), cLAT(sc,:), markers{sc}, ...
        'Color', colors(sc,:), 'LineWidth',1.3, 'MarkerFaceColor', colors(sc,:), 'MarkerSize',5);
end
set(gca,'XTick',scales,'XTickLabel',{'0.5','1','2','3','5'});
xlabel('Offered load (\times nominal)'); ylabel('End-to-end latency (ms)');
title('(b) Latency vs load','FontSize',9); grid on; box on;

saveas(fig, 'Fig_load_sweep_v2.pdf');
saveas(fig, 'Fig_load_sweep_v2.png');
fprintf('Saved Fig_load_sweep_v2.pdf/.png\n');