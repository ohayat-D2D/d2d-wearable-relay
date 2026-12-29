function ch = channel(P)
% CHANNEL Path-loss, interference, and SINR models.
ch = struct();
ch.pl_sr = @(d_m) pl_cm3(d_m, P);
ch.pl_rg = @(d_m) pl_inh(d_m, P);
ch.pl_dir = @(d_m) pl_dir(d_m, P);
ch.sinr_db = @(Ptx_dBm, pl_dB, I_dBm, BW_Hz) sinr_dB(Ptx_dBm, pl_dB, I_dBm, BW_Hz, P);
ch.noise_dBm = @(BW_Hz) P.N0_dBm_per_Hz + 10*log10(BW_Hz) + P.NF_dB;
ch.interf_dBm = @(rx_pos, tx_pos, Ptx_dBm, pl_fn) aggregate_interference(rx_pos, tx_pos, Ptx_dBm, pl_fn);
end

function fade_dB = naka_fade_dB(m, P)
% (C2) Nakagami-m small-scale fading power gain in dB, normalized to
% 0 dB mean.  m = 1 -> Rayleigh; m > 1 -> Rician-like; m < 1 -> worse
% than Rayleigh.  Power gain A^2/Omega ~ Gamma(m, 1/m) -> mean 1 (0 dB).
if ~isfield(P,'fading') || ~isfield(P.fading,'enabled') || ~P.fading.enabled
    fade_dB = 0;
    return;
end
if m <= 0, m = 1; end
gain    = gamrnd(m, 1/m);
fade_dB = 10 * log10(max(gain, realmin));
end

function PL_dB = pl_cm3(d_m, P)
d_mm  = max(d_m * 1000, 10);   % converts m to mm
PL_dB = P.CM3.n * log10(d_mm) + P.CM3.PL0_dB ...
        + P.CM3.sigma_S_dB * randn();
% (C2) small-scale Nakagami-m fading on top of large-scale model
PL_dB = PL_dB - naka_fade_dB(P.fading.m_CM3, P);
end

function PL_dB = pl_inh(d_m, P)
fc = P.InH.fc_GHz;
d = max(d_m, 1);
h_BS = 3; h_UT = 1;
d_BP = 4 * h_BS * h_UT * fc * 1e9 / 3e8;

if d <= 1.2
    p_los = 1;
elseif d <= 6.5
    p_los = exp(-(d - 1.2) / 4.7);
else
    p_los = exp(-(d - 6.5) / 32.6);
end

if d <= d_BP
    PL_LOS = 32.4 + 17.3*log10(d) + 20*log10(fc);
else
    PL_LOS = 32.4 + 31.9*log10(d) + 20*log10(fc);
end
PL_LOS = PL_LOS + P.InH.sigma_SF_LOS * randn();

PL_NLOS = 17.3 + 38.3*log10(d) + 24.9*log10(fc);
PL_NLOS = max(PL_LOS, PL_NLOS) + P.InH.sigma_SF_NLOS * randn();

if rand() < p_los
    PL_dB = PL_LOS;
    m_fade = P.fading.m_InH_LOS;
else
    PL_dB = PL_NLOS;
    m_fade = P.fading.m_InH_NLOS;
end
PL_dB = PL_dB - naka_fade_dB(m_fade, P);
end

function PL_dB = pl_dir(d_m, P)
fc = P.UMi.fc_GHz;
h_BS = P.UMi.h_BS_m;
h_UT = P.UMi.h_UT_m;
d2D = max(d_m, 10);
d3D = sqrt(d2D^2 + (h_BS - h_UT)^2);
d_BP = 4 * h_BS * h_UT * fc * 1e9 / 3e8;

if d2D <= 18
    p_los = 1;
else
    p_los = 18/d2D + exp(-d2D/63) * (1 - 18/d2D);
end

if d3D <= d_BP
    PL_LOS = 32.4 + 21*log10(d3D) + 20*log10(fc);
else
    PL_LOS = 32.4 + 40*log10(d3D) + 20*log10(fc) - 9.5*log10(d_BP^2 + (h_BS - h_UT)^2);
end
PL_LOS = PL_LOS + P.UMi.sigma_SF_LOS * randn();

PL_NLOS = 35.3*log10(d3D) + 22.4 + 21.3*log10(fc) - 0.3*(h_UT - 1.5);
PL_NLOS = max(PL_LOS, PL_NLOS) + P.UMi.sigma_SF_NLOS * randn();

if rand() < p_los
    PL_dB = PL_LOS;
    m_fade = P.fading.m_UMi_LOS;
else
    PL_dB = PL_NLOS;
    m_fade = P.fading.m_UMi_NLOS;
end
PL_dB = PL_dB - naka_fade_dB(m_fade, P);
end

function S_dB = sinr_dB(Ptx_dBm, pl_dB, I_dBm, BW_Hz, P)
N_mW = 10^((P.N0_dBm_per_Hz + 10*log10(BW_Hz) + P.NF_dB)/10);
I_mW = 0;
if ~isinf(I_dBm)
    I_mW = 10^(I_dBm/10);
end
S_mW = 10^((Ptx_dBm - pl_dB)/10);
S_dB = 10*log10(S_mW / (N_mW + I_mW));
end

function I_dBm = aggregate_interference(rx_pos, tx_pos, Ptx_dBm, pl_fn)
if isempty(tx_pos)
    I_dBm = -Inf;
    return;
end
I_mW = 0;
for k = 1:size(tx_pos, 1)
    d = max(norm(tx_pos(k,:) - rx_pos), 0.01);
    pl = pl_fn(d);
    I_mW = I_mW + 10^((Ptx_dBm - pl)/10);
end
I_dBm = 10*log10(max(I_mW, realmin));
end