%% sweep_deadline_stress.m — deadline compliance at 5× nominal load
clear; clc;
N_RUNS   = 3;
T_SIM    = 60;
T_WARM   = 10;
DEADLINES = [30 50 100 200];
SEEDS    = 1:N_RUNS;
schemes  = {'direct','nearest','max_csi','energy','proposed'};

base = struct('w_gamma',0.30,'w_E',0.25,'w_rho',0.15,'w_D',0.15, ...
              'alpha',0.10,'beta',0.15,'chi',0.10,'delta',0.05, ...
              'use_priority',true,'traffic_scale',5.0);   % <-- stress

COMPL   = zeros(numel(schemes), numel(DEADLINES), N_RUNS);
CRITPDR = zeros(numel(schemes), numel(DEADLINES), N_RUNS);

t0 = tic;
for si = 1:numel(schemes)
    for di = 1:numel(DEADLINES)
        fprintf('--- %s @ %d ms ---\n', schemes{si}, DEADLINES(di));
        for r = 1:N_RUNS
            cfg = base; cfg.seed = SEEDS(r); cfg.scheme = schemes{si};
            m = run_simulation(cfg, 'T_sim_s', T_SIM, 'T_warm_s', T_WARM, ...
                'D_deadline_ms', DEADLINES(di));
            COMPL(si,di,r)   = m.deadline_compliance;
            CRITPDR(si,di,r) = m.crit_pdr;
        end
        fprintf('  compliance = %.2f%%, crit PDR = %.2f%%\n', ...
            mean(COMPL(si,di,:)), mean(CRITPDR(si,di,:)));
    end
end
fprintf('\nTotal: %.1f min\n', toc(t0)/60);

save('sweep_deadline_stress.mat','COMPL','CRITPDR','DEADLINES','schemes','SEEDS');

fprintf('\n%-12s', 'Deadline');
for di = 1:numel(DEADLINES), fprintf(' %10d', DEADLINES(di)); end
fprintf('\n%s\n', repmat('-',1,65));
for si = 1:numel(schemes)
    fprintf('%-12s', schemes{si});
    for di = 1:numel(DEADLINES)
        fprintf(' %10.2f', mean(COMPL(si,di,:)));
    end
    fprintf('\n');
end