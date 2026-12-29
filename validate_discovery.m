% validate_discovery.m
P = config();
rng(42);
topo = topology('init', [], P);
ch   = channel(P);

q_relays = repmat(queue_model('init', [], P), 1, topo.n_relays);
cache    = discovery('init', [], P, topo);

sensor_id    = 1;
current_relay = NaN;

fprintf('\n=== Initial state: empty cache ===\n');
[needs, why] = discovery('check', cache, P, sensor_id, 1, current_relay, q_relays, 0);
fprintf('  needs=%d, reason=%s\n', needs, why);
assert(needs && strcmp(why, 'empty'));

fprintf('\n=== Run discovery ===\n');
[cache, cand] = discovery('run', cache, P, sensor_id, topo, ch, q_relays, 0);
fprintf('  Candidates within d_max: %d\n', numel(cand));
assert(~isempty(cand));

fprintf('\n=== Immediately after discovery (cache fresh) ===\n');
[needs, why] = discovery('check', cache, P, sensor_id, 1, NaN, q_relays, 0.5);
fprintf('  Routine @ 0.5s: needs=%d, reason="%s"\n', needs, why);
assert(~needs);

fprintf('\n=== T_cache expiration (routine) ===\n');
for t_test = [4.5, 5.5]
    [needs, why] = discovery('check', cache, P, sensor_id, 1, NaN, q_relays, t_test);
    fprintf('  Routine @ %.1fs: needs=%d, reason="%s"\n', t_test, needs, why);
end
[needs,~] = discovery('check', cache, P, sensor_id, 1, NaN, q_relays, 5.5);
assert(needs, 'Routine should trigger discovery after T_cache');

fprintf('\n=== T_critical expiration (critical) ===\n');
for t_test = [0.5, 1.5]
    [needs, why] = discovery('check', cache, P, sensor_id, 3, NaN, q_relays, t_test);
    fprintf('  Critical @ %.1fs: needs=%d, reason="%s"\n', t_test, needs, why);
end
[needs,~] = discovery('check', cache, P, sensor_id, 3, NaN, q_relays, 1.5);
assert(needs, 'Critical should trigger discovery after T_critical');

fprintf('\n=== Relay-state trigger: low energy ===\n');
[cache, cand] = discovery('run', cache, P, sensor_id, topo, ch, q_relays, 10);
q_relays(cand(1)).E_residual = 0.1;   % below E_min_J
[needs, why] = discovery('check', cache, P, sensor_id, 1, cand(1), q_relays, 10.5);
fprintf('  Current relay energy low: needs=%d, reason="%s"\n', needs, why);
assert(needs && strcmp(why, 'relay_low_energy'));

fprintf('\n=== Relay-state trigger: overloaded ===\n');
q_relays(cand(1)).E_residual = 10;
for k = 1:90
    q_relays(cand(1)) = queue_model('enqueue', q_relays(cand(1)), P, ...
        struct('priority', 1, 'arrival_s', 0, 'type', 'EEG', 'sensor_id', 1));
end
[needs, why] = discovery('check', cache, P, sensor_id, 1, cand(1), q_relays, 10.5);
fprintf('  Current relay overloaded: needs=%d, reason="%s"\n', needs, why);
assert(needs && strcmp(why, 'relay_overloaded'));

fprintf('\n=== Discovery latency (hit vs miss) ===\n');
T_hit  = discovery('latency', cache, P, sensor_id, 1, false);
T_miss = discovery('latency', cache, P, sensor_id, 1, true);
fprintf('  Hit:  %.2f ms\n', T_hit);
fprintf('  Miss: %.2f ms (n_cand=%d)\n', T_miss, numel(cand));
assert(T_miss > T_hit * 10, 'Miss latency should be much larger than hit');

fprintf('\n=== Cache statistics ===\n');
fprintf('  Hits: %d, Misses: %d\n', cache.n_hits, cache.n_misses);

fprintf('\nAll discovery checks passed.\n');