function ham = part4_hamming_bpsk(EbNo_dB, EbNo_fine, min_errors, max_bits, seed)
% PART4_HAMMING_BPSK Simulates Tasks 1 & 2 of Project Part 4:
%   - Reference: Uncoded BPSK over AWGN
%   - Task 1:    BPSK with (7,4) Hamming code  (using MATLAB encode/decode)
%   - Task 2:    BPSK with (15,11) Hamming code (using MATLAB encode/decode)
%
% In all cases, Eb/N0 is strictly defined as Energy per INFORMATION bit.
%
% Inputs:
%   EbNo_dB    - Vector of Eb/N0 simulation points (dB)
%   EbNo_fine  - Dense Eb/N0 grid (dB) for smooth theoretical curves
%   min_errors - Target bit errors per SNR point for adaptive Monte Carlo stopping
%   max_bits   - Maximum information bits simulated per SNR point
%   seed       - Random seed for reproducibility
%
% Output:
%   ham        - Struct containing code properties, simulated BERs, and theory BERs

    rng(seed);
    num_snr = length(EbNo_dB);

    %% 1. Code Parameters & Programmatic Verification of Minimum Distance (d_min)
    % For any binary Hamming code (n, k) with m = n - k parity bits:
    %   n = 2^m - 1,  k = 2^m - 1 - m,  d_min = 3,  t = floor((d_min-1)/2) = 1.
    ham.codes = struct( ...
        'name',  {'Hamming (7,4)', 'Hamming (15,11)'}, ...
        'n',     {7, 15}, ...
        'k',     {4, 11}, ...
        'm',     {3, 4}, ...
        't',     {1, 1}, ...
        'Rc',    {4/7, 11/15}, ...
        'd_min', {0, 0} ...
    );

    % Compute exact d_min directly from generator matrix G (hammgen)
    % A linear block code's d_min equals the minimum Hamming weight of all
    % non-zero codewords c = u*G (mod 2).
    for c = 1:2
        [~, G] = hammgen(ham.codes(c).m);
        ham.codes(c).G     = G;
        ham.codes(c).d_min = compute_linear_dmin(G);
        ham.codes(c).rate_loss_dB       = 10 * log10(ham.codes(c).Rc);
        ham.codes(c).asymp_hard_gain_dB = 10 * log10(ham.codes(c).Rc * (ham.codes(c).t + 1));
    end

    %% 2. Theoretical BER Curves (Uncoded, Hamming (7,4), Hamming (15,11))
    ham.EbNo_dB   = EbNo_dB;
    ham.EbNo_fine = EbNo_fine;

    ham.theo_uncoded      = theoretical_ber(EbNo_dB,   'BPSK');
    ham.theo_uncoded_fine = theoretical_ber(EbNo_fine, 'BPSK');

    ham.theo_74           = theoretical_ber(EbNo_dB,   'BPSK', 7,  4,  1);
    ham.theo_74_fine      = theoretical_ber(EbNo_fine, 'BPSK', 7,  4,  1);

    ham.theo_1511         = theoretical_ber(EbNo_dB,   'BPSK', 15, 11, 1);
    ham.theo_1511_fine    = theoretical_ber(EbNo_fine, 'BPSK', 15, 11, 1);

    %% 3. Monte Carlo Simulation: Uncoded BPSK Reference
    fprintf('      [Task 1 & 2] Simulating Uncoded BPSK reference ... ');
    ham.sim_uncoded = simulate_bpsk_scheme(EbNo_dB, 1, 1, min_errors, max_bits);
    fprintf('Done.\n');

    %% 4. Monte Carlo Simulation: Task 1 - BPSK + Hamming (7,4)
    fprintf('      [Task 1]     Simulating BPSK + Hamming (7,4)   ... ');
    ham.sim_74 = simulate_bpsk_scheme(EbNo_dB, 7, 4, min_errors, max_bits);
    fprintf('Done.\n');

    %% 5. Monte Carlo Simulation: Task 2 - BPSK + Hamming (15,11)
    fprintf('      [Task 2]     Simulating BPSK + Hamming (15,11) ... ');
    ham.sim_1511 = simulate_bpsk_scheme(EbNo_dB, 15, 11, min_errors, max_bits);
    fprintf('Done.\n');
end

%% ========================================================================
%  LOCAL HELPER FUNCTIONS
%  ========================================================================

function ber_vec = simulate_bpsk_scheme(EbNo_dB, n, k, min_errors, max_bits)
% SIMULATE_BPSK_SCHEME Runs baseband BPSK Monte Carlo simulation (uncoded or Hamming).
% Uses block-by-block adaptive stopping so low-SNR points run fast while
% high-SNR points collect enough bit errors for smooth BER curves.

    num_snr = length(EbNo_dB);
    ber_vec = zeros(1, num_snr);
    Rc      = k / n;
    is_coded = (n > k);

    % Choose batch size as an exact multiple of k (about 100,000 info bits/batch)
    blocks_per_batch = round(100000 / k);
    bits_per_batch   = blocks_per_batch * k;

    for s = 1:num_snr
        % Skip SNR points far below Monte Carlo resolution (< 1e-7 analytical BER)
        if is_coded
            theo_pt = theoretical_ber(EbNo_dB(s), 'BPSK', n, k, 1);
        else
            theo_pt = theoretical_ber(EbNo_dB(s), 'BPSK');
        end
        if theo_pt < 5e-7
            ber_vec(s) = 0;
            continue;
        end

        total_err  = 0;
        total_bits = 0;

        while (total_err < min_errors) && (total_bits < max_bits)
            % 1. Generate random information bits
            info_bits = randi([0 1], blocks_per_batch, k);

            % 2. Channel Encoding (MATLAB built-in 'encode' for Hamming codes)
            if is_coded
                coded_mat  = encode(info_bits, n, k, 'hamming/binary');
                coded_bits = reshape(coded_mat.', 1, []);
            else
                coded_bits = info_bits(:).';
            end

            % 3. Baseband BPSK Mapping (0 -> -1, 1 -> +1, Es = 1)
            [tx_sym, k_mod, const] = mapper(coded_bits, 'BPSK');

            % 4. AWGN Channel (Eb/N0 defined per INFORMATION bit -> scaled by Rc)
            rx_sym = awgn_channel(tx_sym, EbNo_dB(s), k_mod, Rc);

            % 5. Hard-Decision ML Demapping
            rx_coded_bits = demapper(rx_sym, const, k_mod);

            % 6. Channel Decoding (MATLAB built-in 'decode' for Hamming codes)
            if is_coded
                rx_coded_mat = reshape(rx_coded_bits, n, []).';
                dec_mat      = decode(rx_coded_mat, n, k, 'hamming/binary');
                rx_info_bits = dec_mat(:);
            else
                rx_info_bits = rx_coded_bits(:);
            end

            % 7. Count information bit errors
            total_err  = total_err  + sum(info_bits(:) ~= rx_info_bits);
            total_bits = total_bits + bits_per_batch;
        end

        ber_vec(s) = total_err / total_bits;
    end
end

function d_min = compute_linear_dmin(G)
% COMPUTE_LINEAR_DMIN Finds exact minimum Hamming distance of a linear block code.
% Enumerates all 2^k - 1 non-zero messages u and finds min weight of u*G (mod 2).
    k = size(G, 1);
    % Generate all non-zero binary message vectors (rows of U)
    idx = (1 : (2^k - 1)).';
    U   = zeros(length(idx), k);
    for b = 1:k
        U(:, b) = bitget(idx, k - b + 1);
    end
    codewords = mod(U * G, 2);
    weights   = sum(codewords, 2);
    d_min     = min(weights);
end
