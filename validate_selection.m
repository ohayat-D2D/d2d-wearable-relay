% validate_selection.m
P = config();
rng(42);
topo = topology('init', [], P);
ch   = channel(P);

% Init all relay queues
q = repmat(queue_model('init', [], P), 1, topo.n_relays);

fprintf('\n=== Priority thresholds (Eq. 15) ===\n');
fprintf('  q_i  P_i    gamma_min   D_max\n');
for q_i = 1:3
    P_i = (q_i - 1) / (P.q_max - 1);
    [g, D] = selection('thresholds', [], P, P_i);
    fprintf('  %d   %.2f    %5.1f dB    %5.1f ms\n', q_i, P_i, g, D);
end

fprintf('\n=== Priority weights (Eqs. 19-21) ===\n');
fprintf('  q_i   w_gamma  w_E     w_rho   w_D     sum\n');
for q_i = 1:3
    P_i = (q_i - 1) / (P.q_max - 1);
    w = selection('weights', [], P, P_i);
    fprintf('  %d    %.3f    %.3f   %.3f   %.3f   %.3f\n', ...
        q_i, w(1), w(2), w(3), w(4), sum(w));
end

% ---- Selection test: 5 packets of each priority ----
fprintf('\n=== Selection results (5 packets per priority) ===\n');
for q_i = 1:3
    P_i = (q_i - 1) / (P.q_max - 1);
    chosen = zeros(1, 5);
    for k = 1:5
        s = selection('select', [], P, topo, ch, q, k, q_i);
        chosen(k) = s.selected;
    end
    fprintf('  q_i = %d (P_i = %.2f): relays %s\n', q_i, P_i, mat2str(chosen));
end
% ---- Queue behaviour test ----
fprintf('\n=== Queue load and delay (relay 1) ===\n');
fprintf('  n_crit  n_route  load   D_est\n');
for n = 0:3
    q2 = queue_model('init', [], P);
    for k = 1:n
        q2 = queue_model('enqueue', q2, P, ...
            struct('priority', 3, 'arrival_s', 0, 'type', 'EEG', 'sensor_id', 1));
    end
    for k = 1:n
        q2 = queue_model('enqueue', q2, P, ...
            struct('priority', 1, 'arrival_s', 0, 'type', 'EEG', 'sensor_id', 1));
    end
    fprintf('  %d       %d        %.3f  %.1f\n', ...
        numel(q2.critical), numel(q2.routine), ...
        queue_model('load', q2, P), ...
        queue_model('delay_estimate', q2, P));
end

% ---- Strict priority check ----
q3 = queue_model('init', [], P);
for k = 1:3
    q3 = queue_model('enqueue', q3, P, ...
        struct('priority', 1, 'arrival_s', 0, 'type', 'EEG', 'sensor_id', 1));
end
for k = 1:2
    q3 = queue_model('enqueue', q3, P, ...
        struct('priority', 3, 'arrival_s', 0, 'type', 'EEG', 'sensor_id', 1));
end
order = zeros(1, 5);
for k = 1:5
    [pkt, q3] = queue_model('dequeue', q3, P);
    order(k) = pkt.priority;
end
fprintf('\nDequeue order (5 packets): %s\n', mat2str(order));
assert(isequal(order, [3 3 1 1 1]), ...
    'Strict priority failed: critical must dequeue first.');

% ---- Energy consumption ----
q4 = queue_model('init', [], P);
E0 = q4.E_residual;
for k = 1:100
    q4 = queue_model('consume_energy', q4, P);
end
fprintf('\nEnergy after 100 forwards: %.4f J (consumed %.2e J)\n', ...
    q4.E_residual, E0 - q4.E_residual);

fprintf('\nAll selection checks passed.\n');