function P = config()
% CONFIG Authoritative simulation parameter struct.

%% ---------- Topology -------------------------------------------------
P.N_patients = 10;
P.EEG_per_patient = 4;
P.ECG_per_patient = 2;
P.ward = [40 20];                      % m (800 m^2 ward)
P.n_relays_expected = 40;              % expected HPPP count (~0.05/m^2)
P.n_relays = P.n_relays_expected;      % backward-compatible alias
P.lambda_R = P.n_relays_expected / prod(P.ward);
P.gateway_pos = [20 10];
P.relay_z = 1.20;
P.bed_center_z = 0.90;
P.relay_service_pps = 30;
P.buffer_capacity = 20;                % total packets across queues

%% ---------- Traffic --------------------------------------------------
P.EEG.fs = 160;
P.EEG.bits = 16;
P.EEG.Ns = 1;
P.EEG.Ps = 128 * 8;
P.EEG.Rs = P.EEG.fs * P.EEG.bits * P.EEG.Ns;
P.EEG.lambda = P.EEG.Rs / P.EEG.Ps;

P.ECG.fs = 360;
P.ECG.bits = 11;
P.ECG.Ns = 1;
P.ECG.Ps = 128 * 8;
P.ECG.Rs = P.ECG.fs * P.ECG.bits * P.ECG.Ns;
P.ECG.lambda = P.ECG.Rs / P.ECG.Ps;

P.q_max = 3;                           % 1=routine, 2=elevated, 3=critical
P.use_three_queues = true;
P.priority_prob = [0.805 0.131 0.064];
P.priority_p_stay_ECG = 0.85;
P.EEG_priority_stationary = [0.90 0.08 0.02];
P.EEG_priority_p_stay = 0.85;
P.interarrival_cv = 0.01;

%% ---------- Channel & PHY --------------------------------------------
P.freq_sr = 2.4e9;
P.freq_rg = 3.5e9;
P.BW_sr = 1e6;
P.BW_rg = 20e6;
P.NF_dB = 7;
P.N0_dBm_per_Hz = -174;
P.penetration_dB = 15;

P.CM3.n = 19.2;
P.CM3.PL0_dB = 3.38;
P.CM3.sigma_S_dB = 4.40;
P.CM3.d0_m = 0.1;

P.InH.fc_GHz = 3.5;
P.InH.sigma_SF_LOS = 3.0;
P.InH.sigma_SF_NLOS = 8.03;
P.InH.d_BP_m = 5;

P.UMi.fc_GHz = 3.5;
P.UMi.h_BS_m = 10;
P.UMi.h_UT_m = 1.5;
P.UMi.sigma_SF_LOS = 4.0;
P.UMi.sigma_SF_NLOS = 7.82;

P.modulation = 'GFSK';
P.GFSK_h = 0.5;
P.N_ret = 3;
P.use_interference = true;
P.interference_n_I = 3;
P.interference_eta = 2.5e-4;
P.include_ARQ_energy = true;

% (C1) GFSK sensitivity floor for PER=1e-2, L=1024 bits.
% Documentation only -- the simulator applies PER directly via the ARQ model.
P.gamma_th_dB = 12.6;

% (C2) Small-scale Nakagami-m fading on top of large-scale path loss +
% shadowing, normalized to 0 dB mean.  m=1 -> Rayleigh; m>1 -> Rician-like.
P.fading.enabled    = true;
P.fading.m_CM3      = 2.0;   % on-body CM3 sensor-relay
P.fading.m_InH_LOS  = 4.0;   % indoor LOS (Rician-like)
P.fading.m_InH_NLOS = 1.0;   % indoor NLOS (Rayleigh)
P.fading.m_UMi_LOS  = 4.0;   % outdoor LOS
P.fading.m_UMi_NLOS = 1.0;   % outdoor NLOS

%% ---------- Body Shadowing & Mobility --------------------------------
P.X_BS_max_dB = 10;
P.shadow_transition_m = 0.05;
P.body.a = 0.15;
P.body.b = 0.20;
P.body.c = 0.40;
P.body.center_z = 0.90;

P.mobility.mode = 'walking';           % 'static' | 'walking' | 'hurried'
P.mobility.dt_s = 0.1;
P.mobility.waypoint_margin = 1.0;
switch P.mobility.mode
    case 'static'
        P.mobility.speed_range = [0 0];
        P.mobility.pause_range = [Inf Inf];
    case 'walking'
        P.mobility.speed_range = [0.5 1.0];
        P.mobility.pause_range = [3 10];
    case 'hurried'
        P.mobility.speed_range = [2.0 3.0];
        P.mobility.pause_range = [2 5];
end

P.EEG_body_positions = [
     0.00,  0.35, 0.0970;
    -0.08,  0.30, 0.0785;
     0.08,  0.30, 0.0785;
     0.00,  0.25, 0.1563];
P.ECG_body_positions = [
     0.08,  0.10, 0.1618;
    -0.08, -0.05, 0.1675];

%% ---------- Power, Energy & Discovery --------------------------------
P.P_tx_sensor_dBm = 0;
P.P_tx_relay_dBm = 23;
P.P_rx_mW = 50;
P.P_pr_mW = 10;
P.P_dis_mW = 15;
P.P_idle_mW = 15.0;
P.T_pr_s = 1e-3;
P.E_min_J = 0.5;
P.E_max_J = 10.0;
P.E_initial_J = P.E_max_J;

P.T_cache_s = 5.0;
P.T_critical_s = 1.0;
P.D_disc_miss_ms = 15.0;
P.D_disc_hit_ms = 0.1;
P.n_discovery_beacons = 3;
P.T_discovery_beacon_s = 1e-3;
P.T_response_s = 0.5e-3;

%% ---------- Selection & Run Control ----------------------------------
P.w0 = [0.30 0.25 0.15 0.15];
P.alpha = 0.10;
P.beta = 0.15;
P.chi = 0.10;
P.delta = 0.05;
P.gamma_min0_dB = 5.0;
P.Delta_gamma_dB = 3.0;
P.gamma_max_dB = 30.0;
P.D_max0_ms = 50.0;
P.Delta_D_ms = 20.0;
P.rho_max = 0.8;
P.d_max_m = 10;
P.D_gw_ms = 10.0;
P.D_deadline_ms = 50.0;

P.T_sim_s = 300;
P.T_warm_s = 10;
P.n_runs = 10;
P.runs   = 1:10;              % same seed set used across all comparisons
P.seeds  = 1:P.n_runs;        % (was merged into a comment; restored)
P.dt_s = 0.1;
end