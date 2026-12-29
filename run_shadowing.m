%% run_shadowing.m — critical PDR vs body shadowing severity (Fig 5)
% Sweep X_BS_max_dB = 0 (favorable), 10 (moderate), 20 (severe)
clear; clc;
N_RUNS = 10; T_SIM = 100; T_WARM = 10;
SEEDS = 1:N_RUNS;
schemes = {'direct','nearest','max_csi','energy','proposed'};
nS = numel(schemes);

xbs_vals = [0, 10, 20];   % favorable / moderate / severe body shadowing
xbs_lbl  = {'favorable (0 dB)','moderate (10 dB)','severe (20 dB)'};
nX = numel(xbs_vals);

CRIT = zeros(nX, nS, N_RUNS); PDR = CRIT; LAT = CRIT;

base = struct('w_gamma',0.30,'w_E',0.25,'w_rho',0.15,'w_D',0.15, ...
              'alpha',0.10,'beta',0.15,'chi',0.10,'delta',0.05, ...
              'use_priority',true,'traffic_scale',1.0);

t0 = tic;
for x = 1:nX
    fprintf('\n=== Shadowing: %s ===\n', xbs_lbl{x});
    for sc = 1:nS
        for r = 1:N_RUNS
            cfg = base; cfg.seed = SEEDS(r); cfg.scheme = schemes{sc};
            m_out = run_simulation(cfg, 'T_sim_s', T_SIM, 'T_warm_s', T_WARM, ...
                                   'X_BS_max_dB', xbs_vals(x));
            CRIT(x,sc,r) = m_out.crit_pdr;
            PDR(x,sc,r)  = m_out.pdr;
            LAT(x,sc,r)  = m_out.latency;
        end
        fprintf('  %-9s  Crit=%.2f  PDR=%.2f  Lat=%.2f\n', schemes{sc}, ...
            mean(CRIT(x,sc,:)), mean(PDR(x,sc,:)), mean(LAT(x,sc,:)));
    end
end
fprintf('\nElapsed: %.1f min\n', toc(t0)/60);
save('shadowing_results.mat','PDR','CRIT','LAT','schemes','xbs_vals','xbs_lbl','SEEDS');