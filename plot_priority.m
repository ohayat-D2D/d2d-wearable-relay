%% plot_priority.m — regenerated Fig 7
% (a) Critical-packet PDR at nominal load (from overall_performance.mat)
% (b) Fraction of critical packets delivered within 50 ms at 5x load
%     (from sweep_deadline_stress.mat)
clear; clc;

if ~exist('overall_performance.mat','file'), error('Run run_overall first.'); end
if ~exist('sweep_deadline_stress.mat','file'), error('Run sweep_deadline_stress first.'); end

O = load('overall_performance.mat');
labels = {'Direct','Nearest','Max-CSI','Energy','Proposed'};
nS = numel(O.schemes);
xb = 1:nS;

nR_nom = size(O.CRIT, 2);
if exist('tinv','file') == 2, t_nom = tinv(0.975, nR_nom-1); else, t_nom = 2.262; end
ci_nom = @(v) t_nom * std(v) / sqrt(numel(v));
mCRIT = mean(O.CRIT, 2); mCRIT = mCRIT(:);
cCRIT = arrayfun(@(s) ci_nom(O.CRIT(s,:)), 1:nS)'; cCRIT = cCRIT(:);

S = load('sweep_deadline_stress.mat');
idx50 = find(S.DEADLINES == 50, 1);
if isempty(idx50), idx50 = 2; end
compl50 = squeeze(S.COMPL(:, idx50, :));        % [5 x N], 2-D
if isvector(compl50), compl50 = compl50(:).'; end
nR_5x = size(compl50, 2);
if exist('tinv','file') == 2, t_5x = tinv(0.975, nR_5x-1); else, t_5x = 2.262; end
ci_5x = @(v) t_5x * std(v) / sqrt(numel(v));
mC50 = mean(compl50, 2); mC50 = mC50(:);
cC50 = arrayfun(@(s) ci_5x(compl50(s,:)), 1:nS)'; cC50 = cC50(:);

fig = figure('Units','centimeters','Position',[1 1 18 7],'Color','w');

subplot(1,2,1);
bar(xb, mCRIT, 0.5, 'FaceColor',[0.20 0.36 0.65]); hold on;
errorbar(xb, mCRIT, cCRIT, 'k.','HandleVisibility','off');
set(gca,'XTick',xb,'XTickLabel',labels, ...
    'XTickLabelRotation',30,'FontSize',7,'XLim',[0.5 nS+0.5]);
ylabel('Critical-packet PDR (%)');
title('(a) Nominal load','FontSize',9);
ylim([0 105]); grid on; box on;

subplot(1,2,2);
bar(xb, mC50, 0.5, 'FaceColor',[0.20 0.36 0.65]); hold on;
errorbar(xb, mC50, cC50, 'k.','HandleVisibility','off');
set(gca,'XTick',xb,'XTickLabel',labels, ...
    'XTickLabelRotation',30,'FontSize',7,'XLim',[0.5 nS+0.5]);
ylabel('Critical delivered within 50 ms (%)');
title('(b) 5\times load','FontSize',9);
ylim([0 80]); grid on; box on;

saveas(fig, 'Fig7_priority_v2.pdf');
saveas(fig, 'Fig7_priority_v2.png');
fprintf('Saved Fig7_priority_v2.pdf / .png\n');