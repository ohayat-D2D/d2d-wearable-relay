function metrics = run_simulation(cfg, varargin)
% RUN_SIMULATION Packet-level simulation for D2D wearable relay networks.
%
% Revision fixes applied here:
%   R1-C2 : all energy accumulators guarded by t >= T_warm_s
%   C4    : per-attempt ARQ (replaces expected_tx) inside tx_direct,
%           tx_sr, tx_rg
%   C9    : per-packet critical latency vector (lat_crit) recorded and
%           returned as metrics.lat_crit (additive; sweeps unaffected).
%   R3-C11: 'anamuro' baseline added to select_from_candidates switch.
%   Fig8  : discovery event + candidate counters (n_disc_events,
%           n_disc_cand) recorded and returned.
% (C7, event-driven queue, is still open -- it needs a queue_model.m
% update; the drain below remains tick-quantised for now.)

P = config();
for k = 1:2:numel(varargin), P.(varargin{k}) = varargin{k+1}; end

P.w0 = [cfg.w_gamma, cfg.w_E, cfg.w_rho, cfg.w_D];
P.use_priority = cfg.use_priority;
if isfield(cfg,'alpha'), P.alpha = cfg.alpha; end
if isfield(cfg,'beta'),  P.beta  = cfg.beta;  end
if isfield(cfg,'chi'),   P.chi   = cfg.chi;   end
if isfield(cfg,'delta'), P.delta = cfg.delta; end

scheme = 'proposed'; if isfield(cfg,'scheme'), scheme = cfg.scheme; end
scale = 1.0; if isfield(cfg,'traffic_scale'), scale = cfg.traffic_scale; end
P.EEG.lambda = P.EEG.lambda * scale;
P.ECG.lambda = P.ECG.lambda * scale;
force_cache = isfield(cfg,'force_cache') && cfg.force_cache;

rng(cfg.seed, 'twister');
topo = topology('init', [], P);
ch = channel(P);
tr = traffic('init', [], topo, P);
q_relays = repmat(queue_model('init', [], P), 1, topo.n_relays);
cache = discovery('init', [], P, topo);
cur_relay = NaN(1, topo.n_sensors);

n_gen = 0; n_del = 0; n_crit_gen = 0; n_crit_del = 0; n_crit_ontime = 0;
lat_all = []; disc_lat = [];
lat_crit = [];                  % (C9) critical-packet latency vector
n_disc_events = 0; n_disc_cand = 0;   % (Fig 8) discovery event + candidate counters
% Energy accumulators -- ALL guarded by t >= T_warm_s below (R1-C2 fix).
E_sensor = 0; E_tx_total = 0; E_rx_total = 0; E_pr_total = 0;
E_dis_total = 0; E_idle_total = 0; E_relay = 0;
fwd = zeros(1, topo.n_relays);

dt = P.dt_s;
n_steps = round(P.T_sim_s / dt);
t = 0;

for step = 1:n_steps
    topo = topology('step', topo, P, dt);
    [pkts, tr] = traffic('advance', tr, P, t, t + dt);

    for k = 1:numel(pkts)
        pkt = pkts(k);
        pkt.bits = P.EEG.Ps;
        if strcmp(pkt.type, 'ECG'), pkt.bits = P.ECG.Ps; end
        sid = pkt.sensor_id;
        q_i = pkt.priority; if ~P.use_priority, q_i = 1; end

        if t >= P.T_warm_s
            n_gen = n_gen + 1;
            if pkt.priority == P.q_max, n_crit_gen = n_crit_gen + 1; end
        end

        if force_cache || strcmp(scheme, 'proposed')
         [need, ~] = discovery('check', cache, P, sid, q_i, cur_relay(sid), q_relays, t, topo, ch);
        else
            need = true;
        end
        did_disc = false;
        if need
            [cache, cand_run] = discovery('run', cache, P, sid, topo, ch, q_relays, t);
            did_disc = true;
            if t >= P.T_warm_s
                n_disc_events = n_disc_events + 1;
                n_disc_cand   = n_disc_cand + numel(cand_run);
            end
        end
        D_disc_ms = discovery('latency', cache, P, sid, did_disc);
        if t >= P.T_warm_s
            disc_lat(end+1) = D_disc_ms; %#ok<AGROW>
        end

        cand = discovery('get', cache, P, sid, t, q_i);
        sel_r = NaN;
        if ~isempty(cand) && ~strcmp(scheme, 'direct')
            sel_r = select_from_candidates(P, topo, ch, q_relays, sid, q_i, cand, scheme);
        end

        if isnan(sel_r)
            [ok, lat_ms, E_J] = tx_direct(P, topo, ch, sid, pkt.bits);
            if ok && t >= P.T_warm_s
                n_del = n_del + 1;
                lat_all(end+1) = lat_ms; %#ok<AGROW>
                if pkt.priority == P.q_max
                    n_crit_del = n_crit_del + 1;
                    lat_crit(end+1) = lat_ms;   % (C9) record critical-packet latency
                    if lat_ms <= P.D_deadline_ms, n_crit_ontime = n_crit_ontime + 1; end
                end
            end
        else
            [ok, lat_ms, E_J] = tx_sr(P, topo, ch, sid, sel_r, pkt.bits);
            if ok
                pkt.gen_s = t;
                pkt.enq_s = t + (D_disc_ms + lat_ms) / 1000;
                pkt.hop1_ms = D_disc_ms + lat_ms;
                q_relays(sel_r) = queue_model('enqueue', q_relays(sel_r), P, pkt);
                cur_relay(sid) = sel_r;
            end
        end

        % (R1-C2) energy on warm-up guard
        E_dis_step = (D_disc_ms/1000) * (P.P_dis_mW/1000);
        if t >= P.T_warm_s
            E_tx_total  = E_tx_total  + E_J;
            E_dis_total = E_dis_total + E_dis_step;
            E_sensor    = E_sensor    + E_J + E_dis_step;
        end
    end

       % (C7) event-driven drain: pop packets whose service_finish_s <= t
    for r = 1:topo.n_relays
        while true
            [pkt, q_relays(r)] = queue_model('dequeue_ready', q_relays(r), P, t);
            if isempty(pkt), break; end
            [ok, lat2_ms, E_J2, E_rx, E_pr] = tx_rg(P, topo, ch, r, pkt.bits);
            if t >= P.T_warm_s
                E_relay    = E_relay    + E_J2;
                E_rx_total = E_rx_total + E_rx;
                E_pr_total = E_pr_total + E_pr;
            end
            q_relays(r) = queue_model('consume_energy', q_relays(r), P, pkt.bits);
            if ok
                fwd(r) = fwd(r) + 1;
                % (C7) latency uses per-packet service_finish instead of tick time
                queue_wait_ms = (pkt.service_finish_s - pkt.enq_s) * 1000;
                total_ms = pkt.hop1_ms + queue_wait_ms + lat2_ms + P.D_gw_ms;
                if t >= P.T_warm_s
                    n_del = n_del + 1;
                    lat_all(end+1) = total_ms; %#ok<AGROW>
                    if pkt.priority == P.q_max
                        n_crit_del = n_crit_del + 1;
                        lat_crit(end+1) = total_ms;  % (C9) record critical-packet latency
                        if total_ms <= P.D_deadline_ms, n_crit_ontime = n_crit_ontime + 1; end
                    end
                end
            end
        end
    end

    % (R1-C2) idle energy on warm-up guard
    E_idle_step = (P.P_idle_mW/1000) * dt * topo.n_sensors;
    if t >= P.T_warm_s
        E_idle_total = E_idle_total + E_idle_step;
        E_sensor     = E_sensor     + E_idle_step;
    end
    t = t + dt;
end

metrics.pdr = 100 * n_del / max(n_gen, 1);
metrics.crit_pdr = 100 * n_crit_del / max(n_crit_gen, 1);
metrics.latency = mean(lat_all);
metrics.energy = 1000 * E_sensor / max(n_del, 1);
metrics.fairness = jain(fwd);
metrics.dsel = mean(disc_lat);
metrics.deadline_compliance = 100 * n_crit_ontime / max(n_crit_gen, 1);
metrics.n_gen = n_gen;
metrics.n_del = n_del;
metrics.E_relay = E_relay;
metrics.E_sensor = E_sensor;
metrics.E_tx = E_tx_total;
metrics.E_rx = E_rx_total;
metrics.E_pr = E_pr_total;
metrics.E_dis = E_dis_total;
metrics.E_idle = E_idle_total;
metrics.lat_crit = lat_crit;
metrics.n_disc_events = n_disc_events;
metrics.n_disc_cand   = n_disc_cand;
end

function sel_r = select_from_candidates(P, topo, ch, q_relays, sid, q_i, cand, scheme)
sp = topology('sensor_pos', topo, P, sid);
if strcmp(scheme, 'proposed')
    sel = selection('select', [], P, topo, ch, q_relays, sid, q_i, cand);
    sel_r = sel.selected;
    return;
end

% Baselines: apply the same priority-aware feasibility filters as proposed,
% then pick by single criterion. This makes "identical conditions" true.
P_i = (q_i - 1) / max(P.q_max - 1, 1);
gamma_min = P.gamma_min0_dB + P.Delta_gamma_dB * P_i;
D_max     = P.D_max0_ms    - P.Delta_D_ms   * P_i;
gw_pos    = [P.gateway_pos, P.relay_z];

best_score = -Inf; sel_r = NaN;
for r = cand
    d_m = norm(topo.relays(r,:) - sp);
    if d_m > P.d_max_m, continue; end

    % sensor-relay SINR
    sh = topology('shadow', topo, P, sid, topo.relays(r,:));
    PL = ch.pl_sr(d_m) + sh;
    if isfield(P,'use_interference') && P.use_interference
        I = sample_interference(P, sp, ch.pl_sr, P.P_tx_sensor_dBm);
    else
        I = -Inf;
    end
    gamma_dB = ch.sinr_db(P.P_tx_sensor_dBm, PL, I, P.BW_sr);
    if gamma_dB < gamma_min, continue; end

    % energy, load, delay
    if q_relays(r).E_residual < P.E_min_J, continue; end
    if queue_model('load', q_relays(r), P) > P.rho_max, continue; end
    if queue_model('delay_estimate', q_relays(r), P) > D_max, continue; end

    % relay-gateway feasibility
    d_rg = norm(gw_pos - topo.relays(r,:));
    PL_rg = ch.pl_rg(d_rg);
    if isfield(P,'use_interference') && P.use_interference
        I_rg = sample_interference(P, gw_pos, ch.pl_rg, P.P_tx_relay_dBm);
    else
        I_rg = -Inf;
    end
    gamma_rg = ch.sinr_db(P.P_tx_relay_dBm, PL_rg, I_rg, P.BW_rg);
    if gamma_rg < P.gamma_min0_dB, continue; end

    % criterion (single, per-scheme)
    switch scheme
        case 'nearest', score = -d_m;
        case 'max_csi', score = gamma_dB;
        case 'energy',  score = q_relays(r).E_residual;
        case 'anamuro'
            % Anamuro [R28]-adapted: distance-dominant with energy secondary
            score = 0.7 * (1 - d_m / P.d_max_m) + 0.3 * (q_relays(r).E_residual / P.E_max_J);
        otherwise,      score = -Inf;
    end
    if score > best_score, best_score = score; sel_r = r; end
end
end

function [ok, lat_ms, E_J] = tx_direct(P, topo, ch, sid, pkt_bits)
sp = topology('sensor_pos', topo, P, sid);
gp = [P.gateway_pos, P.relay_z];
d = norm(gp - sp);
sh = topology('shadow', topo, P, sid, gp);
PL = ch.pl_dir(d) + sh + P.penetration_dB;
I = sample_interference(P, sp, ch.pl_dir, P.P_tx_sensor_dBm);
g_dB = ch.sinr_db(P.P_tx_sensor_dBm, PL, I, P.BW_sr);
per = phy('per', g_dB, P, pkt_bits);
% (C4) packet-level ARQ: up to N_ret+1 attempts, each drawn independently
attempts = 0; ok = false;
for a = 1:(P.N_ret + 1)
    attempts = attempts + 1;
    if rand() > per, ok = true; break; end
end
T_tx_s = pkt_bits / P.BW_sr;
E_J = (10^(P.P_tx_sensor_dBm/10)/1000) * T_tx_s * attempts;
lat_ms = attempts * T_tx_s * 1000 + P.D_gw_ms;
end

function [ok, lat_ms, E_J] = tx_sr(P, topo, ch, sid, rid, pkt_bits)
sp = topology('sensor_pos', topo, P, sid);
rp = topo.relays(rid,:);
d = norm(rp - sp);
sh = topology('shadow', topo, P, sid, rp);
PL = ch.pl_sr(d) + sh;
I = sample_interference(P, rp, ch.pl_sr, P.P_tx_sensor_dBm);
g_dB = ch.sinr_db(P.P_tx_sensor_dBm, PL, I, P.BW_sr);
per = phy('per', g_dB, P, pkt_bits);
% (C4) packet-level ARQ
attempts = 0; ok = false;
for a = 1:(P.N_ret + 1)
    attempts = attempts + 1;
    if rand() > per, ok = true; break; end
end
T_tx_s = pkt_bits / P.BW_sr;
E_J = (10^(P.P_tx_sensor_dBm/10)/1000) * T_tx_s * attempts;
lat_ms = attempts * T_tx_s * 1000;
end

function [ok, lat_ms, E_J, E_rx, E_pr] = tx_rg(P, topo, ch, rid, pkt_bits)
rp = topo.relays(rid,:);
gp = [P.gateway_pos, P.relay_z];
d = norm(gp - rp);
PL = ch.pl_rg(d);
I = sample_interference(P, gp, ch.pl_rg, P.P_tx_relay_dBm);
g_dB = ch.sinr_db(P.P_tx_relay_dBm, PL, I, P.BW_rg);
per = phy('per', g_dB, P, pkt_bits);
% (C4) packet-level ARQ
attempts = 0; ok = false;
for a = 1:(P.N_ret + 1)
    attempts = attempts + 1;
    if rand() > per, ok = true; break; end
end
T_rx_s = pkt_bits / P.BW_sr;
T_tx_s = pkt_bits / P.BW_rg;
% E_rx and E_pr are once per packet (they occurred at sensor->relay hop
% and decode). Only E_tx scales with attempts -- matches the original
% semantics where only E_tx had * etx.
E_rx = (P.P_rx_mW/1000) * T_rx_s;
E_pr = (P.P_pr_mW/1000) * P.T_pr_s;
E_tx = (10^(P.P_tx_relay_dBm/10)/1000) * T_tx_s * attempts;
E_J = E_rx + E_pr + E_tx;
lat_ms = attempts * T_tx_s * 1000;
end

function I_dBm = sample_interference(P, rx_pos, pl_fn, Ptx_dBm)
n_I = P.interference_n_I; eta = P.interference_eta; I_mW = 0;
for k = 1:n_I
    tx = [rand()*P.ward(1), rand()*P.ward(2), P.relay_z];
    d = max(norm(tx - rx_pos), 2.0);
    I_mW = I_mW + eta * 10^((Ptx_dBm - pl_fn(d))/10);
end
I_dBm = 10*log10(max(I_mW, realmin));
end

function J = jain(c)
if sum(c) == 0, J = NaN; return; end
J = sum(c)^2 / (numel(c) * sum(c.^2));
end