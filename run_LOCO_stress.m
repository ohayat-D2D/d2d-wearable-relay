%% run_LOCO_stress.m — 6-variant ablation at 5x nominal load
clear; clc;
N_RUNS = 10; T_SIM = 100; T_WARM = 10;
SCALE  = 5.0;   % stress condition
SEEDS  = 1:N_RUNS;

base = struct('w_gamma',0.30,'w_E',0.25,'w_rho',0.15,'w_D',0.15, ...
              'alpha',0.10,'beta',0.15,'chi',0.10,'delta',0.05, ...
              'use_priority',true,'scheme','proposed','traffic_scale',SCALE);
variants = {
    merge(base, struct('name','Full'))
    merge(base, struct('name','-CSI',    'w_gamma',0.00,'alpha',0.00))
    merge(base, struct('name','-Energy', 'w_E',0.00,    'chi',0.00))
    merge(base, struct('name','-Load',   'w_rho',0.00,  'delta',0.00))
    merge(base, struct('name','-Latency','w_D',0.00,    'beta',0.00))
    merge(base, struct('name','-Priority','use_priority',false))
};
nV = numel(variants);
P_R=zeros(nV,N_RUNS); C_R=P_R; L_R=P_R; E_R=P_R; F_R=P_R;

t0 = tic;
for v = 1:nV
    fprintf('Variant %d/%d: %-10s\n', v, nV, variants{v}.name);
    for r = 1:N_RUNS
        cfg = variants{v}; cfg.seed = SEEDS(r);
        m = run_simulation(cfg, 'T_sim_s', T_SIM, 'T_warm_s', T_WARM);
        P_R(v,r)=m.pdr; C_R(v,r)=m.crit_pdr; L_R(v,r)=m.latency;
        E_R(v,r)=m.energy; F_R(v,r)=m.fairness;
    end
end
fprintf('Total: %.1f min\n\n', toc(t0)/60);

names = cellfun(@(s) s.name, variants, 'UniformOutput', false);
mP=mean(P_R,2); mC=mean(C_R,2); mL=mean(L_R,2); mE=mean(E_R,2); mF=mean(F_R,2);
fprintf('%-11s | %8s | %9s | %8s | %8s | %8s\n','Variant','PDR','CritPDR','Lat','En','Fair');
fprintf('%s\n', repmat('-',1,65));
for v=1:nV
    fprintf('%-11s | %8.2f | %9.2f | %8.2f | %8.2f | %8.4f\n', ...
        names{v}, mP(v), mC(v), mL(v), mE(v), mF(v));
end
fprintf('\n=== Contributions (Full - variant) ===\n');
fprintf('%-11s | %8s | %9s | %8s | %8s | %8s\n','Removed','dPDR','dCritPDR','dLat','dEn','dFair');
for v=2:nV
    fprintf('%-11s | %+8.2f | %+9.2f | %+8.2f | %+8.2f | %+8.4f\n', ...
        names{v}, mP(1)-mP(v), mC(1)-mC(v), mL(1)-mL(v), mE(1)-mE(v), mF(1)-mF(v));
end

save('LOCO_stress.mat','P_R','C_R','L_R','E_R','F_R','names','SCALE');
writetable = []; %#ok<NASGU>
fid = fopen('LOCO_stress_summary.txt','w');
for v=1:nV
    fprintf(fid,'%s %8.2f %8.2f %8.2f %8.2f %8.4f\n', names{v}, mP(v), mC(v), mL(v), mE(v), mF(v));
end
fclose(fid);

function s = merge(a, b)
    s = a; f = fieldnames(b);
    for k = 1:numel(f), s.(f{k}) = b.(f{k}); end
end