%% plot_fairness.m — regenerated Fig 9 (Jain's fairness index)
clear; clc;

if ~exist('overall_performance.mat','file'), error('Run run_overall first.'); end
load('overall_performance.mat');

labels = {'Direct','Nearest','Max-CSI','Energy','Proposed'};
nS = numel(schemes);
xb = 1:nS;

nR = size(FAIR, 2);
if exist('tinv','file') == 2, tcrit = tinv(0.975, nR-1); else, tcrit = 2.262; end
ci = @(v) tcrit * std(v) / sqrt(numel(v));
mF = mean(FAIR, 2);
cF = arrayfun(@(s) ci(FAIR(s,:)), 1:nS)';

mF(1) = NaN;   % Direct: no relays -> fairness N/A

fig = figure('Units','centimeters','Position',[1 1 9 6],'Color','w');
bar(xb, mF, 0.55, 'FaceColor',[0.45 0.45 0.45]); hold on;
errorbar(xb(2:end), mF(2:end), cF(2:end), 'k.','HandleVisibility','off');
set(gca,'XTick',xb,'XTickLabel',labels,'XTickLabelRotation',15);
ylabel('Jain''s fairness index');
ylim([0 1.05]); grid on; box on;
text(1, 0.05, 'N/A','HorizontalAlignment','center','FontSize',7);

saveas(fig, 'Fig9_fairness_v2.pdf');
saveas(fig, 'Fig9_fairness_v2.png');
fprintf('Saved Fig9_fairness_v2.pdf / .png\n');