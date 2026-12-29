% validate_channel.m
P  = config();
ch = channel(P);
rng(42);   % reproducibility for validation only

d_vals = [0.01 0.05 0.1 0.2 0.5 1 2 5 10 20 50];
fprintf('\n%-8s %-10s %-10s %-10s\n', 'd(m)', 'CM3', 'InH', 'UMi');
fprintf('%s\n', repmat('-', 1, 44));
for d = d_vals
    fprintf('%-8.2f %-10.2f %-10.2f %-10.2f\n', ...
        d, ch.pl_sr(d), ch.pl_rg(d), ch.pl_dir(d));
end

fprintf('\nNoise @ 1 MHz  (BW_sr): %.1f dBm\n', ch.noise_dBm(P.BW_sr));
fprintf('Noise @ 20 MHz (BW_rg): %.1f dBm\n', ch.noise_dBm(P.BW_rg));

% Interference sanity check: 10 interferers at 5 m
rx = [0 0];
tx = [5*cos(linspace(0,2*pi,10))', 5*sin(linspace(0,2*pi,10))'];
I  = ch.interf_dBm(rx, tx, P.P_tx_sensor_dBm, ch.pl_sr);
S  = ch.sinr_db(P.P_tx_sensor_dBm, ch.pl_sr(2), I, P.BW_sr);
fprintf('SINR with 10 interferers at 5 m: %.1f dB\n', S);