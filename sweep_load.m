%% sweep_load.m — 5 schemes × 5 traffic scales
clear; clc;
rng_seeds = 1:10;
scales = [0.5, 1, 2, 3, 5];   % 0.5x .. 5x nominal (approx 7%..74% load)
schemes = {'direct','nearest','max_csi','energy','proposed'};

nS = numel(scales); nSc = numel(schemes); nR = numel(rng_seeds);
R.pdr = NaN(nSc, nS, nR); R.crit = R.pdr; R.lat = R.pdr;
R.en = R.pdr; R.fair = R.pdr;

t0 = tic;
for si = 1:nS
    scale = scales(si);
    for sc = 1:nSc
        name = schemes{sc};
        fprintf('--- %s @ %.1fx ---\n', name, scale);
        for r = 1:nR
            cfg = struct('w_gamma',0.30,'w_E',0.25,'w_rho',0.15,'w_D',0.15, ...
                'alpha',0.10,'beta',0.15,'chi',0.10,'delta',0.05, ...
                'use_priority',true,'scheme',name, ...
                'traffic_scale',scale,'seed',rng_seeds(r));
            m = run_simulation(cfg, 'T_sim_s', 100, 'T_warm_s', 10);
            R.pdr(sc,si,r) = m.pdr; R.crit(sc,si,r) = m.crit_pdr;
            R.lat(sc,si,r) = m.latency; R.en(sc,si,r) = m.energy;
            R.fair(sc,si,r) = m.fairness;
        end
        fprintf('  PDR %.1f | Crit %.1f | Lat %.1f | En %.2f | Fair %.3f\n', ...
            mean(squeeze(R.pdr(sc,si,:))), mean(squeeze(R.crit(sc,si,:))), ...
            mean(squeeze(R.lat(sc,si,:))),  mean(squeeze(R.en(sc,si,:))), ...
            mean(squeeze(R.fair(sc,si,:))));
    end
end
fprintf('\nTotal: %.1f min\n', toc(t0)/60);

save('sweep_load.mat','R','scales','schemes','rng_seeds');
fid = fopen('sweep_load_summary.txt','w');
for sc = 1:nSc
    for si = 1:nS
        fprintf(fid, '%s, %.1f, %.2f, %.2f, %.2f, %.2f, %.4f\n', ...
            schemes{sc}, scales(si), ...
            mean(squeeze(R.pdr(sc,si,:))), mean(squeeze(R.crit(sc,si,:))), ...
            mean(squeeze(R.lat(sc,si,:))), mean(squeeze(R.en(sc,si,:))), ...
            mean(squeeze(R.fair(sc,si,:))));
    end
end
fclose(fid);