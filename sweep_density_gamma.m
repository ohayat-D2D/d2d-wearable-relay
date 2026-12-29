%% sweep_density_gamma.m
clear; clc;
N_RUNS = 5; T_SIM = 60; T_WARM = 10;
SEEDS = 1:N_RUNS;

base = struct('w_gamma',0.30,'w_E',0.25,'w_rho',0.15,'w_D',0.15, ...
              'alpha',0.10,'beta',0.15,'chi',0.10,'delta',0.05, ...
              'use_priority',true,'scheme','proposed','traffic_scale',1.0);

% ---- density sweep ----
densities = [10 20 40 80];
PDR_d = zeros(numel(densities), N_RUNS);
LAT_d = PDR_d; FAIR_d = PDR_d;

for d = 1:numel(densities)
    for r = 1:N_RUNS
        cfg = base; cfg.seed = SEEDS(r);
        m = run_simulation(cfg, 'T_sim_s', T_SIM, 'T_warm_s', T_WARM, ...
            'n_relays', densities(d), ...
            'lambda_R', densities(d)/800);
        PDR_d(d,r) = m.pdr; LAT_d(d,r) = m.latency; FAIR_d(d,r) = m.fairness;
    end
    fprintf('Density %d: PDR %.2f, Lat %.2f, Fair %.3f\n', densities(d), ...
        mean(PDR_d(d,:)), mean(LAT_d(d,:)), mean(FAIR_d(d,:)));
end

% ---- gamma_min sweep ----
gmin = [3 5 8];
PDR_g = zeros(numel(gmin), N_RUNS);
LAT_g = PDR_g;

for g = 1:numel(gmin)
    for r = 1:N_RUNS
        cfg = base; cfg.seed = SEEDS(r);
        m = run_simulation(cfg, 'T_sim_s', T_SIM, 'T_warm_s', T_WARM, ...
            'gamma_min0_dB', gmin(g));
        PDR_g(g,r) = m.pdr; LAT_g(g,r) = m.latency;
    end
    fprintf('gmin %.0f dB: PDR %.2f, Lat %.2f\n', gmin(g), ...
        mean(PDR_g(g,:)), mean(LAT_g(g,:)));
end

save('sweep_density_gamma.mat','PDR_d','LAT_d','FAIR_d', ...
     'PDR_g','LAT_g','densities','gmin');