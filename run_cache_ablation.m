%% run_cache_ablation.m — adds -Cache variant to the LOCO ablation
clear; clc;
N_RUNS = 10; T_SIM = 100; T_WARM = 10;
SEEDS = 1:N_RUNS;

base = struct('w_gamma',0.30,'w_E',0.25,'w_rho',0.15,'w_D',0.15, ...
              'alpha',0.10,'beta',0.15,'chi',0.10,'delta',0.05, ...
              'use_priority',true,'scheme','proposed','traffic_scale',5.0);

PDR  = zeros(1, N_RUNS);
CRIT = zeros(1, N_RUNS);
LAT  = zeros(1, N_RUNS);
EN   = zeros(1, N_RUNS);
FAIR = zeros(1, N_RUNS);

fprintf('Running -Cache variant (T_cache = 0, discovery every packet)\n');
for r = 1:N_RUNS
    cfg = base; cfg.seed = SEEDS(r);
    m = run_simulation(cfg, 'T_sim_s', T_SIM, 'T_warm_s', T_WARM, ...
        'T_cache_s', 0, 'T_critical_s', 0);
    PDR(r)  = m.pdr;
    CRIT(r) = m.crit_pdr;
    LAT(r)  = m.latency;
    EN(r)   = m.energy;
    FAIR(r) = m.fairness;
    fprintf('  Run %d: PDR=%.2f, Crit=%.2f, Lat=%.2f\n', r, ...
        m.pdr, m.crit_pdr, m.latency);
end

fprintf('\n-Cache variant means (n=%d):\n', N_RUNS);
fprintf('  PDR=%.2f  CritPDR=%.2f  Lat=%.2f  En=%.3f  Fair=%.4f\n', ...
    mean(PDR), mean(CRIT), mean(LAT), mean(EN), mean(FAIR));

save('ablation_cache.mat', 'PDR', 'CRIT', 'LAT', 'EN', 'FAIR');