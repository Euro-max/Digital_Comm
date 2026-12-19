function [symbols, k_mod, constellation] = mapper(bits, mod_type)
% MAPPER Maps a binary bit stream to normalized baseband complex symbols.
%
% Continuing Part 1's baseband architecture, this mapper supports Gray-coded
% BPSK, QPSK, and 16-QAM with unit average symbol energy (Es = 1).
%
% Inputs:
%   bits     - Vector of binary bits (0s and 1s), length must be a multiple of k_mod
%   mod_type - Modulation scheme string: 'BPSK', 'QPSK', or '16QAM'
%
% Outputs:
%   symbols       - Row vector of complex baseband symbols (average Es = 1)
%   k_mod         - Coded bits per symbol: log2(M) (1 for BPSK, 2 for QPSK, 4 for 16QAM)
%   constellation - Lookup table of M constellation points indexed by (decimal + 1)

    bits     = bits(:).';
    mod_type = upper(strtrim(mod_type));

    switch mod_type
        case 'BPSK'
            % 1 bit/symbol: 0 -> -1, 1 -> +1  (Es = 1)
            k_mod = 1;
            constellation = [-1, +1];

        case 'QPSK'
            % 2 bits/symbol (Gray-coded, Es = 1):
            % 00 -> (-1-1j)/sqrt(2),  01 -> (-1+1j)/sqrt(2)
            % 10 -> (+1-1j)/sqrt(2),  11 -> (+1+1j)/sqrt(2)
            k_mod = 2;
            constellation = [-1-1j, -1+1j, +1-1j, +1+1j] / sqrt(2);

        case '16QAM'
            % 4 bits/symbol (Gray-coded square 16-QAM, Es = 1):
            % First 2 bits (b0 b1) -> I axis: 00->-3, 01->-1, 10->+3, 11->+1
            % Last  2 bits (b2 b3) -> Q axis: 00->-3, 01->-1, 10->+3, 11->+1
            % Average unnormalized energy is Es_raw = 10 -> divide by sqrt(10)
            k_mod = 4;
            levels = [-3, -1, +3, +1];
            constellation = zeros(1, 16);
            for idx = 0:15
                I_idx = floor(idx / 4) + 1;   % Top 2 bits -> In-phase
                Q_idx = mod(idx, 4) + 1;      % Bottom 2 bits -> Quadrature
                constellation(idx + 1) = levels(I_idx) + 1j * levels(Q_idx);
            end
            constellation = constellation / sqrt(10);

        otherwise
            error('Unsupported modulation type: %s (use BPSK, QPSK, or 16QAM).', mod_type);
    end

    if mod(length(bits), k_mod) ~= 0
        error('Bit length (%d) must be divisible by k_mod = %d for %s.', ...
              length(bits), k_mod, mod_type);
    end

    % Group bits into k_mod-bit rows and convert to 1-based constellation indices
    bit_groups  = reshape(bits, k_mod, []).';
    weights     = 2.^(k_mod - 1 : -1 : 0).';
    sym_indices = (bit_groups * weights).' + 1;

    symbols = constellation(sym_indices);
end
