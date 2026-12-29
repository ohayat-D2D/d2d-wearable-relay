%% sweep_eeg_priority.m
% EEG Markov stationary distribution sensitivity.
% 4 distributions x 5 schemes x 5 runs at nominal load.
% Produces tab:eeg_priority_sensitivity.
clear; clc;

N_RUNS = 5; T_SIM = 100; T_WARM = 10;
SEEDS = 1:N_RUNS;
schemes = {'direct','nearest','max_csi','energy','proposed'};
dists = {[0.95 0.04 0.01], ...
         [0.90 0.08 0.02], ...
         [0.85 0.12 0.03], ...
         [0.80 0.15 0.05]};
labels = {'95/4/1','90/8/2','85/12/3','80/15/5'};

base = struct('w_gamma',0.30,'w_E',0.25,'w_rho',0.15,'w_D',0.15, ...
              'alpha',0.10,'beta',0.15,'chi',0.10,'delta',0.05, ...
              'use_priority',true,'traffic_scale',1.0);

nD = numel(dists); nS = numel(schemes);
PDR  = zeros(nD, nS, N_RUNS);
CRIT = PDR; LAT = PDR; EN = PDR;

t0 = tic;
for d = 1:nD
    for s = 1:nS
        for r = 1:N_RUNS
            cfg = base; cfg.seed = SEEDS(r); cfg.scheme = schemes{s};
            m = run_simulation(cfg, 'T_sim_s', T_SIM, 'T_warm_s', T_WARM, ...
                               'EEG_priority_stationary', dists{d});
            PDR(d,s,r)  = m.pdr;
            CRIT(d,s,r) = m.crit_pdr;
            LAT(d,s,r)  = m.latency;
            EN(d,s,r)   = m.energy;
        end
    end
    fprintf('\n=== EEG dist: %s ===\n', labels{d});
    for s = 1:nS
        fprintf('  %-9s  PDR=%5.2f  Crit=%5.2f  Lat=%5.2f  En=%5.3f\n', ...
            schemes{s}, mean(PDR(d,s,:)), mean(CRIT(d,s,:)), ...
            mean(LAT(d,s,:)), mean(EN(d,s,:)));
    end
end

fprintf('\nElapsed %.1f min\n', toc(t0)/60);

% Gap over Direct at each distribution (in pp)
idx_p = find(strcmp(schemes,'proposed'));
idx_d = find(strcmp(schemes,'direct'));
fprintf('\n=== Gap over Direct (pp) ===\n');
for d = 1:nD
    gp  = mean(PDR(d,idx_p,:))  - mean(PDR(d,idx_d,:));
    gc  = mean(CRIT(d,idx_p,:)) - mean(CRIT(d,idx_d,:));
    fprintf('  %-9s  dPDR=%5.2f  dCrit=%5.2f\n', labels{d}, gp, gc);
end

save('sweep_eeg_priority.mat', 'PDR','CRIT','LAT','EN', ...
     'schemes','dists','labels');