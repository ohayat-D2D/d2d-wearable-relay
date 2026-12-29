%% sweep_weights.m ÿ ±50% on each of w_gamma, w_E, w_rho, w_D
clear; clc;
N_RUNS = 10; T_SIM = 100; T_WARM = 10;
SEEDS = 1:N_RUNS;
base = struct('w_gamma',0.30,'w_E',0.25,'w_rho',0.15,'w_D',0.15, ...
              'alpha',0.10,'beta',0.15,'chi',0.10,'delta',0.05, ...
              'use_priority',true,'scheme','proposed','traffic_scale',5.0);

configs = {
    'base',     0.30, 0.25, 0.15, 0.15
    'wg -50',   0.15, 0.25, 0.15, 0.15
    'wg +50',   0.45, 0.25, 0.15, 0.15
    'wE -50',   0.30, 0.125,0.15, 0.15
    'wE +50',   0.30, 0.375,0.15, 0.15
    'wr -50',   0.30, 0.25, 0.075,0.15
    'wr +50',   0.30, 0.25, 0.225,0.15
    'wD -50',   0.30, 0.25, 0.15, 0.075
    'wD +50',   0.30, 0.25, 0.15, 0.225
};

PDR  = zeros(size(configs,1), N_RUNS);
LAT  = PDR; EN = PDR; CRIT = PDR;

for c = 1:size(configs,1)
    fprintf('Config %d: %s\n', c, configs{c,1});
    for r = 1:N_RUNS
        cfg = base; cfg.seed = SEEDS(r);
        cfg.w_gamma = configs{c,2};
        cfg.w_E     = configs{c,3};
        cfg.w_rho   = configs{c,4};
        cfg.w_D     = configs{c,5};
        m = run_simulation(cfg, 'T_sim_s', T_SIM, 'T_warm_s', T_WARM);
        PDR(c,r) = m.pdr; LAT(c,r) = m.latency;
        EN(c,r)  = m.energy; CRIT(c,r) = m.crit_pdr;
    end
    fprintf('  PDR=%.2f, Lat=%.2f, Crit=%.2f\n', ...
        mean(PDR(c,:)), mean(LAT(c,:)), mean(CRIT(c,:)));
end
save('sweep_weights.mat','PDR','LAT','EN','CRIT','configs');

fprintf('\n%-10s %8s %10s %10s %8s\n','Config','PDR','Latency','CritPDR','Energy');
for c = 1:size(configs,1)
    fprintf('%-10s %8.2f %10.2f %10.2f %8.2f\n', configs{c,1}, ...
        mean(PDR(c,:)), mean(LAT(c,:)), mean(CRIT(c,:)), mean(EN(c,:)));
end