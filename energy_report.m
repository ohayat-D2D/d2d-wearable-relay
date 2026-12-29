function [E_pkt_sensor, E_pkt_net, breakdown] = energy_report(stats, P)
% Common denominator: successfully delivered packets after warm-up.
N_ok = stats.N_success_post_warmup;      % NOT N_generated, NOT incl. warm-up
assert(N_ok > 0, 'No delivered packets after warm-up');

% Sensor-side components (per delivered packet)
e_s_tx   = stats.E_sensor_tx   / N_ok;
e_s_rx   = stats.E_sensor_rx   / N_ok;
e_s_pr   = stats.E_sensor_pr   / N_ok;
e_s_disc = stats.E_sensor_disc / N_ok;
e_s_idle = stats.E_sensor_idle / N_ok;

% Relay/gateway components (per delivered packet)
e_r = (stats.E_relay_tx + stats.E_relay_rx + ...
       stats.E_relay_pr + stats.E_relay_fwd) / N_ok;
e_g = stats.E_gateway / N_ok;

E_pkt_sensor = e_s_tx + e_s_rx + e_s_pr + e_s_disc + e_s_idle;   % = 6.05  -> Table overall_performance
E_pkt_net    = E_pkt_sensor + e_r + e_g;                          % = 6.098 -> Table energy_breakdown

breakdown = struct('sensor_tx',e_s_tx,'sensor_rx',e_s_rx, ...
    'sensor_pr',e_s_pr,'sensor_disc',e_s_disc,'sensor_idle',e_s_idle, ...
    'relay',e_r,'gateway',e_g, ...
    'sensor_total',E_pkt_sensor,'network_total',E_pkt_net,'N_success',N_ok);
end