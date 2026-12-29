%% run_LOCO.m
% Six-variant leave-one-component-out ablation.
% Answers Reviewer 2, Concern 12.
%
% Time estimate:
%   300s sim x 30 runs x 6 variants  ~ 4 hours
%   100s sim x 10 runs x 6 variants  ~ 25 min  (validation)
%
% Set QUICK = true for the short version first.

clear; clc;
QUICK = true;    % <<<< set false for the full run

if QUICK
    N_RUNS = 10;
    T_SIM  = 100;
    T_WARM = 5;
else
    N_RUNS = 30;
    T_SIM  = 300;
    T_WARM = 10;
end
SEEDS = 1:N_RUNS;

% ---- Variant definitions ----
% Each struct overrides w0, alpha/beta/chi/delta, or use_priority.
% To truly ablate CSI: zero the base weight AND its priority increment.
base = struct('w_gamma',0.30,'w_E',0.25,'w_rho',0.15,'w_D',0.15, ...
              'alpha',0.10,'beta',0.15,'chi',0.10,'delta',0.05, ...
              'use_priority',true);

variants = {
    merge(base, struct('name','Full'))
    merge(base, struct('name','-CSI',      'w_gamma',0.00, 'alpha',0.00))
    merge(base, struct('name','-Energy',   'w_E',0.00,     'chi',0.00))
    merge(base, struct('name','-Load',     'w_rho',0.00,   'delta',0.00))
    merge(base, struct('name','-Latency',  'w_D',0.00,     'beta',0.00))
    merge(base, struct('name','-Priority', 'use_priority',false))
};
nV = numel(variants);

pdr_runs  = zeros(nV, N_RUNS);
crit_runs = zeros(nV, N_RUNS);
lat_runs  = zeros(nV, N_RUNS);
en_runs   = zeros(nV, N_RUNS);
fair_runs = zeros(nV, N_RUNS);

fprintf('LOCO: %d variants x %d runs x %d s sim\n', nV, N_RUNS, T_SIM);
fprintf('%s\n', repmat('-', 1, 55));

t0 = tic;
for v = 1:nV
    name = variants{v}.name;
    fprintf('Variant %d/%d: %-10s ', v, nV, name);
    tV = tic;
    for r = 1:N_RUNS
        cfg = variants{v};
        cfg.seed = SEEDS(r);
        m = run_simulation(cfg, 'T_sim_s', T_SIM, 'T_warm_s', T_WARM);
        pdr_runs(v,r)  = m.pdr;
        crit_runs(v,r) = m.crit_pdr;
        lat_runs(v,r)  = m.latency;
        en_runs(v,r)   = m.energy;
        fair_runs(v,r) = m.fairness;
    end
    fprintf('%.1f min\n', toc(tV)/60);
end
fprintf('%s\nTotal: %.1f min\n\n', repmat('-',1,55), toc(t0)/60);

% ---- Save ----
writematrix(pdr_runs,  'LOCO_pdr.csv');
writematrix(crit_runs, 'LOCO_crit.csv');
writematrix(lat_runs,  'LOCO_lat.csv');
writematrix(en_runs,   'LOCO_en.csv');
writematrix(fair_runs, 'LOCO_fair.csv');

% ---- Means and CIs ----
names = cellfun(@(s) s.name, variants, 'UniformOutput', false);
mu = struct();  ci = struct();
mu.pdr  = mean(pdr_runs,2);   ci.pdr  = arrayfun(@(v) compute_ci(pdr_runs(v,:)),  1:nV);
mu.crit = mean(crit_runs,2);  ci.crit = arrayfun(@(v) compute_ci(crit_runs(v,:)), 1:nV);
mu.lat  = mean(lat_runs,2);   ci.lat  = arrayfun(@(v) compute_ci(lat_runs(v,:)),  1:nV);
mu.en   = mean(en_runs,2);    ci.en   = arrayfun(@(v) compute_ci(en_runs(v,:)),   1:nV);
mu.fair = mean(fair_runs,2);  ci.fair = arrayfun(@(v) compute_ci(fair_runs(v,:)), 1:nV);

% ---- Print summary ----
fprintf('=== LOCO summary (mean +/- 95%% CI) ===\n');
fprintf('%-11s | %-15s | %-15s | %-14s | %-13s | %-14s\n', ...
    'Variant','PDR (%)','Crit PDR (%)','Lat (ms)','En (mJ)','Fair');
fprintf('%s\n', repmat('-',1,95));
for v = 1:nV
    fprintf('%-11s | %6.2f +/-%4.2f | %6.2f +/-%4.2f | %5.2f +/-%4.2f | %4.2f +/-%4.2f | %.3f +/-%.3f\n', ...
        names{v}, ...
        mu.pdr(v), ci.pdr(v), ...
        mu.crit(v), ci.crit(v), ...
        mu.lat(v), ci.lat(v), ...
        mu.en(v),  ci.en(v), ...
        mu.fair(v), ci.fair(v));
end
fprintf('%s\n\n', repmat('=',1,95));

% ---- Component contributions ----
fprintf('=== Component contributions (Full minus variant) ===\n');
fprintf('%-11s | %8s | %9s | %8s | %8s | %8s\n', ...
    'Removed','dPDR','dCritPDR','dLat','dEn','dFair');
fprintf('%s\n', repmat('-',1,65));
for v = 2:nV
    fprintf('%-11s | %+8.2f | %+9.2f | %+8.2f | %+8.2f | %+8.3f\n', ...
        names{v}, ...
        mu.pdr(1)  - mu.pdr(v), ...
        mu.crit(1) - mu.crit(v), ...
        mu.lat(1)  - mu.lat(v), ...
        mu.en(1)   - mu.en(v), ...
        mu.fair(1) - mu.fair(v));
end
fprintf('\n');

% ---- Save summary ----
fid = fopen('LOCO_summary.txt','w');
fprintf(fid, 'LOCO, N=%d runs, T_sim=%d s\n\n', N_RUNS, T_SIM);
fprintf(fid, '%-11s %8s %8s %8s %8s %8s\n', ...
    'Variant','PDR','CritPDR','Lat','En','Fair');
for v = 1:nV
    fprintf(fid, '%-11s %8.2f %8.2f %8.2f %8.2f %8.4f\n', ...
        names{v}, mu.pdr(v), mu.crit(v), mu.lat(v), mu.en(v), mu.fair(v));
end
fclose(fid);

% ---- Sanity check ----
dCrit = mu.crit(1) - mu.crit(end);
fprintf('Priority check: Full=%.2f%%, -Priority=%.2f%%, delta=%+.2f pp\n', ...
    mu.crit(1), mu.crit(end), dCrit);
if abs(dCrit) < 0.5
    fprintf('WARNING: priority mechanism has no measurable effect.\n');
elseif dCrit < 0
    fprintf('WARNING: removing priority IMPROVED critical PDR. Investigate.\n');
else
    fprintf('OK: removing priority reduces critical PDR as expected.\n');
end

% ---- Local merge ----
function s = merge(a, b)
    s = a;
    f = fieldnames(b);
    for k = 1:numel(f), s.(f{k}) = b.(f{k}); end
end