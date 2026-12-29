%% run_mobility.m — PDR vs patient mobility (Fig 4)
% Sweep over 3 mobility modes × 5 schemes × 10 runs = 150 runs
clear; clc;
N_RUNS = 10; T_SIM = 100; T_WARM = 10;
SEEDS = 1:N_RUNS;
schemes = {'direct','nearest','max_csi','energy','proposed'};
nS = numel(schemes);

% 3 mobility modes with explicit speed_range/pause_range
mob = {
    struct('mode','static',  'dt_s',0.1, 'waypoint_margin',1.0, 'speed_range',[0   0  ], 'pause_range',[Inf Inf]);
    struct('mode','walking', 'dt_s',0.1, 'waypoint_margin',1.0, 'speed_range',[0.5 1.0], 'pause_range',[3 10]);
    struct('mode','hurried', 'dt_s',0.1, 'waypoint_margin',1.0, 'speed_range',[2.0 3.0], 'pause_range',[2 5]);
};
mob_lbl = {'static','walking','hurried'};
nM = numel(mob);

PDR = zeros(nM, nS, N_RUNS); CRIT = PDR; LAT = PDR;

base = struct('w_gamma',0.30,'w_E',0.25,'w_rho',0.15,'w_D',0.15, ...
              'alpha',0.10,'beta',0.15,'chi',0.10,'delta',0.05, ...
              'use_priority',true,'traffic_scale',1.0);

t0 = tic;
for m = 1:nM
    fprintf('\n=== Mobility: %s (%.1f-%.1f m/s) ===\n', mob_lbl{m}, ...
        mob{m}.speed_range(1), mob{m}.speed_range(2));
    for sc = 1:nS
        for r = 1:N_RUNS
            cfg = base; cfg.seed = SEEDS(r); cfg.scheme = schemes{sc};
            m_out = run_simulation(cfg, 'T_sim_s', T_SIM, 'T_warm_s', T_WARM, ...
                                   'mobility', mob{m});
            PDR(m,sc,r)  = m_out.pdr;
            CRIT(m,sc,r) = m_out.crit_pdr;
            LAT(m,sc,r)  = m_out.latency;
        end
        fprintf('  %-9s  PDR=%.2f  Crit=%.2f  Lat=%.2f\n', schemes{sc}, ...
            mean(PDR(m,sc,:)), mean(CRIT(m,sc,:)), mean(LAT(m,sc,:)));
    end
end
fprintf('\nElapsed: %.1f min\n', toc(t0)/60);
save('mobility_results.mat','PDR','CRIT','LAT','schemes','mob_lbl','SEEDS');