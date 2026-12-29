%% plot_all.m
% Runs all plot scripts in sequence.
% Requires: sweep_load.mat, sweep_tcache.mat,
%           sweep_deadline_all.mat, sweep_deadline_stress.mat,
%           sweep_density.mat, sweep_weights.mat on the path,
%           and tci.m on the path.

fprintf('=== plot_all ===\n\n');

if isfile('sweep_load.mat')
    fprintf('[1/5] plot_load_sweep ...\n');
    plot_load_sweep;
else
    fprintf('[1/5] SKIP plot_load_sweep (sweep_load.mat not found)\n');
end

if isfile('sweep_tcache.mat')
    fprintf('[2/5] plot_tcache_sweep ...\n');
    if exist('plot_tcache_sweep','file')
        plot_tcache_sweep;
    else
        fprintf('       (plot_tcache_sweep.m not found, skipping)\n');
    end
else
    fprintf('[2/5] SKIP plot_tcache_sweep (sweep_tcache.mat not found)\n');
end

if isfile('sweep_deadline_all.mat') && isfile('sweep_deadline_stress.mat')
    fprintf('[3/5] plot_deadline_sweep ...\n');
    plot_deadline_sweep;
else
    fprintf('[3/5] SKIP plot_deadline_sweep (deadline .mat files not found)\n');
end

if isfile('sweep_density.mat') && exist('plot_density_sweep','file')
    fprintf('[4/5] plot_density_sweep ...\n');
    plot_density_sweep;
else
    fprintf('[4/5] SKIP plot_density_sweep (not found)\n');
end

if isfile('sweep_weights.mat') && exist('plot_weight_sweep','file')
    fprintf('[5/5] plot_weight_sweep ...\n');
    plot_weight_sweep;
else
    fprintf('[5/5] SKIP plot_weight_sweep (not found)\n');
end

fprintf('\n=== plot_all complete ===\n');
fprintf('Generated files:\n');
d = dir('Fig*.pdf');
for k = 1:numel(d)
    fprintf('  %s\n', d(k).name);
end