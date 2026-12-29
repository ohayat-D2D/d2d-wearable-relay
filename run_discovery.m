%% run_discovery.m — discovery event rate + overhead (Fig 8)
% 4 relay schemes × 10 runs at nominal load (Direct excluded — no relay)
clear; clc;
N_RUNS = 10; T_SIM = 100; T_WARM = 10;
SEEDS = 1:N_RUNS;
schemes = {'nearest','max_csi','energy','proposed'};
nS = numel(schemes);

disc_rate = zeros(nS, N_RUNS);   % % of generated packets that triggered discovery
disc_over = zeros(nS, N_RUNS);   % messages per delivered packet

base = struct('w_gamma',0.30,'w_E',0.25,'w_rho',0.15,'w_D',0.15, ...
              'alpha',0.10,'beta',0.15,'chi',0.10,'delta',0.05, ...
              'use_priority',true,'traffic_scale',1.0);

t0 = tic;
for sc = 1:nS
    for r = 1:N_RUNS
        cfg = base; cfg.seed = SEEDS(r); cfg.scheme = schemes{sc};
        m = run_simulation(cfg, 'T_sim_s', T_SIM, 'T_warm_s', T_WARM);
        % Discovery event rate (% of generated packets that triggered discovery)
        disc_rate(sc,r) = 100 * m.n_disc_events / max(m.n_gen, 1);
        % Discovery overhead (messages per delivered packet)
        % Per discovery event: 3 beacons (n_discovery_beacons) + n_cand responses
        n_messages = 3 * m.n_disc_events + m.n_disc_cand;
        disc_over(sc,r) = n_messages / max(m.n_del, 1);
    end
    fprintf('%-10s  disc_rate=%.1f%%  overhead=%.2f msg/pkt\n', ...
        schemes{sc}, mean(disc_rate(sc,:)), mean(disc_over(sc,:)));
end
fprintf('\nElapsed: %.1f min\n', toc(t0)/60);
save('discovery_metrics.mat','disc_rate','disc_over','schemes','SEEDS');