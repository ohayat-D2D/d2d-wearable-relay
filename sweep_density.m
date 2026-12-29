%% sweep_density.m ÿ relay density sweep at nominal and 3x load
clear; clc;
N_RUNS = 10; T_SIM = 100; T_WARM = 10;
SEEDS  = 1:N_RUNS;
densities = [20 40 80 160];   % relays; 800 m^2 ward

base = struct('w_gamma',0.30,'w_E',0.25,'w_rho',0.15,'w_D',0.15, ...
              'alpha',0.10,'beta',0.15,'chi',0.10,'delta',0.05, ...
              'use_priority',true,'scheme','proposed','traffic_scale',1.0);

PDR  = zeros(numel(densities), N_RUNS);
LAT  = PDR; FAIR = PDR; EN = PDR; CRIT = PDR;

t0 = tic;
for d = 1:numel(densities)
    fprintf('--- Density %d relays (%.4f/m^2) ---\n', ...
        densities(d), densities(d)/800);
    for r = 1:N_RUNS
        cfg = base; cfg.seed = SEEDS(r);
        m = run_simulation(cfg, 'T_sim_s', T_SIM, 'T_warm_s', T_WARM, ...
                   'n_relays_expected', densities(d), ...
                   'lambda_R', densities(d) / (40*20));
        PDR(d,r)  = m.pdr;
        CRIT(d,r) = m.crit_pdr;
        LAT(d,r)  = m.latency;
        EN(d,r)   = m.energy;
        FAIR(d,r) = m.fairness;
    end
    fprintf('  PDR=%.2f  Crit=%.2f  Lat=%.2f  Fair=%.3f\n', ...
        mean(PDR(d,:)), mean(CRIT(d,:)), mean(LAT(d,:)), mean(FAIR(d,:)));
end
fprintf('\nTotal: %.1f min\n', toc(t0)/60);

save('sweep_density.mat','PDR','CRIT','LAT','EN','FAIR','densities');

fprintf('\n=== Density sweep summary ===\n');
fprintf('%-10s %8s %10s %10s %8s\n','Density','PDR','CritPDR','Lat','Fair');
for d = 1:numel(densities)
    fprintf('%-10d %8.2f %10.2f %10.2f %8.3f\n', densities(d), ...
        mean(PDR(d,:)), mean(CRIT(d,:)), mean(LAT(d,:)), mean(FAIR(d,:)));
end