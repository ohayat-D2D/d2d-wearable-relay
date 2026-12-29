function varargout = topology(action, topo, P, varargin)
% TOPOLOGY Topology init, mobility step, sensor geometry, body shadowing.
switch action
    case 'init'
        varargout{1} = init_topology(P);
    case 'step'
        varargout{1} = step_topology(topo, P, varargin{1});
    case 'sensor_pos'
        varargout{1} = get_sensor_position(topo, varargin{1});
    case 'shadow'
        varargout{1} = body_shadowing(topo, P, varargin{1}, varargin{2});
    otherwise
        error('Unknown topology action: %s', action);
end
end

function topo = init_topology(P)
saved_rng = rng;
if isfield(P, 'topo_seed') && ~isempty(P.topo_seed)
    rng(P.topo_seed, 'twister');
else
    rng(20260101, 'twister');   % default: fixed topology
end

ward_area = prod(P.ward);
rate = P.lambda_R;
if isfield(P, 'n_relays_expected') && ~isempty(P.n_relays_expected)
    rate = P.n_relays_expected / ward_area;
end
n_r = max(poissrnd(rate * ward_area), 1);
topo.n_relays = n_r;
topo.relays = [rand(n_r, 2) .* P.ward, P.relay_z * ones(n_r, 1)];

n_per_row = 5;
bed_spacing_x = P.ward(1) / (n_per_row + 1);
bed_spacing_y = P.ward(2) / 3;
topo.patient_pos = zeros(P.N_patients, 3);
for i = 1:P.N_patients
    row = ceil(i / n_per_row);
    col = mod(i - 1, n_per_row) + 1;
    topo.patient_pos(i, :) = [col * bed_spacing_x, row * bed_spacing_y, P.bed_center_z];
end
topo.patient_heading = zeros(P.N_patients, 1);

if strcmp(P.mobility.mode, 'static')
    topo.patient_pause = Inf(P.N_patients, 1);
else
    topo.patient_pause = 0.5 + 2.0 * rand(P.N_patients, 1);
end
topo.patient_speed = zeros(P.N_patients, 1);
topo.patient_target = topo.patient_pos(:, 1:2);

n_sensors = P.N_patients * (P.EEG_per_patient + P.ECG_per_patient);
topo.n_sensors = n_sensors;
topo.sensors = struct('patient_id', {}, 'type', {}, 'body_pos', {});
s_idx = 0;
for i = 1:P.N_patients
    for j = 1:P.EEG_per_patient
        s_idx = s_idx + 1;
        topo.sensors(s_idx).patient_id = i;
        topo.sensors(s_idx).type = 'EEG';
        topo.sensors(s_idx).body_pos = P.EEG_body_positions(j, :);
    end
    for j = 1:P.ECG_per_patient
        s_idx = s_idx + 1;
        topo.sensors(s_idx).patient_id = i;
        topo.sensors(s_idx).type = 'ECG';
        topo.sensors(s_idx).body_pos = P.ECG_body_positions(j, :);
    end
end
topo.t = 0;
rng(saved_rng);
end

function topo = step_topology(topo, P, dt)
for i = 1:P.N_patients
    if topo.patient_pause(i) > 0
        topo.patient_pause(i) = topo.patient_pause(i) - dt;
        if topo.patient_pause(i) <= 0 && ~strcmp(P.mobility.mode, 'static')
            m = P.mobility.waypoint_margin;
            topo.patient_target(i, :) = [m + rand()*(P.ward(1)-2*m), m + rand()*(P.ward(2)-2*m)];
            topo.patient_speed(i) = P.mobility.speed_range(1) + rand()*diff(P.mobility.speed_range);
        end
    else
        delta = topo.patient_target(i, :) - topo.patient_pos(i, 1:2);
        dist = norm(delta);
        step = topo.patient_speed(i) * dt;
        if dist <= step && dist > 0
            topo.patient_pos(i, 1:2) = topo.patient_target(i, :);
            topo.patient_speed(i) = 0;
            if strcmp(P.mobility.mode, 'static')
                topo.patient_pause(i) = Inf;
            else
                topo.patient_pause(i) = P.mobility.pause_range(1) + rand()*diff(P.mobility.pause_range);
            end
        elseif dist > 0
            topo.patient_pos(i, 1:2) = topo.patient_pos(i, 1:2) + step * delta / dist;
            topo.patient_heading(i) = atan2(delta(1), delta(2));
        end
    end
end
topo.t = topo.t + dt;
end

function pos = get_sensor_position(topo, s_idx)
s = topo.sensors(s_idx);
pc = topo.patient_pos(s.patient_id, :);
h = topo.patient_heading(s.patient_id);
u_lat  = [ cos(h); -sin(h); 0];
u_long = [ sin(h);  cos(h); 0];
u_ant  = [ 0; 0; 1];
pos = pc(:) + s.body_pos(1)*u_lat + s.body_pos(2)*u_long + s.body_pos(3)*u_ant;
pos = pos(:)';
end

function shadow_dB = body_shadowing(topo, P, s_idx, relay_pos)
sensor_pos = get_sensor_position(topo, s_idx);
pc = topo.patient_pos(topo.sensors(s_idx).patient_id, :);
h = topo.patient_heading(topo.sensors(s_idx).patient_id);

u_lat  = [ cos(h); -sin(h); 0];
u_long = [ sin(h);  cos(h); 0];
u_ant  = [ 0; 0; 1];

v_s = sensor_pos(:) - pc(:);
v_r = relay_pos(:) - pc(:);
s_b = [v_s'*u_lat; v_s'*u_long; v_s'*u_ant];
r_b = [v_r'*u_lat; v_r'*u_long; v_r'*u_ant];

a = P.body.a; b = P.body.b; c = P.body.c;
s_n = [s_b(1)/a; s_b(2)/c; s_b(3)/b];
r_n = [r_b(1)/a; r_b(2)/c; r_b(3)/b];
d = r_n - s_n;
L2 = sum(d.^2);
if L2 < 1e-12, shadow_dB = 0; return; end

bb = 2 * (s_n' * d);
cc = sum(s_n.^2) - 1;
disc = bb^2 - 4 * L2 * cc;
if disc <= 0, shadow_dB = 0; return; end

sq = sqrt(disc);
t1c = max(0, min(1, (-bb - sq) / (2*L2)));
t2c = max(0, min(1, (-bb + sq) / (2*L2)));
if t2c <= t1c, shadow_dB = 0; return; end

seg_world = (t2c - t1c) * norm(relay_pos(:) - sensor_pos(:));
frac = min(1, seg_world / P.shadow_transition_m);
shadow_dB = P.X_BS_max_dB * frac;
end