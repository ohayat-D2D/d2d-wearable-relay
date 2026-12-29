%% plot_load_sweep.m
% Two-panel figure: (a) PDR vs load, (b) latency vs load.
% Reads sweep_load.mat produced by sweep_load.m.
% Writes Fig_load_sweep.pdf and Fig_load_sweep.png (300 dpi).

clear; close all;
load('sweep_load.mat');   % R, scales, schemes, rng_seeds

%% ---- scheme ordering: direct first, then relay, proposed last ----
order   = [1 2 3 4 5];   % direct, nearest, max_csi, energy, proposed
schemes = schemes(order);
R.pdr   = R.pdr(order,:,:);
R.lat   = R.lat(order,:,:);

%% ---- style (matches figures_section_IV.m) ----
mk  = {'o','s','^','d','p'};
ls  = {'-','--','-.',':','-'};
clr = [0.00 0.00 0.00;   % direct       black
       0.30 0.30 0.30;   % nearest      dark gray
       0.55 0.15 0.15;   % max_csi      dark red
       0.15 0.35 0.65;   % energy       blue
       0.10 0.55 0.20];  % proposed     green
lw  = 1.4;
fs  = 9;
nS  = numel(schemes);
nSc = numel(scales);

%% ---- means and 95% CI (over runs) ----
pdr_mean = zeros(nS, nSc);  pdr_ci = zeros(nS, nSc);
lat_mean = zeros(nS, nSc);  lat_ci = zeros(nS, nSc);
for s = 1:nS
    for j = 1:nSc
        p = squeeze(R.pdr(s,j,:));
        l = squeeze(R.lat(s,j,:));
        pdr_mean(s,j) = mean(p, 'omitnan');
        lat_mean(s,j) = mean(l, 'omitnan');
        pdr_ci(s,j)   = tci(p);
        lat_ci(s,j)   = tci(l);
    end
end

%% ---- display names ----
displayNames = {'Direct','Nearest-Relay','Max-CSI','Energy-Aware','Proposed'};

%% ---- Figure: 2 panels side by side ----
f = figure('Units','centimeters','Position',[2 2 20 8]);

% (a) PDR vs load
subplot(1,2,1); hold on; box on; grid on;
for s = 1:nS
    errorbar(scales, pdr_mean(s,:), pdr_ci(s,:), ls{s}, ...
        'Color', clr(s,:), 'Marker', mk{s}, 'LineWidth', lw, ...
        'MarkerFaceColor', clr(s,:), 'MarkerSize', 6, 'CapSize', 4);
end
xlabel('Traffic scale (× nominal load)');
ylabel('PDR (%)');
xlim([0.3 5.2]); ylim([80 100]);
set(gca, 'FontSize', fs, 'XTick', scales);
legend(displayNames, 'Location', 'northeast', 'FontSize', fs-1);
title('(a) Packet delivery ratio', 'FontSize', fs);

% (b) Latency vs load
subplot(1,2,2); hold on; box on; grid on;
for s = 1:nS
    errorbar(scales, lat_mean(s,:), lat_ci(s,:), ls{s}, ...
        'Color', clr(s,:), 'Marker', mk{s}, 'LineWidth', lw, ...
        'MarkerFaceColor', clr(s,:), 'MarkerSize', 6, 'CapSize', 4);
end
xlabel('Traffic scale (× nominal load)');
ylabel('End-to-end latency (ms)');
xlim([0.3 5.2]);
set(gca, 'FontSize', fs, 'XTick', scales, 'YScale', 'linear');
legend(displayNames, 'Location', 'northwest', 'FontSize', fs-1);
title('(b) End-to-end latency', 'FontSize', fs);

%% ---- export ----
set(f, 'PaperPositionMode', 'auto');
print(f, 'Fig_load_sweep', '-dpdf', '-r300');
print(f, 'Fig_load_sweep', '-dpng', '-r300');
fprintf('Wrote Fig_load_sweep.pdf and Fig_load_sweep.png\n');

%% ---- helper: 95% CI ----
function ci = tci(x)
    x = x(~isnan(x));
    if numel(x) < 2, ci = 0; return; end
    if exist('tinv', 'file')
        t = tinv(0.975, numel(x)-1);
    else
        t = 1.96;   % fallback for older MATLAB
    end
    ci = t * std(x) / sqrt(numel(x));
end