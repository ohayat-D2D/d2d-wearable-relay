% validate_topology.m
P = config();
rng(20260101);

% ---- Initial topology ----
topo = topology('init', [], P);

fprintf('\n=== Topology initialised ===\n');
fprintf('Relays (HPPP):  %d\n', topo.n_relays);
fprintf('Patients:       %d\n', P.N_patients);
fprintf('Sensors:        %d\n', topo.n_sensors);

% HPPP check: relay density
assert(topo.n_relays > 0, 'No relays placed');
fprintf('Relay density (measured): %.4f / m^2\n', ...
    topo.n_relays / prod(P.ward));

% ---- Sensor position sanity ----
fprintf('\n=== Sensor positions (patient 1) ===\n');
for s_idx = 1:(P.EEG_per_patient + P.ECG_per_patient)
    pos = topology('sensor_pos', topo, P, s_idx);
    fprintf('  %-4s [%6.3f, %6.3f, %6.3f]\n', ...
        topo.sensors(s_idx).type, pos(1), pos(2), pos(3));
end

% ---- Shadowing: LOS vs blocked ----
% Take patient 1, sensor 1. Place a relay in front of the chest
% (should be LOS, ~0 dB) and behind the back (should be shadowed).
s_idx = 1;
p1 = topo.patient_pos(1, :);
relay_front = p1 + [0, 0, +2.0];   % 2 m above chest -> LOS
relay_back  = p1 + [0, 0, -0.5];   % 0.5 m below body -> blocked
sh_front = topology('shadow', topo, P, s_idx, relay_front);
sh_back  = topology('shadow', topo, P, s_idx, relay_back);
fprintf('\n=== Shadowing test (sensor 1) ===\n');
fprintf('  Relay in front (z+2.0):  %.2f dB\n', sh_front);
fprintf('  Relay behind  (z-0.5):   %.2f dB\n', sh_back);

if sh_front > 2
    warning('Front relay should be LOS, got %.2f dB', sh_front);
end
if sh_back < 5
    warning('Back relay should be shadowed, got %.2f dB', sh_back);
end

% ---- Mobility step test ----
fprintf('\n=== Mobility (20 steps, walking) ===\n');
P.mobility.mode = 'walking';
P.mobility.speed_range = [0.5 1.0];
P.mobility.pause_range = [3 10];
topo = topology('init', [], P);
p0 = topo.patient_pos(1, 1:2);
for k = 1:20
    topo = topology('step', topo, P, 1.0);
end
p1 = topo.patient_pos(1, 1:2);
fprintf('  Start:       [%.2f %.2f]\n', p0);
fprintf('  After 20 s:  [%.2f %.2f]\n', p1);
fprintf('  Displacement: %.2f m\n', norm(p1 - p0));
assert(norm(p1 - p0) > 0.1, 'Patient did not move in 20 s');
assert(norm(p1 - p0) < 25,  'Patient moved too far');