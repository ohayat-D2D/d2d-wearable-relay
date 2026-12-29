%% run_published_baseline.m — Anamuro [R28]-adapted relay-selection baseline
% Implements a distance-aware-with-energy-secondary relay selection
% adapted from the description in [R28] (Anamuro et al., energy-efficient
% discovery + distance-aware relay selection for 5G D2D).
% Periodic discovery (matching the main-table baselines); 10 runs, nominal load.
% Output: published_baseline.mat
clear; clc;
N_RUNS = 10; T_SIM = 100; T_WARM = 10;
SEEDS  = 1:N_RUNS;

base = struct('w_gamma',0.30,'w_E',0.25,'w_rho',0.15,'w_D',0.15, ...
              'alpha',0.10,'beta',0.15,'chi',0.10,'delta',0.05, ...
              'use_priority',true,'traffic_scale',1.0, ...
              'scheme','anamuro','force_cache',false);

PDR = zeros(1,N_RUNS); CRIT = PDR; LAT = PDR;
EN  = PDR; FAIR = PDR; DSEL = PDR;

for r = 1:N_RUNS
    cfg = base; cfg.seed = SEEDS(r);
    m = run_simulation(cfg, 'T_sim_s', T_SIM, 'T_warm_s', T_WARM);
    PDR(r)  = m.pdr;   CRIT(r) = m.crit_pdr;   LAT(r)  = m.latency;
    EN(r)   = m.energy; FAIR(r) = m.fairness;  DSEL(r) = m.dsel;
end

fprintf('\nAnamuro-adapted means (n=10):\n');
fprintf('  PDR=%.2f  CritPDR=%.2f  Lat=%.2f  En=%.3f  Fair=%.4f  Dsel=%.2f\n', ...
    mean(PDR), mean(CRIT), mean(LAT), mean(EN), mean(FAIR), mean(DSEL));

save('published_baseline.mat','PDR','CRIT','LAT','EN','FAIR','DSEL');