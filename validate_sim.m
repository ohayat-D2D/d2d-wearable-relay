% validate_sim.m
cfg = struct('w_gamma', 0.30, 'w_E', 0.25, 'w_rho', 0.15, 'w_D', 0.15, ...
             'use_priority', true, 'seed', 1);

tic;
m = run_simulation(cfg, 'T_sim_s', 60, 'T_warm_s', 5);
elapsed = toc;

fprintf('\n=== 60 s test run ===\n');
fprintf('PDR:        %.2f%%\n', m.pdr);
fprintf('Crit PDR:   %.2f%%\n', m.crit_pdr);
fprintf('Latency:    %.2f ms\n', m.latency);
fprintf('Energy:     %.2f mJ/pkt\n', m.energy);
fprintf('Fairness:   %.3f\n', m.fairness);
fprintf('D_sel:      %.2f ms\n', m.dsel);
fprintf('Deadline:   %.1f%%\n', m.deadline_compliance);
fprintf('Wall time:  %.1f s\n', elapsed);