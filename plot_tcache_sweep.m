%% plot_tcache_sweep.m — Fig. X (T_cache sensitivity)
clear; close all;
load('sweep_tcache.mat');   % PDR, LAT, DSEL, tcache_vals

pdr_mean = mean(PDR, 2, 'omitnan');
lat_mean = mean(LAT, 2, 'omitnan');
dsel_mean = mean(DSEL, 2, 'omitnan');

pdr_ci  = arrayfun(@(v) tci(PDR(v,:)),  1:numel(tcache_vals))';
lat_ci  = arrayfun(@(v) tci(LAT(v,:)),  1:numel(tcache_vals))';
dsel_ci = arrayfun(@(v) tci(DSEL(v,:)), 1:numel(tcache_vals))';

fs = 9; lw = 1.4;
f = figure('Units','centimeters','Position',[2 2 18 7]);

subplot(1,2,1); hold on; box on; grid on;
yyaxis left
errorbar(tcache_vals, pdr_mean, pdr_ci, '-o', 'LineWidth', lw, ...
    'MarkerFaceColor', [0.10 0.55 0.20], 'Color', [0.10 0.55 0.20], 'CapSize', 4);
ylabel('PDR (%)');
yyaxis right
errorbar(tcache_vals, dsel_mean, dsel_ci, '-s', 'LineWidth', lw, ...
    'MarkerFaceColor', [0.55 0.15 0.15], 'Color', [0.55 0.15 0.15], 'CapSize', 4);
ylabel('D_{sel} (ms)');
xlabel('T_{cache} (s)');
set(gca, 'FontSize', fs, 'XTick', tcache_vals);
title('(a) PDR and discovery-to-selection latency', 'FontSize', fs);

subplot(1,2,2); hold on; box on; grid on;
errorbar(tcache_vals, lat_mean, lat_ci, '-^', 'LineWidth', lw, ...
    'MarkerFaceColor', [0.15 0.35 0.65], 'Color', [0.15 0.35 0.65], 'CapSize', 4);
xlabel('T_{cache} (s)');
ylabel('End-to-end latency (ms)');
set(gca, 'FontSize', fs, 'XTick', tcache_vals);
title('(b) End-to-end latency', 'FontSize', fs);

set(f, 'PaperPositionMode', 'auto');
print(f, 'Fig_tcache_sweep', '-dpdf', '-r300');
print(f, 'Fig_tcache_sweep', '-dpng', '-r300');
fprintf('Wrote Fig_tcache_sweep.pdf and Fig_tcache_sweep.png\n');

function ci = tci(x)
    x = x(~isnan(x));
    if numel(x) < 2, ci = 0; return; end
    if exist('tinv','file'), t = tinv(0.975, numel(x)-1);
    else, t = 1.96; end
    ci = t * std(x) / sqrt(numel(x));
end