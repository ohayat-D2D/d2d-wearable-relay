%% compute_ablation_ci.m — 95% CI half-widths for ablation contrasts
clear; clc;
S = load('LOCO_stress.mat');
names = S.names;
fprintf('Variants: %s\n\n', strjoin(names', ', '));

% Find Full and each -variant
i_full = [];
for k = 1:numel(names)
    if strcmpi(strtrim(names{k}), 'Full'), i_full = k; end
end

tcrit = 2.262;  % n=10 Student-t 95%

fprintf('%-22s %10s %10s %10s\n', 'Contrast', 'Delta', 'CI_half', 'Significant?');
fprintf('%s\n', repmat('-', 1, 70));

for k = 1:numel(names)
    if k == i_full, continue; end
    % Critical PDR contrast
    dC = S.C_R(i_full,:) - S.C_R(k,:);
    ciC = tcrit * std(dC) / sqrt(numel(dC));
    sigC = mean(dC) ~= 0 && abs(mean(dC)) > ciC;
    fprintf('%-22s %8.2f pp  %8.2f pp   %s\n', ...
        ['Full-' strtrim(names{k}) ' Crit'], mean(dC), ciC, ternary(sigC,'yes','no'));

    % Energy contrast
    dE = S.E_R(i_full,:) - S.E_R(k,:);
    ciE = tcrit * std(dE) / sqrt(numel(dE));
    fprintf('%-22s %8.3f mJ  %8.3f mJ   %s\n', ...
        ['Full-' strtrim(names{k}) ' En'], mean(dE), ciE, ...
        ternary(abs(mean(dE)) > ciE, 'yes', 'no'));

    % Latency contrast
    dL = S.L_R(i_full,:) - S.L_R(k,:);
    ciL = tcrit * std(dL) / sqrt(numel(dL));
    fprintf('%-22s %8.2f ms  %8.2f ms   %s\n\n', ...
        ['Full-' strtrim(names{k}) ' Lat'], mean(dL), ciL, ...
        ternary(abs(mean(dL)) > ciL, 'yes', 'no'));
end

function s = ternary(c, a, b)
if c, s = a; else, s = b; end
end