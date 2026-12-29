%% run_periodic_dsel_baselines.m
clear; P = config();
for scheme = {'max_csi','energy'}
    base = struct('w_gamma',0.30,'w_E',0.25,'w_rho',0.15,'w_D',0.15, ...
                  'alpha',0.10,'beta',0.15,'chi',0.10,'delta',0.05, ...
                  'use_priority',true,'traffic_scale',1.0,'scheme',scheme{1});
    DSEL = zeros(1,10);
    for r = 1:10
        cfg = base; cfg.seed = r;
        m = run_simulation(cfg, 'T_sim_s', 100, 'T_warm_s', 10);
        DSEL(r) = m.dsel;
    end
    fprintf('%s periodic D_sel = %.2f +/- %.2f ms\n', ...
        scheme{1}, mean(DSEL), 2.262*std(DSEL)/sqrt(10));
    save(['periodic_dsel_' scheme{1} '.mat'], 'DSEL');
end