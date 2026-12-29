function varargout = selection(action, ~, P, varargin)
% SELECTION Feasibility, priority-adaptive weights, utility, and argmax.
% Revision fixes:
%   C8 : relay-to-gateway feasibility check added before ranking
%        (sensor-to-relay check was already present).
switch action
    case 'select',     varargout{1} = select_relay(varargin{:}, P);
    case 'thresholds', [varargout{1}, varargout{2}] = priority_thresholds(varargin{1}, P);
    case 'weights',    varargout{1} = priority_weights(varargin{1}, P);
    otherwise,         error('Unknown selection action: %s', action);
end
end

function [gamma_min, D_max] = priority_thresholds(P_i, P)
gamma_min = P.gamma_min0_dB + P.Delta_gamma_dB * P_i;
D_max     = P.D_max0_ms    - P.Delta_D_ms   * P_i;
end

function w = priority_weights(P_i, P)
w_raw = [P.w0(1) + P.alpha*P_i, P.w0(2) - P.chi*P_i, ...
         P.w0(3) - P.delta*P_i, P.w0(4) + P.beta*P_i];
w_raw = max(w_raw, 0);
s = sum(w_raw);
if s <= 0, w = ones(1,4)/4; else, w = w_raw/s; end
end

function sel = select_relay(topo, ch, q, sensor_id, q_i, cand_ids, P)
if nargin < 7
    P = cand_ids;
    cand_ids = 1:topo.n_relays;
end
P_i = (q_i - 1) / max(P.q_max - 1, 1);
[gamma_min, D_max] = priority_thresholds(P_i, P);
w = priority_weights(P_i, P);
sensor_pos = topology('sensor_pos', topo, P, sensor_id);
gw_pos     = [P.gateway_pos, P.relay_z];

feasible = []; gam = []; Eres = []; rho = []; Drel = [];
for r = cand_ids
    d_m = norm(topo.relays(r,:) - sensor_pos);
    if d_m > P.d_max_m, continue; end
    shadow_dB = topology('shadow', topo, P, sensor_id, topo.relays(r,:));
    PL = ch.pl_sr(d_m) + shadow_dB;
    if isfield(P, 'use_interference') && P.use_interference
        I_dBm = sample_interference_local(P, sensor_pos, ch.pl_sr, P.P_tx_sensor_dBm);
    else
        I_dBm = -Inf;
    end
    gamma_dB = ch.sinr_db(P.P_tx_sensor_dBm, PL, I_dBm, P.BW_sr);
    if gamma_dB < gamma_min || q(r).E_residual < P.E_min_J, continue; end
    rho_r = queue_model('load', q(r), P);
    if rho_r > P.rho_max, continue; end
    D_r = queue_model('delay_estimate', q(r), P);
    if D_r > D_max, continue; end

    % (C8) relay-to-gateway feasibility check
    d_rg = norm(gw_pos - topo.relays(r,:));
    PL_rg = ch.pl_rg(d_rg);
    if isfield(P,'use_interference') && P.use_interference
        I_rg = sample_interference_local(P, gw_pos, ch.pl_rg, P.P_tx_relay_dBm);
    else
        I_rg = -Inf;
    end
    gamma_rg_dB = ch.sinr_db(P.P_tx_relay_dBm, PL_rg, I_rg, P.BW_rg);
    if gamma_rg_dB < P.gamma_min0_dB, continue; end   % baseline threshold

    feasible(end+1) = r; %#ok<AGROW>
    gam(end+1)      = gamma_dB; %#ok<AGROW>
    Eres(end+1)     = q(r).E_residual; %#ok<AGROW>
    rho(end+1)      = rho_r; %#ok<AGROW>
    Drel(end+1)     = D_r; %#ok<AGROW>
end

sel.P_i = P_i; sel.weights = w; sel.gamma_min = gamma_min; sel.D_max = D_max;
sel.feasible = feasible; sel.n_feasible = numel(feasible);
if isempty(feasible)
    sel.selected = NaN; sel.D_est_ms = NaN; sel.utilities = [];
    return;
end
g_hat = max(0, min(1, (gam - gamma_min) / max(P.gamma_max_dB - gamma_min, eps)));
E_hat = max(0, min(1, (Eres - P.E_min_J) / max(P.E_max_J - P.E_min_J, eps)));
r_hat = max(0, min(1, 1 - rho / P.rho_max));
D_hat = max(0, min(1, 1 - Drel / D_max));
U = w(1)*g_hat + w(2)*E_hat + w(3)*r_hat + w(4)*D_hat;
sel.utilities = U;
[~, best] = max(U);
sel.selected  = feasible(best);
sel.D_est_ms  = Drel(best);
end

function I_dBm = sample_interference_local(P, rx_pos, pl_fn, Ptx_dBm)
n_I = P.interference_n_I; eta = P.interference_eta; I_mW = 0;
for k = 1:n_I
    tx = [rand()*P.ward(1), rand()*P.ward(2), P.relay_z];
    d  = max(norm(tx - rx_pos), 2.0);
    I_mW = I_mW + eta * 10^((Ptx_dBm - pl_fn(d))/10);
end
I_dBm = 10*log10(max(I_mW, realmin));
end