%% run_interference.m — interference intensity + interferer-count sweep
% Sweep 1: interference_eta (collision factor) 1x..20x baseline, n_I = 3
% Sweep 2: interference_n_I (interferer count) 1x..8x baseline, eta = 2.5e-4
% Schemes: direct, proposed; nominal load; 10 runs per config
% Output: sweep_interference.mat
clear; clc;
N_RUNS = 10; T_SIM = 100; T_WARM = 10;
SEEDS  = 1:N_RUNS;
schemes = {'direct','proposed'};

eta_vals = [2.5e-4, 5e-4, 1e-3, 2.5e-3, 5e-3];   % 1x .. 20x baseline
nI_vals  = [3, 6, 12, 24];                        % 1x .. 8x baseline

base = struct('w_gamma',0.30,'w_E',0.25,'w_rho',0.15,'w_D',0.15, ...
              'alpha',0.10,'beta',0.15,'chi',0.10,'delta',0.05, ...
              'use_priority',true,'traffic_scale',1.0);

nEta = numel(eta_vals); nNI = numel(nI_vals); nS = numel(schemes);

PDR_eta  = zeros(nEta, nS, N_RUNS); CRIT_eta = PDR_eta;
LAT_eta  = PDR_eta;                 EN_eta   = PDR_eta;
PDR_nI   = zeros(nNI,  nS, N_RUNS); CRIT_nI  = PDR_nI;
LAT_nI   = PDR_nI;                  EN_nI    = PDR_nI;

t0 = tic;

%% Sweep 1 — interference intensity (eta) at n_I = 3
fprintf('\n=== Sweep 1: interference intensity (eta), n_I = 3 ===\n');
for e = 1:nEta
    for sc = 1:nS
        for r = 1:N_RUNS
            cfg = base; cfg.seed = SEEDS(r); cfg.scheme = schemes{sc};
            m = run_simulation(cfg, 'T_sim_s', T_SIM, 'T_warm_s', T_WARM, ...
                               'interference_eta', eta_vals(e), ...
                               'interference_n_I', 3);
            PDR_eta(e,sc,r)  = m.pdr;
            CRIT_eta(e,sc,r) = m.crit_pdr;
            LAT_eta(e,sc,r)  = m.latency;
            EN_eta(e,sc,r)   = m.energy;
        end
    end
    fprintf('eta=%.2e: ', eta_vals(e));
    for sc = 1:nS
        fprintf('%-9s PDR=%5.2f Crit=%5.2f Lat=%5.2f  ', schemes{sc}, ...
            mean(PDR_eta(e,sc,:)), mean(CRIT_eta(e,sc,:)), mean(LAT_eta(e,sc,:)));
    end
    fprintf('\n');
end

%% Sweep 2 — interferer count (n_I) at eta = 2.5e-4
fprintf('\n=== Sweep 2: interferer count (n_I), eta = 2.5e-4 ===\n');
for n = 1:nNI
    for sc = 1:nS
        for r = 1:N_RUNS
            cfg = base; cfg.seed = SEEDS(r); cfg.scheme = schemes{sc};
            m = run_simulation(cfg, 'T_sim_s', T_SIM, 'T_warm_s', T_WARM, ...
                               'interference_eta', 2.5e-4, ...
                               'interference_n_I', nI_vals(n));
            PDR_nI(n,sc,r)  = m.pdr;
            CRIT_nI(n,sc,r) = m.crit_pdr;
            LAT_nI(n,sc,r)  = m.latency;
            EN_nI(n,sc,r)   = m.energy;
        end
    end
    fprintf('n_I=%2d: ', nI_vals(n));
    for sc = 1:nS
        fprintf('%-9s PDR=%5.2f Crit=%5.2f Lat=%5.2f  ', schemes{sc}, ...
            mean(PDR_nI(n,sc,:)), mean(CRIT_nI(n,sc,:)), mean(LAT_nI(n,sc,:)));
    end
    fprintf('\n');
end

fprintf('\nElapsed: %.1f min\n', toc(t0)/60);

save('sweep_interference.mat', ...
     'PDR_eta','CRIT_eta','LAT_eta','EN_eta','eta_vals', ...
     'PDR_nI','CRIT_nI','LAT_nI','EN_nI','nI_vals', ...
     'schemes','SEEDS','N_RUNS');