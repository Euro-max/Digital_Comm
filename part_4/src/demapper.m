function [rx_bits, decided_symbols] = demapper(rx_symbols, constellation, k_mod)
% DEMAPPER Hard-decision Minimum Euclidean Distance (ML) symbol demapper.
%
% Finds the closest constellation point to each received noisy symbol and
% maps its index back to k_mod binary bits (MSB first).
%
% Inputs:
%   rx_symbols    - Vector of received noisy complex baseband symbols
%   constellation - Lookup table of M constellation points (from mapper.m)
%   k_mod         - Number of bits per symbol (log2(M))
%
% Outputs:
%   rx_bits         - Row vector of recovered hard-decision bits (0s and 1s)
%   decided_symbols - Row vector of decided constellation symbols

    rx_col    = rx_symbols(:);
    const_row = constellation(:).';

    % Squared Euclidean distance from every received symbol to every constellation point
    diff_mat = rx_col - const_row;
    dist_sq  = real(diff_mat).^2 + imag(diff_mat).^2;

    % Pick the minimum-distance constellation point (Maximum Likelihood in AWGN)
    [~, min_idx]    = min(dist_sq, [], 2);
    decided_symbols = const_row(min_idx);

    % Convert 1-based index back to k_mod binary bits (MSB first)
    dec_values = min_idx - 1;
    bit_matrix = zeros(length(dec_values), k_mod);
    for b = 1:k_mod
        bit_matrix(:, b) = bitget(dec_values, k_mod - b + 1);
    end

    rx_bits = reshape(bit_matrix.', 1, []);
end
