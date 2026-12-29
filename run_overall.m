%% run_overall.m
% Produces Table overall_performance and Fig 3 (overall performance)
% 5 schemes x 10 runs at nominal load, 100 s sim, 10 s warm-up.
clear; clc;

N_RUNS = 10; T_SIM = 100; T_WARM = 10;
SEEDS   = 1:N_RUNS;
schemes = {'direct','nearest','max_csi','energy','proposed'};

base = struct('w_gamma',0.30,'w_E',0.25,'w_rho',0.15,'w_D',0.15, ...
              'alpha',0.10,'beta',0.15,'chi',0.10,'delta',0.05, ...
              'use_priority',true,'traffic_scale',1.0);

PDR  = zeros(numel(schemes), N_RUNS);
CRIT = PDR; LAT = PDR; EN = PDR; FAIR = PDR;

t0 = tic;
for s = 1:numel(schemes)
    fprintf('\n=== %s ===\n', schemes{s});
    for r = 1:N_RUNS
        cfg = base; cfg.seed = SEEDS(r); cfg.scheme = schemes{s};
        m = run_simulation(cfg, 'T_sim_s', T_SIM, 'T_warm_s', T_WARM);
        PDR(s,r)  = m.pdr;
        CRIT(s,r) = m.crit_pdr;
        LAT(s,r)  = m.latency;
        EN(s,r)   = m.energy;
        FAIR(s,r) = m.fairness;
    end
    fprintf('  PDR     = %.2f +/- %.2f %%\n', mean(PDR(s,:)),  ci95(PDR(s,:)));
    fprintf('  CritPDR = %.2f +/- %.2f %%\n', mean(CRIT(s,:)), ci95(CRIT(s,:)));
    fprintf('  Lat     = %.2f +/- %.2f ms\n', mean(LAT(s,:)),  ci95(LAT(s,:)));
    fprintf('  Energy  = %.3f +/- %.3f mJ/pkt\n', mean(EN(s,:)), ci95(EN(s,:)));
    fprintf('  Fair    = %.3f +/- %.3f\n', mean(FAIR(s,:)), ci95(FAIR(s,:)));
end

fprintf('\nElapsed: %.1f min\n', toc(t0)/60);
save('overall_performance.mat', 'PDR', 'CRIT', 'LAT', 'EN', 'FAIR', ...
     'schemes', 'SEEDS');

function c = ci95(x)
n = numel(x);
if n < 2, c = 0; return; end
if exist('tinv','file') == 2
    t = tinv(0.975, n-1);
else
    t = 2.262;   % n=10 fallback
end
c = t * std(x) / sqrt(n);
end