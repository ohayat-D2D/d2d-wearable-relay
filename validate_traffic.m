% validate_traffic.m
P = config();
rng(42);
topo = topology('init', [], P);
tr   = traffic('init', [], topo, P);

T   = 300;
dt  = 0.05;
t   = 0;
all_packets = struct('sensor_id', {}, 'arrival_s', {}, ...
                     'priority', {}, 'type', {});
while t < T
    [pkts, tr] = traffic('advance', tr, P, t, t + dt);
    if ~isempty(pkts)
        all_packets = [all_packets, pkts]; %#ok<AGROW>
    end
    t = t + dt;
end

n_eeg = sum(strcmp({all_packets.type}, 'EEG'));
n_ecg = sum(strcmp({all_packets.type}, 'ECG'));
pri   = [all_packets.priority];
typ   = {all_packets.type};

fprintf('\n=== Traffic validation (T = %.0f s, 60 sensors) ===\n', T);
fprintf('Total packets : %d\n', numel(all_packets));
fprintf('  EEG (actual) : %d   (expected %d)\n', n_eeg, ...
    round(P.N_patients * P.EEG_per_patient * P.EEG.lambda * T));
fprintf('  ECG (actual) : %d   (expected %d)\n', n_ecg, ...
    round(P.N_patients * P.ECG_per_patient * P.ECG.lambda * T));

fprintf('\n%-10s %-18s %-18s\n', 'Priority', 'EEG (actual/target)', 'ECG (actual/target)');
fprintf('%s\n', repmat('-', 1, 50));
for k = 1:3
    n_eeg_k = sum(strcmp(typ, 'EEG') & pri == k);
    n_ecg_k = sum(strcmp(typ, 'ECG') & pri == k);
    f_eeg   = 100 * n_eeg_k / max(n_eeg, 1);
    f_ecg   = 100 * n_ecg_k / max(n_ecg, 1);
    t_eeg   = 100 * P.EEG_priority_stationary(k);
    t_ecg   = 100 * P.priority_prob(k);
    fprintf('%-10d %5.1f%% / %5.1f%%     %5.1f%% / %5.1f%%\n', ...
        k, f_eeg, t_eeg, f_ecg, t_ecg);
end

% Sanity: priority fractions within 1.5 percentage points of target
for k = 1:3
    f_eeg = 100 * sum(strcmp(typ, 'EEG') & pri == k) / max(n_eeg, 1);
    f_ecg = 100 * sum(strcmp(typ, 'ECG') & pri == k) / max(n_ecg, 1);
    assert(abs(f_eeg - 100*P.EEG_priority_stationary(k)) < 1.5, ...
        'EEG priority %d drifted from target', k);
    assert(abs(f_ecg - 100*P.priority_prob(k)) < 1.5, ...
        'ECG priority %d drifted from target', k);
end

% Clustering check: consecutive critical packets should cluster
% (measured by run length of critical-state packets for EEG sensor 1)
s1_pri = pri([all_packets.sensor_id] == 1 & strcmp(typ, 'EEG'));
runs_c = 0; run = 0;
for k = 1:numel(s1_pri)
    if s1_pri(k) == 3
        run = run + 1;
    else
        if run > 0, runs_c = runs_c + 1; end
        run = 0;
    end
end
if run > 0, runs_c = runs_c + 1; end
fprintf('\nClustering check (EEG sensor 1):\n');
fprintf('  Critical packets: %d, in %d runs (avg run %.1f)\n', ...
    sum(s1_pri == 3), runs_c, sum(s1_pri == 3) / max(runs_c, 1));

fprintf('\nAll traffic checks passed.\n');