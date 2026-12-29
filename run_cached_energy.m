%% run_cached_energy.m — Energy-Aware selection with context-triggered cache
clear; clc;
N_RUNS = 10; T_SIM = 100; T_WARM = 10;
SEEDS = 1:N_RUNS;

base = struct('w_gamma',0.30,'w_E',0.25,'w_rho',0.15,'w_D',0.15, ...
              'alpha',0.10,'beta',0.15,'chi',0.10,'delta',0.05, ...
              'use_priority',true,'traffic_scale',1.0, ...
              'scheme','energy','force_cache',true);

PDR = zeros(1,N_RUNS); CRIT = PDR; LAT = PDR;
EN = PDR; FAIR = PDR; DSEL = PDR;

for r = 1:N_RUNS
    cfg = base; cfg.seed = SEEDS(r);
    m = run_simulation(cfg, 'T_sim_s', T_SIM, 'T_warm_s', T_WARM);
    PDR(r)  = m.pdr;   CRIT(r) = m.crit_pdr;   LAT(r)  = m.latency;
    EN(r)   = m.energy; FAIR(r) = m.fairness;  DSEL(r) = m.dsel;
end

fprintf('\nEnergy+Cache means (n=10):\n');
fprintf('  PDR=%.2f  CritPDR=%.2f  Lat=%.2f  En=%.3f  Fair=%.4f  Dsel=%.2f\n', ...
    mean(PDR), mean(CRIT), mean(LAT), mean(EN), mean(FAIR), mean(DSEL));

save('cached_energy.mat','PDR','CRIT','LAT','EN','FAIR','DSEL');