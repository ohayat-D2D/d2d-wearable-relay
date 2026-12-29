%% plot_deadline_sweep_v2.m — regenerated Fig 12 (both panels)
% Reads: sweep_deadline_all.mat (nominal), sweep_deadline_stress.mat (5x)
clear; clc;

if ~exist('sweep_deadline_all.mat','file'), error('sweep_deadline_all.mat missing'); end
if ~exist('sweep_deadline_stress.mat','file'), error('sweep_deadline_stress.mat missing'); end

N = load('sweep_deadline_all.mat');     % nominal
S = load('sweep_deadline_stress.mat');  % 5x

schemes = {'direct','nearest','max_csi','energy','proposed'};
labels  = {'Direct','Nearest','Max-CSI','Energy','Proposed'};
DEAD    = S.DEADLINES;                  % [30 50 100 200]

% Means across runs; COMPL dims = [5 x 4 x n_runs]
mN = mean(N.COMPL, 3);   % [5 x 4]
mS = mean(S.COMPL, 3);   % [5 x 4]

% 95% CI half-widths
ciN = arrayfun(@(sc,dd) ci95(squeeze(N.COMPL(sc,dd,:))), ...
    repmat((1:5)', 1, 4), repmat(1:4, 5, 1));
ciS = arrayfun(@(sc,dd) ci95(squeeze(S.COMPL(sc,dd,:))), ...
    repmat((1:5)', 1, 4), repmat(1:4, 5, 1));

colors = [0.55 0.72 0.92;   % Direct
          0.80 0.80 0.80;   % Nearest
          0.20 0.36 0.65;   % Max-CSI
          0.45 0.55 0.35;   % Energy
          0.72 0.55 0.35];  % Proposed
markers = {'o-','s-','d-','^-','v-'};

fig = figure('Units','centimeters','Position',[1 1 17 7],'Color','w');

for p = 1:2
    subplot(1,2,p);
    if p == 1, M = mN; C = ciN; ttl = '(a) Nominal load'; else, M = mS; C = ciS; ttl = '(b) 5\times load'; end
    hold on;
    for sc = 1:5
        errorbar(DEAD, M(sc,:), C(sc,:), markers{sc}, ...
            'Color', colors(sc,:), 'LineWidth', 1.3, ...
            'MarkerFaceColor', colors(sc,:), 'MarkerSize', 5);
    end
    hold off;
    set(gca, 'XTick', DEAD);
    xlabel('Deadline D_{max} (ms)');
    ylabel('Critical-packet compliance (%)');
    title(ttl, 'FontSize', 9);
    ylim([0 105]);
    grid on; box on;
    if p == 1
        legend(labels, 'Location','southeast','FontSize',7,'Box','off');
    end
end

saveas(fig, 'Fig12_deadline_v2.pdf');
saveas(fig, 'Fig12_deadline_v2.png');
fprintf('Saved Fig12_deadline_v2.pdf / .png\n');

function c = ci95(x)
n = numel(x);
if n < 2, c = 0; return; end
if exist('tinv','file') == 2
    t = tinv(0.975, n-1);
else
    t = 2.262;
end
c = t * std(x) / sqrt(n);
end