function bch = part4_bch_16qam(EbNo_dB, EbNo_fine, min_errors, max_bits, seed)
% PART4_BCH_16QAM Simulates Task 3 of Project Part 4:
%   - 16-QAM with (255,131) BCH code   (Rc = 131/255, t = 18, eta = 2.055 info bits/sym)
%   - Reference 1: Uncoded 16-QAM      (Rc = 1,               eta = 4.000 info bits/sym)
%   - Reference 2: Uncoded QPSK        (Rc = 1,               eta = 2.000 info bits/sym)
%   - Reference 3: BCH(255,131) QPSK   (Rc = 131/255, t = 18, eta = 1.027 info bits/sym)
%
% Why BOTH Uncoded QPSK and BCH-Encoded QPSK are included:
%   - 16-QAM + BCH(255,131) carries 4 * (131/255) = 2.055 info bits/symbol, which
%     matches UNCODED QPSK (2 info bits/symbol) in spectral efficiency.
%   - Including BCH(255,131)-encoded QPSK as well directly satisfies the literal
%     phrasing "Compare this to encoded QPSK" and illustrates the power-vs-bandwidth
%     trade-off across all four schemes.
%
% Why comm.BCHEncoder / comm.BCHDecoder are used:
%   MATLAB's legacy encode()/decode() functions only support 'hamming', 'cyclic',
%   and 'linear' single-error syndrome tables. For multi-error-correcting BCH
%   codes (here t = 18 errors per 255-bit codeword), MATLAB Communications Toolbox
%   provides comm.BCHEncoder / comm.BCHDecoder (compiled Berlekamp-Massey decoder).
%
% Inputs:
%   EbNo_dB    - Vector of Eb/N0 simulation points (dB, per INFORMATION bit)
%   EbNo_fine  - Dense Eb/N0 grid (dB) for smooth analytical curves
%   min_errors - Target bit errors per SNR point for adaptive Monte Carlo stopping
%   max_bits   - Maximum information bits simulated per SNR point
%   seed       - Random seed for reproducibility
%
% Output:
%   bch        - Struct containing code specs, simulated BERs, and analytical BERs

    rng(seed);

    %% 1. BCH(255,131) Code Parameters
    n_bch = 255;
    k_bch = 131;
    t_bch = bchnumerr(n_bch, k_bch);       % Exact error-correcting capability (t = 18)
    Rc    = k_bch / n_bch;                 % Code rate = 131/255 = 0.5137

    bch.n                 = n_bch;
    bch.k                 = k_bch;
    bch.t                 = t_bch;
    bch.d_min_bound       = 2 * t_bch + 1; % Design minimum distance >= 37
    bch.Rc                = Rc;
    bch.rate_loss_dB      = 10 * log10(Rc);
    bch.eta_16qam_uncoded = 4;
    bch.eta_16qam_coded   = 4 * Rc;        % 2.0549 info bits/symbol
    bch.eta_qpsk_uncoded  = 2;             % 2.0000 info bits/symbol
    bch.eta_qpsk_coded    = 2 * Rc;        % 1.0275 info bits/symbol

    bch.EbNo_dB   = EbNo_dB;
    bch.EbNo_fine = EbNo_fine;

    %% 2. Analytical BER Curves
    bch.theo_16qam_uncoded      = theoretical_ber(EbNo_dB,   '16QAM');
    bch.theo_16qam_uncoded_fine = theoretical_ber(EbNo_fine, '16QAM');

    bch.theo_16qam_bch          = theoretical_ber(EbNo_dB,   '16QAM', n_bch, k_bch, t_bch);
    bch.theo_16qam_bch_fine     = theoretical_ber(EbNo_fine, '16QAM', n_bch, k_bch, t_bch);

    bch.theo_qpsk_uncoded       = theoretical_ber(EbNo_dB,   'QPSK');
    bch.theo_qpsk_uncoded_fine  = theoretical_ber(EbNo_fine, 'QPSK');

    bch.theo_qpsk_bch           = theoretical_ber(EbNo_dB,   'QPSK',  n_bch, k_bch, t_bch);
    bch.theo_qpsk_bch_fine      = theoretical_ber(EbNo_fine, 'QPSK',  n_bch, k_bch, t_bch);

    %% 3. Create MATLAB BCH Encoder & Decoder System Objects
    bchEnc = comm.BCHEncoder(n_bch, k_bch);
    bchDec = comm.BCHDecoder(n_bch, k_bch);

    %% 4. Run Monte Carlo Simulations
    fprintf('      [Task 3] Simulating Uncoded 16-QAM               ... ');
    bch.sim_16qam_uncoded = simulate_uncoded_mod(EbNo_dB, '16QAM', min_errors, max_bits);
    fprintf('Done.\n');

    fprintf('      [Task 3] Simulating 16-QAM + BCH(255,131)        ... ');
    bch.sim_16qam_bch = simulate_bch_mod(EbNo_dB, '16QAM', n_bch, k_bch, bchEnc, bchDec, min_errors, max_bits);
    fprintf('Done.\n');

    fprintf('      [Task 3] Simulating Uncoded QPSK (eta = 2 b/sym) ... ');
    bch.sim_qpsk_uncoded = simulate_uncoded_mod(EbNo_dB, 'QPSK', min_errors, max_bits);
    fprintf('Done.\n');

    fprintf('      [Task 3] Simulating QPSK + BCH(255,131)          ... ');
    bch.sim_qpsk_bch = simulate_bch_mod(EbNo_dB, 'QPSK', n_bch, k_bch, bchEnc, bchDec, min_errors, max_bits);
    fprintf('Done.\n');
end

%% ========================================================================
%  LOCAL HELPER FUNCTIONS
%  ========================================================================

function ber_vec = simulate_uncoded_mod(EbNo_dB, mod_type, min_errors, max_bits)
% SIMULATE_UNCODED_MOD Baseband AWGN Monte Carlo for uncoded QPSK or 16-QAM.

    num_snr        = length(EbNo_dB);
    ber_vec        = zeros(1, num_snr);
    bits_per_batch = 100000;  % Divisible by both k_mod = 2 (QPSK) and k_mod = 4 (16-QAM)

    for s = 1:num_snr
        theo_pt = theoretical_ber(EbNo_dB(s), mod_type);
        if theo_pt < 5e-7
            ber_vec(s) = 0;
            continue;
        end
        total_err  = 0;
        total_bits = 0;

        while (total_err < min_errors) && (total_bits < max_bits)
            tx_bits = randi([0 1], 1, bits_per_batch);
            [tx_sym, k_mod, const] = mapper(tx_bits, mod_type);
            rx_sym  = awgn_channel(tx_sym, EbNo_dB(s), k_mod, 1);
            rx_bits = demapper(rx_sym, const, k_mod);

            total_err  = total_err  + sum(tx_bits ~= rx_bits);
            total_bits = total_bits + bits_per_batch;
        end

        ber_vec(s) = total_err / total_bits;
    end
end

function ber_vec = simulate_bch_mod(EbNo_dB, mod_type, n_bch, k_bch, bchEnc, bchDec, min_errors, max_bits)
% SIMULATE_BCH_MOD Baseband AWGN Monte Carlo for BCH(255,131)-coded QPSK or 16-QAM.
%
% Bit-Alignment Note:
%   Since n_bch = 255 is odd, a single codeword cannot be divided evenly into
%   2-bit (QPSK) or 4-bit (16-QAM) symbols. Grouping codewords in multiples of 4
%   gives N_cw * 255 coded bits, which is ALWAYS divisible by both 2 and 4 with
%   zero padding!

    num_snr = length(EbNo_dB);
    ber_vec = zeros(1, num_snr);
    Rc      = k_bch / n_bch;

    % 400 codewords per batch (multiple of 4):
    %   Info  bits/batch = 400 * 131 = 52,400
    %   Coded bits/batch = 400 * 255 = 102,000 (25,500 16-QAM or 51,000 QPSK symbols)
    num_cw_batch   = 400;
    bits_per_batch = num_cw_batch * k_bch;

    for s = 1:num_snr
        % Quick analytical guard: skip SNR points far below simulation resolution
        theo_pt = theoretical_ber(EbNo_dB(s), mod_type, n_bch, k_bch, bchnumerr(n_bch, k_bch));
        if theo_pt < 5e-7
            ber_vec(s) = 0;
            continue;
        end

        total_err  = 0;
        total_bits = 0;

        while (total_err < min_errors) && (total_bits < max_bits)
            % 1. Generate column vector of random information bits
            info_bits = randi([0 1], bits_per_batch, 1);

            % 2. BCH(255,131) Encoding
            coded_bits = bchEnc(info_bits);

            % 3. Baseband Gray-Coded Mapping (Es = 1)
            [tx_sym, k_mod, const] = mapper(coded_bits.', mod_type);

            % 4. AWGN Channel (Eb/N0 defined per INFORMATION bit -> scaled by Rc)
            rx_sym = awgn_channel(tx_sym, EbNo_dB(s), k_mod, Rc);

            % 5. Hard-Decision ML Demapping
            rx_coded_bits = demapper(rx_sym, const, k_mod);

            % 6. BCH(255,131) Decoding (corrects up to t = 18 errors/codeword)
            rx_info_bits = bchDec(rx_coded_bits.');

            % 7. Count information bit errors
            total_err  = total_err  + sum(info_bits ~= rx_info_bits);
            total_bits = total_bits + bits_per_batch;
        end

        ber_vec(s) = total_err / total_bits;
    end
end
