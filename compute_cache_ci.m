%% compute_cache_ci.m — CI for the caching ablation at 5x load
clear; clc;
S = load('LOCO_stress.mat');
B = load('ablation_cache.mat');
tcrit = 2.262;

dC = S.C_R(1,:) - B.CRIT;   ciC = tcrit * std(dC) / sqrt(10);
dE = S.E_R(1,:) - B.EN;     ciE = tcrit * std(dE) / sqrt(10);
dL = S.L_R(1,:) - B.LAT;    ciL = tcrit * std(dL) / sqrt(10);

fprintf('\n=== Caching ablation at 5x load (Full - -Cache) ===\n');
fprintf('Crit PDR: %.2f +/- %.2f pp  (significant: %d)\n', mean(dC), ciC, abs(mean(dC)) > ciC);
fprintf('Energy:   %.3f +/- %.3f mJ/pkt  (significant: %d)\n', mean(dE), ciE, abs(mean(dE)) > ciE);
fprintf('Latency:  %.2f +/- %.2f ms  (significant: %d)\n', mean(dL), ciL, abs(mean(dL)) > ciL);

save('cache_ci.mat','dC','ciC','dE','ciE','dL','ciL');