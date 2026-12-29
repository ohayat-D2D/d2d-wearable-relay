%% sweep_tcache.m
% T_cache sensitivity sweep for the proposed scheme.
% Produces sweep_tcache.mat with PDR, LAT, DSEL per T_cache value.
%
% Runtime: ~25 min (5 T_cache values x 10 runs x ~30 s each)

clear; clc;

N_RUNS     = 10;
T_SIM      = 100;
T_WARM     = 10;
TCACHE_VAL = [1, 2, 5, 10, 20];
SEEDS      = 1:N_RUNS;

base = struct( ...
    'w_gamma', 0.30, 'w_E', 0.25, 'w_rho', 0.15, 'w_D', 0.15, ...
    'alpha',   0.10, 'beta', 0.15, 'chi', 0.10, 'delta', 0.05, ...
    'use_priority', true, ...
    'scheme',       'proposed', ...
    'traffic_scale', 1.0);

PDR  = zeros(numel(TCACHE_VAL), N_RUNS);
LAT  = PDR;
DSEL = PDR;

t0 = tic;
for v = 1:numel(TCACHE_VAL)
    fprintf('--- T_cache = %.1f s ---\n', TCACHE_VAL(v));
    for r = 1:N_RUNS
        cfg = base; cfg.seed = SEEDS(r);
        m = run_simulation(cfg, ...
            'T_sim_s',     T_SIM, ...
            'T_warm_s',    T_WARM, ...
            'T_cache_s',   TCACHE_VAL(v), ...
            'T_critical_s', max(0.5, TCACHE_VAL(v) / 5));
        PDR(v, r)  = m.pdr;
        LAT(v, r)  = m.latency;
        DSEL(v, r) = m.dsel;
        fprintf('  run %2d: PDR=%.2f  Lat=%.2f  Dsel=%.2f\n', ...
            r, m.pdr, m.latency, m.dsel);
    end
end
fprintf('\nTotal: %.1f min\n', toc(t0)/60);

save('sweep_tcache.mat', 'PDR', 'LAT', 'DSEL', 'TCACHE_VAL');

% Summary table (matches Table 15 in the manuscript)
fprintf('\n%-10s %8s %10s %10s\n', 'T_cache', 'PDR', 'Lat', 'D_sel');
for v = 1:numel(TCACHE_VAL)
    fprintf('%-10.1f %8.2f %10.2f %10.2f\n', ...
        TCACHE_VAL(v), mean(PDR(v,:)), mean(LAT(v,:)), mean(DSEL(v,:)));
end