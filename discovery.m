function varargout = discovery(action, cache, P, varargin)
% DISCOVERY Per-sensor relay cache, trigger logic, and discovery latency.
% Revision fixes:
%   C9 : check_trigger now also invalidates on link distance > d_max,
%        sensor-relay SINR < priority threshold, or relay-gateway SINR
%        < baseline threshold.  Requires topo and ch arguments.
switch action
    case 'init',    varargout{1} = init_cache(topo_or_P(varargin{1}));
    case 'check',   [varargout{1}, varargout{2}] = check_trigger(cache, P, varargin{:});
    case 'run',     [varargout{1}, varargout{2}] = run_discovery(cache, P, varargin{:});
    case 'get',     varargout{1} = get_candidates(cache, P, varargin{:});
    case 'latency', varargout{1} = packet_latency(cache, P, varargin{:});
    otherwise,      error('Unknown discovery action: %s', action);
end
end

function n = topo_or_P(topo)
n = topo.n_sensors;
end

function cache = init_cache(n)
cache.sensor(n).entries = [];
cache.sensor(n).timestamp = -Inf;
for i = 1:n
    cache.sensor(i).entries = [];
    cache.sensor(i).timestamp = -Inf;
end
cache.n_hits = 0;
cache.n_misses = 0;
end

function [needs, reason] = check_trigger(cache, P, sensor_id, q_i, ...
        current_relay, q_relays, t_now, topo, ch)
% (C9) additional link-level invalidation: distance, SINR, relay-gateway.
c = cache.sensor(sensor_id);
age = t_now - c.timestamp;
if isempty(c.entries), needs = true; reason = 'empty'; return; end
if q_i == P.q_max && age > P.T_critical_s, needs = true; reason = 'stale_critical'; return; end
if q_i <  P.q_max && age > P.T_cache_s,    needs = true; reason = 'stale'; return; end

% (C4-R3) periodic-only cache mode: skip context triggers, keep age triggers
if isfield(P, 'periodic_only_cache') && P.periodic_only_cache
    needs = false; reason = '';
    return;
end

if ~isnan(current_relay) && current_relay > 0
    qr = q_relays(current_relay);
    if qr.E_residual < P.E_min_J, needs = true; reason = 'relay_low_energy'; return; end
    if queue_model('load', qr, P) > P.rho_max, needs = true; reason = 'relay_overloaded'; return; end
    if ~ismember(current_relay, c.entries), needs = true; reason = 'relay_not_cached'; return; end

    % (C9) link-level checks
    if nargin >= 9 && ~isempty(topo) && ~isempty(ch)
        sensor_pos = topology('sensor_pos', topo, P, sensor_id);
        relay_pos  = topo.relays(current_relay, :);
        d_m = norm(relay_pos - sensor_pos);
        if d_m > P.d_max_m, needs = true; reason = 'relay_out_of_range'; return; end

        shadow_dB = topology('shadow', topo, P, sensor_id, relay_pos);
        PL        = ch.pl_sr(d_m) + shadow_dB;
        if isfield(P,'use_interference') && P.use_interference
            I_dBm = sample_interference_disc(P, sensor_pos, ch.pl_sr, P.P_tx_sensor_dBm);
        else
            I_dBm = -Inf;
        end
        gamma_dB = ch.sinr_db(P.P_tx_sensor_dBm, PL, I_dBm, P.BW_sr);
        P_i      = (q_i - 1) / max(P.q_max - 1, 1);
        gamma_min = P.gamma_min0_dB + P.Delta_gamma_dB * P_i;
        if gamma_dB < gamma_min, needs = true; reason = 'link_degraded'; return; end

        gw_pos = [P.gateway_pos, P.relay_z];
        d_rg   = norm(gw_pos - relay_pos);
        PL_rg  = ch.pl_rg(d_rg);
        if isfield(P,'use_interference') && P.use_interference
            I_rg = sample_interference_disc(P, gw_pos, ch.pl_rg, P.P_tx_relay_dBm);
        else
            I_rg = -Inf;
        end
        gamma_rg_dB = ch.sinr_db(P.P_tx_relay_dBm, PL_rg, I_rg, P.BW_rg);
        if gamma_rg_dB < P.gamma_min0_dB, needs = true; reason = 'relay_cannot_reach_gw'; return; end
    end
end

needs = false; reason = '';
end

function I_dBm = sample_interference_disc(P, rx_pos, pl_fn, Ptx_dBm)
n_I = P.interference_n_I; eta = P.interference_eta; I_mW = 0;
for k = 1:n_I
    tx = [rand()*P.ward(1), rand()*P.ward(2), P.relay_z];
    d  = max(norm(tx - rx_pos), 2.0);
    I_mW = I_mW + eta * 10^((Ptx_dBm - pl_fn(d))/10);
end
I_dBm = 10*log10(max(I_mW, realmin));
end

function [cache, candidates] = run_discovery(cache, P, sensor_id, topo, ~, ~, t_now)
sensor_pos = topology('sensor_pos', topo, P, sensor_id);
candidates = [];
for r = 1:topo.n_relays
    if norm(topo.relays(r,:) - sensor_pos) <= P.d_max_m
        candidates(end+1) = r; %#ok<AGROW>
    end
end
cache.sensor(sensor_id).entries = candidates;
cache.sensor(sensor_id).timestamp = t_now;
cache.n_misses = cache.n_misses + 1;
end

function candidates = get_candidates(cache, P, sensor_id, t_now, q_i)
c = cache.sensor(sensor_id);
age = t_now - c.timestamp;
if q_i == P.q_max, valid = age <= P.T_critical_s; else, valid = age <= P.T_cache_s; end
if valid && ~isempty(c.entries)
    candidates = c.entries;
    cache.n_hits = cache.n_hits + 1;
else
    candidates = [];
end
end

function T_ms = packet_latency(cache, P, ~, did_discover)
if did_discover
    n_cand = numel(cache.sensor(1).entries);
    T_ms = P.T_discovery_beacon_s*1000*P.n_discovery_beacons ...
           + P.T_response_s*1000*n_cand + P.D_disc_miss_ms;
else
    T_ms = P.D_disc_hit_ms;
end
end