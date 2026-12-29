function varargout = phy(action, varargin)
% PHY GFSK BER, packet error rate.
% Note: ARQ is now packet-level inside run_simulation.m (see tx_direct /
% tx_sr / tx_rg).  expected_tx below is retained only as an analytical
% cross-check and is no longer called from the main path.
switch action
    case 'per'
        L_bits = varargin{2}.EEG.Ps;
        if numel(varargin) >= 3 && ~isempty(varargin{3})
            L_bits = varargin{3};
        end
        varargout{1} = compute_per(varargin{1}, varargin{2}, L_bits);
    case 'etx'
        % Kept for analytical cross-check only; main path uses per-attempt
        % ARQ loops in run_simulation.m.
        varargout{1} = expected_tx(varargin{1}, varargin{2});
    case 'pktlen'
        varargout{1} = varargin{2}.EEG.Ps;
    otherwise
        error('Unknown phy action: %s', action);
end
end

function per = compute_per(gamma_dB, P, L_bits)
gamma_lin = 10^(gamma_dB / 10);
if strcmpi(P.modulation, 'GFSK')
    % (C1) GFSK approximation for BT=0.5, h=0.5 (about 3 dB penalty vs BPSK).
    % Pb = 0.5 * erfc(sqrt(gamma_lin/2))
    % PER = 10^-2 for L=1024 bits at gamma_dB ~= 12.6 dB (Appendix B.5).
    ber = 0.5 * erfc(sqrt(0.5 * gamma_lin));
else
    % BPSK fallback (only if modulation is set to something other than GFSK).
    % Note: the 9.6 dB threshold in earlier drafts corresponded to BPSK,
    % not GFSK.  Kept only as a reference; manuscript now documents 12.6 dB.
    ber = 0.5 * erfc(sqrt(gamma_lin));
end
per = 1 - (1 - ber)^L_bits;
per = min(max(per, 0), 1);
end

function n_tx = expected_tx(per, P)
if ~isfield(P, 'include_ARQ_energy') || ~P.include_ARQ_energy
    n_tx = 1;
    return;
end
if per >= 1
    n_tx = P.N_ret + 1;
elseif per <= 0
    n_tx = 1;
else
    n_tx = (1 - per^(P.N_ret + 1)) / (1 - per);
end
end