%% plot_overall.m — regenerated Fig 3 from overall_performance.mat
% Reads: overall_performance.mat (PDR, CRIT, LAT, EN, FAIR, schemes, SEEDS)
% Uses DSEL if present; falls back to end-to-end latency only if absent.
clear; clc;

if ~exist('overall_performance.mat','file')
    error('overall_performance.mat not found. Run run_overall first.');
end
load('overall_performance.mat');

labels = {'Direct','Nearest','Max-CSI','Energy','Proposed'};
nS = size(PDR, 1);
xb = 1:nS;

nR = size(PDR, 2);
if exist('tinv','file') == 2
    tcrit = tinv(0.975, nR-1);
else
    tcrit = 2.262;
end
ci = @(v) tcrit * std(v) / sqrt(numel(v));

mPDR  = mean(PDR, 2);  cPDR  = arrayfun(@(s) ci(PDR(s,:)),  1:nS)';
mCRIT = mean(CRIT,2);  cCRIT = arrayfun(@(s) ci(CRIT(s,:)), 1:nS)';
mLAT  = mean(LAT, 2);  cLAT  = arrayfun(@(s) ci(LAT(s,:)),  1:nS)';
mEN   = mean(EN,  2);  cEN   = arrayfun(@(s) ci(EN(s,:)),   1:nS)';
mFAIR = mean(FAIR,2);  cFAIR = arrayfun(@(s) ci(FAIR(s,:)), 1:nS)';

has_dsel = exist('DSEL','var') && ~isempty(DSEL);
if has_dsel
    mDSEL = mean(DSEL, 2);
    cDSEL = arrayfun(@(s) ci(DSEL(s,:)), 1:nS)';
end

% Wider figure so all 5 tick labels fit without overlapping
fig = figure('Units','centimeters','Position',[1 1 20 13.5],'Color','w');

% (a) Reliability — PDR on left, Crit PDR on right
subplot(2,2,1);
barw = 0.32; dx = barw/2;
bar(xb-dx, mPDR,  barw, 'FaceColor',[0.55 0.72 0.92]); hold on;
bar(xb+dx, mCRIT, barw, 'FaceColor',[0.20 0.36 0.65]);
errorbar(xb-dx, mPDR,  cPDR,  'k.','HandleVisibility','off');
errorbar(xb+dx, mCRIT, cCRIT, 'k.','HandleVisibility','off');
set(gca,'XTick',xb,'XTickLabel',labels, ...
    'XTickLabelRotation',30,'FontSize',7,'XLim',[0.5 nS+0.5]);
ylabel('Percentage (%)');
legend({'PDR','Crit PDR'},'Location','northoutside','Orientation','horizontal', ...
    'FontSize',7,'Box','off');
title('(a) Reliability','FontSize',9); ylim([0 105]); grid on; box on;

% (b) Latency
subplot(2,2,2);
if has_dsel
    barw = 0.32; dx = barw/2;
    bar(xb-dx, mLAT,  barw, 'FaceColor',[0.55 0.72 0.92]); hold on;
    bar(xb+dx, mDSEL, barw, 'FaceColor',[0.20 0.36 0.65]);
    errorbar(xb-dx, mLAT,  cLAT,  'k.','HandleVisibility','off');
    errorbar(xb+dx, mDSEL, cDSEL, 'k.','HandleVisibility','off');
    legend({'E2E latency','D_{sel}'},'Location','northoutside', ...
        'Orientation','horizontal','FontSize',7,'Box','off');
    ylabel('Latency (ms)');
else
    bar(xb, mLAT, 0.5, 'FaceColor',[0.55 0.72 0.92]); hold on;
    errorbar(xb, mLAT, cLAT, 'k.','HandleVisibility','off');
    ylabel('End-to-end latency (ms)');
end
set(gca,'XTick',xb,'XTickLabel',labels, ...
    'XTickLabelRotation',30,'FontSize',7,'XLim',[0.5 nS+0.5]);
title('(b) Latency','FontSize',9); grid on; box on;

% (c) Energy
subplot(2,2,3);
bar(xb, mEN, 0.5, 'FaceColor',[0.60 0.40 0.72]); hold on;
errorbar(xb, mEN, cEN, 'k.','HandleVisibility','off');
set(gca,'XTick',xb,'XTickLabel',labels, ...
    'XTickLabelRotation',30,'FontSize',7,'XLim',[0.5 nS+0.5]);
ylabel('Energy per delivered packet (mJ/pkt)');
title('(c) Sensor-side energy','FontSize',9); grid on; box on;

% (d) Fairness
subplot(2,2,4);
mF = mFAIR; mF(1) = NaN;
bar(xb, mF, 0.5, 'FaceColor',[0.45 0.45 0.45]); hold on;
errorbar(xb(2:end), mF(2:end), cFAIR(2:end), 'k.','HandleVisibility','off');
set(gca,'XTick',xb,'XTickLabel',labels, ...
    'XTickLabelRotation',30,'FontSize',7,'XLim',[0.5 nS+0.5]);
ylabel('Jain''s fairness index');
title('(d) Fairness','FontSize',9); ylim([0 1.05]); grid on; box on;
text(1, 0.05, 'N/A','HorizontalAlignment','center','FontSize',7);

saveas(fig, 'Fig3_overall_v2.pdf');
saveas(fig, 'Fig3_overall_v2.png');
fprintf('Saved Fig3_overall_v2.pdf / .png\n');