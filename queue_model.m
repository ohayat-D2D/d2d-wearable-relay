function varargout = queue_model(action, q, P, varargin)
% QUEUE_MODEL Three-queue strict-priority relay state (critical, elevated, routine).
% Revision fixes:
%   C6 : buffer capacity enforced on enqueue; overflow drops counted
%   C7 : service rate = 1/P.relay_service_pps used for per-packet service
%        scheduling (pkt.service_start_s / pkt.service_finish_s) and for
%        the delay estimate.  Dequeue-with-readiness accepts t_now so the
%        simulator only pops packets whose service is complete.
switch action
    case 'init'
        varargout{1} = init_queues(P);
    case 'enqueue'
        varargout{1} = enqueue(q, varargin{1}, P);
    case 'dequeue'                     % legacy: pops by priority, no timing check
        [varargout{1}, varargout{2}] = dequeue(q);
    case 'dequeue_ready'               % (C7) pops only if service_finish <= t_now
        [varargout{1}, varargout{2}] = dequeue_ready(q, varargin{1}, P);
    case 'load'
        varargout{1} = load_of(q, P);
    case 'delay_estimate'
        varargout{1} = delay_estimate(q, P);
    case 'consume_energy'
        pkt_bits = P.EEG.Ps;
        if numel(varargin) >= 1 && ~isempty(varargin{1})
            pkt_bits = varargin{1};
        end
        varargout{1} = consume_energy(q, P, pkt_bits);
    otherwise
        error('Unknown queue action: %s', action);
end
end

function q = init_queues(P)
q.critical = {};
q.elevated = {};
q.routine  = {};
q.E_residual = P.E_initial_J;
q.service_end_s = 0;   % (C7) earliest time at which next packet can start service
q.n_overflow = 0;      % (C6) count of buffer-overflow drops
end

function q = enqueue(q, pkt, P)
% (C6) buffer-capacity enforcement
if total_queued(q) >= P.buffer_capacity
    q.n_overflow = q.n_overflow + 1;
    return;
end
% (C7) per-packet service schedule at the configured service rate
service_time_s = 1 / P.relay_service_pps;
if q.service_end_s <= pkt.gen_s
    pkt.service_start_s = pkt.gen_s;
else
    pkt.service_start_s = q.service_end_s;
end
pkt.service_finish_s = pkt.service_start_s + service_time_s;
q.service_end_s      = pkt.service_finish_s;

if pkt.priority >= P.q_max
    q.critical{end+1} = pkt;
elseif pkt.priority == 2
    q.elevated{end+1} = pkt;
else
    q.routine{end+1} = pkt;
end
end

function [pkt, q] = dequeue(q)
% legacy dequeue: pops highest-priority, no timing check (kept for compat)
if ~isempty(q.critical)
    pkt = q.critical{1}; q.critical(1) = [];
elseif ~isempty(q.elevated)
    pkt = q.elevated{1}; q.elevated(1) = [];
elseif ~isempty(q.routine)
    pkt = q.routine{1}; q.routine(1) = [];
else
    pkt = [];
end
end

function [pkt, q] = dequeue_ready(q, t_now, P) %#ok<INUSD>
% (C7) highest-priority packet whose scheduled service has completed
if ~isempty(q.critical) && q.critical{1}.service_finish_s <= t_now
    pkt = q.critical{1}; q.critical(1) = [];
elseif ~isempty(q.elevated) && q.elevated{1}.service_finish_s <= t_now
    pkt = q.elevated{1}; q.elevated(1) = [];
elseif ~isempty(q.routine) && q.routine{1}.service_finish_s <= t_now
    pkt = q.routine{1}; q.routine(1) = [];
else
    pkt = [];
end
end

function n = total_queued(q)
n = numel(q.critical) + numel(q.elevated) + numel(q.routine);
end

function rho = load_of(q, P)
rho = total_queued(q) / P.buffer_capacity;
end

function D = delay_estimate(q, P)
% (C7-rev2) Queue wait uses the configured service rate; per-packet
% latency uses physical transmission + processing, not the queue drain
% rate.  The arriving packet does not wait for its own service time.
T_queue_ms    = 1000 / P.relay_service_pps;
queue_wait_ms = total_queued(q) * T_queue_ms;
D_tx1_ms      = P.EEG.Ps / P.BW_sr * 1000;
D_tx2_ms      = P.EEG.Ps / P.BW_rg * 1000;
D_pr_ms       = P.T_pr_s * 1000;
D = queue_wait_ms + D_tx1_ms + D_tx2_ms + D_pr_ms + P.D_gw_ms;
end

function q = consume_energy(q, P, pkt_bits)
T_rx_s = pkt_bits / P.BW_sr;
T_tx_s = pkt_bits / P.BW_rg;
P_tx_mW = 10^(P.P_tx_relay_dBm/10);
E_fwd = (P.P_rx_mW/1000)*T_rx_s + (P.P_pr_mW/1000)*P.T_pr_s + (P_tx_mW/1000)*T_tx_s;
q.E_residual = max(0, q.E_residual - E_fwd);
end