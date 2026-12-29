%% run_latency_percentiles.m
% Percentile statistics for critical-packet latency (p50/p90/p95/p99/max)
% at nominal and 5x load. Runs the proposed and direct schemes (the two
% compared in the paper's critical-latency claims). 10 runs per config.
clear; clc;

N_RUNS = 10; T_SIM = 100; T_WARM = 10;
SEEDS = 1:N_RUNS;
schemes = {'direct','proposed'};      % add 'nearest','max_csi','energy' for full 5-scheme version
scales = [1.0, 5.0];
pcts = [50 90 95 99 100];

base = struct('w_gamma',0.30,'w_E',0.25,'w_rho',0.15,'w_D',0.15, ...
              'alpha',0.10,'beta',0.15,'chi',0.10,'delta',0.05, ...
              'use_priority',true);

% Per-run percentile matrix: [nScales x nSchemes x N_RUNS x nPcts]
perc  = NaN(numel(scales), numel(schemes), N_RUNS, numel(pcts));
meanL = NaN(numel(scales), numel(schemes), N_RUNS);
nCrit = NaN(numel(scales), numel(schemes), N_RUNS);
pooled = cell(numel(scales), numel(schemes));

t0 = tic;
for si = 1:numel(scales)
    for sc = 1:numel(schemes)
        for r = 1:N_RUNS
            cfg = base; cfg.seed = SEEDS(r); cfg.scheme = schemes{sc};
            cfg.traffic_scale = scales(si);
            m = run_simulation(cfg, 'T_sim_s', T_SIM, 'T_warm_s', T_WARM);
            if isfield(m, 'lat_crit') && ~isempty(m.lat_crit)
                L = m.lat_crit;
                perc(si, sc, r, :) = prctile(L, pcts);
                meanL(si, sc, r)    = mean(L);
                nCrit(si, sc, r)    = numel(L);
                pooled{si, sc}      = [pooled{si, sc}(:); L(:)];
            end
        end
        fprintf('Scale %.1fx  %-9s  p50=%.1f  p90=%.1f  p95=%.1f  p99=%.1f  max=%.1f  (n=%d)\n', ...
            scales(si), schemes{sc}, ...
            mean(perc(si,sc,:,1)), mean(perc(si,sc,:,2)), mean(perc(si,sc,:,3)), ...
            mean(perc(si,sc,:,4)), mean(perc(si,sc,:,5)), ...
            round(mean(nCrit(si,sc,:))));
    end
end

fprintf('\nPooled percentiles (all runs combined):\n');
for si = 1:numel(scales)
    for sc = 1:numel(schemes)
        if ~isempty(pooled{si, sc})
            P = prctile(pooled{si, sc}, pcts);
            fprintf('  %.1fx %-9s  p50=%.1f  p90=%.1f  p95=%.1f  p99=%.1f  max=%.1f\n', ...
                scales(si), schemes{sc}, P(1), P(2), P(3), P(4), P(5));
        end
    end
end

fprintf('\nElapsed: %.1f min\n', toc(t0)/60);
save('latency_percentiles.mat', 'pcts','perc','meanL','nCrit','pooled', ...
     'schemes','scales','SEEDS');