%% run_topology_variability.m
% 10 independent topology seeds × 5 schemes at nominal load
% Validates that results are not topology-specific
clear; clc;
N_TOPO = 10;
schemes = {'direct','nearest','max_csi','energy','proposed'};
nS = numel(schemes);

PDR = zeros(nS, N_TOPO); CRIT = PDR; LAT = PDR; EN = PDR; FAIR = PDR;

base = struct('w_gamma',0.30,'w_E',0.25,'w_rho',0.15,'w_D',0.15, ...
              'alpha',0.10,'beta',0.15,'chi',0.10,'delta',0.05, ...
              'use_priority',true,'traffic_scale',1.0);

t0 = tic;
for sc = 1:nS
    for t = 1:N_TOPO
        cfg = base; cfg.seed = 1; cfg.scheme = schemes{sc};
        m = run_simulation(cfg, 'T_sim_s', 100, 'T_warm_s', 10, ...
                           'topo_seed', 1000 + t);
        PDR(sc,t)  = m.pdr;
        CRIT(sc,t) = m.crit_pdr;
        LAT(sc,t)  = m.latency;
        EN(sc,t)   = m.energy;
        FAIR(sc,t) = m.fairness;
    end
    fprintf('%-9s  PDR=%.2f  Crit=%.2f  Lat=%.2f  En=%.3f  Fair=%.3f\n', ...
        schemes{sc}, mean(PDR(sc,:)), mean(CRIT(sc,:)), mean(LAT(sc,:)), ...
        mean(EN(sc,:)), mean(FAIR(sc,:)));
end

%% Compare CIs: fixed-topology (from overall_performance) vs varying-topology
fprintf('\n=== CI comparison (95%% half-width) ===\n');
S = load('overall_performance.mat');
fprintf('Scheme     PDR_fixed  PDR_vary | Crit_fixed  Crit_vary | Lat_fixed  Lat_vary\n');
for sc = 1:nS
    idx = find(strcmp(S.schemes, schemes{sc}), 1);
    if isempty(idx), continue; end
    ciP_f = 2.262*std(S.PDR(idx,:))/sqrt(10);
    ciP_v = 2.262*std(PDR(sc,:))/sqrt(N_TOPO);
    ciC_f = 2.262*std(S.CRIT(idx,:))/sqrt(10);
    ciC_v = 2.262*std(CRIT(sc,:))/sqrt(N_TOPO);
    ciL_f = 2.262*std(S.LAT(idx,:))/sqrt(10);
    ciL_v = 2.262*std(LAT(sc,:))/sqrt(N_TOPO);
    fprintf('%-9s  %8.2f  %8.2f | %8.2f  %8.2f | %8.2f  %8.2f\n', ...
        schemes{sc}, ciP_f, ciP_v, ciC_f, ciC_v, ciL_f, ciL_v);
end

fprintf('\nElapsed: %.1f min\n', toc(t0)/60);
save('topology_variability.mat','PDR','CRIT','LAT','EN','FAIR','schemes','N_TOPO');