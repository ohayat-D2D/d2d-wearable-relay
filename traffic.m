function [varargout] = traffic(action, tr, topo_or_P, varargin)
% TRAFFIC  Per-sensor packet generation with priority-aware Markov chain.
%
%   tr         = traffic('init',  [], topo, P)
%   [pkts, tr] = traffic('advance', tr, P, t0, t1)
%
% Model:
%   - Inter-arrival: N(1/lambda_s, (cv/lambda_s)^2), truncated at 0.
%     Periodic streaming with jitter, not Poisson.
%   - Priority: Markov chain with stationary distribution (Pi) and
%     persistence p_stay, producing temporal clustering of events.
%
% Closes Reviewer 2, Concern 3 (traffic-parameter derivation).

    switch action
        case 'init'
            varargout{1} = init_traffic(topo_or_P, varargin{1});
        case 'advance'
            [varargout{1}, varargout{2}] = advance_traffic(tr, topo_or_P, ...
                varargin{1}, varargin{2});
        otherwise
            error('Unknown traffic action: %s', action);
    end
end

% ============================================================
% INIT
% ============================================================
function tr = init_traffic(topo, P)
    tr.sensors = struct( ...
        'sensor_id',          {}, ...
        'type',               {}, ...
        'next_arrival_s',     {}, ...
        'ia_mean_s',          {}, ...
        'ia_std_s',           {}, ...
        'priority_state',     {}, ...
        'packet_count',       {}, ...
        'priority_count',     {});

    for i = 1:topo.n_sensors
        if strcmp(topo.sensors(i).type, 'EEG')
            rate = P.EEG.lambda;
        else
            rate = P.ECG.lambda;
        end
        ia_mean = 1 / rate;

        tr.sensors(i).sensor_id      = i;
        tr.sensors(i).type           = topo.sensors(i).type;
        tr.sensors(i).ia_mean_s      = ia_mean;
        tr.sensors(i).ia_std_s       = P.interarrival_cv * ia_mean;
        tr.sensors(i).next_arrival_s = rand() * ia_mean;   % random phase
        tr.sensors(i).priority_state = 1;                  % start routine
        tr.sensors(i).packet_count   = 0;
        tr.sensors(i).priority_count = [0 0 0];
    end
end

% ============================================================
% ADVANCE
% ============================================================
function [packets, tr] = advance_traffic(tr, P, t0, t1)
    packets = struct('sensor_id', {}, 'arrival_s', {}, ...
                     'priority', {}, 'type', {});

    for i = 1:numel(tr.sensors)
        s = tr.sensors(i);
        while s.next_arrival_s < t1
            [pri, s.priority_state] = next_priority(P, s.type, s.priority_state);

            if s.next_arrival_s >= t0
                s.packet_count = s.packet_count + 1;
                s.priority_count(pri) = s.priority_count(pri) + 1;
                packets(end+1) = struct( ...  %#ok<AGROW>
                    'sensor_id', i, ...
                    'arrival_s', s.next_arrival_s, ...
                    'priority',  pri, ...
                    'type',      s.type);
            end

            % Schedule next arrival; truncate at small positive value
            delta = s.ia_mean_s + s.ia_std_s * randn();
            s.next_arrival_s = s.next_arrival_s + max(delta, 0.10 * s.ia_mean_s);
        end
        tr.sensors(i) = s;
    end
end

% ============================================================
% PRIORITY TRANSITION
% ============================================================
function [pri, state] = next_priority(P, sensor_type, state)
    if strcmp(sensor_type, 'EEG')
        marg   = P.EEG_priority_stationary;
        p_stay = P.EEG_priority_p_stay;
    else
        marg   = P.priority_prob;
        p_stay = P.priority_p_stay_ECG;
    end

    if rand() < p_stay
        pri = state;
    else
        pri = sample_discrete(marg);
    end
    state = pri;
end

function k = sample_discrete(p)
    c = cumsum(p);
    k = find(rand() <= c, 1, 'first');
    if isempty(k)
        k = numel(p);
    end
end