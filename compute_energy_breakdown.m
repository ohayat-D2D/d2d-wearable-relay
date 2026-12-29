% compute_energy_breakdown.m
% Computes sensor-side and total-network energy per delivered packet
% at nominal load across N_RUNS = 10 independent seeds.
% FIX (R1-C2): paired with the run_simulation.m warm-up guard, both
% metrics now share the same post-warm-up interval and denominator.
% Values printed here feed Tables overall_performance and energy_breakdown.
clear; clc;
N_RUNS = 10; T_SIM = 100; T_WARM = 10;
SEEDS = 1:N_RUNS;
schemes = {'direct','nearest','max_csi','energy','proposed'};

base = struct('w_gamma',0.30,'w_E',0.25,'w_rho',0.15,'w_D',0.15, ...
              'alpha',0.10,'beta',0.15,'chi',0.10,'delta',0.05, ...
              'use_priority',true,'traffic_scale',1.0);

E_tx = zeros(numel(schemes), N_RUNS);
E_dis = E_tx; E_idle = E_tx; E_relay = E_tx;
E_rx = E_tx; E_pr = E_tx;   % relay rx/pr, kept for R3-C1 breakdown
E_sensor_pkt = E_tx; E_total = E_tx;
N_del = E_tx;

for s = 1:numel(schemes)
    fprintf('\n=== %s ===\n', schemes{s});
    for r = 1:N_RUNS
        cfg = base; cfg.seed = SEEDS(r); cfg.scheme = schemes{s};
        m = run_simulation(cfg, 'T_sim_s', T_SIM, 'T_warm_s', T_WARM);
        N_del(s,r) = m.n_del;
        if m.n_del > 0
            E_tx(s,r)    = 1000 * m.E_tx    / m.n_del;
            E_dis(s,r)   = 1000 * m.E_dis   / m.n_del;
            E_idle(s,r)  = 1000 * m.E_idle  / m.n_del;
            E_relay(s,r) = 1000 * m.E_relay / m.n_del;
            E_rx(s,r)    = 1000 * m.E_rx    / m.n_del;
            E_pr(s,r)    = 1000 * m.E_pr    / m.n_del;
        else
            E_tx(s,r)=NaN; E_dis(s,r)=NaN; E_idle(s,r)=NaN;
            E_relay(s,r)=NaN; E_rx(s,r)=NaN; E_pr(s,r)=NaN;
        end
        E_sensor_pkt(s,r) = E_tx(s,r) + E_dis(s,r) + E_idle(s,r);
        E_total(s,r)      = E_sensor_pkt(s,r) + E_relay(s,r);

        % Cross-check: metrics.energy (sensor-side) must equal E_sensor_pkt
        if m.n_del > 0
            rel_err = abs(m.energy - E_sensor_pkt(s,r)) / max(abs(m.energy), 1);
            assert(rel_err < 1e-9, ...
                ['run_simulation/metrics.energy mismatch: ' ...
                 'm.energy=%.6f E_sensor_pkt=%.6f (rel=%.2e)'], ...
                m.energy, E_sensor_pkt(s,r), rel_err);
        end
    end

    fprintf('  Runs=%d, mean n_del=%.1f\n', N_RUNS, mean(N_del(s,:),'omitnan'));
    fprintf('  Sensor-side  per delivered packet: %.4f +/- %.4f mJ\n', ...
        mean(E_sensor_pkt(s,:),'omitnan'), compute_ci(E_sensor_pkt(s,:)));
    fprintf('    Tx=%.4f  Disc=%.4f  Idle=%.4f\n', ...
        mean(E_tx(s,:),'omitnan'), mean(E_dis(s,:),'omitnan'), ...
        mean(E_idle(s,:),'omitnan'));
    fprintf('  Relay-side   per delivered packet: %.4f mJ (Rx=%.4f Pr=%.4f Tx=%.4f)\n', ...
        mean(E_relay(s,:),'omitnan'), mean(E_rx(s,:),'omitnan'), ...
        mean(E_pr(s,:),'omitnan'), ...
        mean(E_relay(s,:)-E_rx(s,:)-E_pr(s,:),'omitnan'));
    fprintf('  Total network per delivered packet: %.4f +/- %.4f mJ\n', ...
        mean(E_total(s,:),'omitnan'), compute_ci(E_total(s,:)));
end

save('energy_breakdown.mat', 'E_tx', 'E_dis', 'E_idle', 'E_rx', 'E_pr', ...
     'E_relay', 'E_sensor_pkt', 'E_total', 'N_del', 'schemes', 'SEEDS');

function ci = compute_ci(x)
% 95% CI half-width via Student-t. n = 10 ? tinv(0.975, 9) = 2.262.
x = x(~isnan(x));
n = numel(x);
if n < 2, ci = 0; return; end
if exist('tinv','file') == 2
    tcrit = tinv(0.975, n-1);
else
    tcrit = 2.262;   % fallback for n=10 without Statistics Toolbox
end
ci = tcrit * std(x) / sqrt(n);
end