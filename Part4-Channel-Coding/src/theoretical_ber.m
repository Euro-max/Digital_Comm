function ber = theoretical_ber(EbNo_dB, mod_type, n_code, k_code, t_corr)
% THEORETICAL_BER Computes analytical BER for uncoded and hard-decision coded schemes.
%
% Usage:
%   ber = theoretical_ber(EbNo_dB, mod_type)                     % Uncoded
%   ber = theoretical_ber(EbNo_dB, mod_type, n_code, k_code, t)  % Coded (hard-decision)
%
% Inputs:
%   EbNo_dB  - Scalar or vector of Eb/N0 values (dB, per INFORMATION bit)
%   mod_type - 'BPSK', 'QPSK', or '16QAM'
%   n_code   - Codeword length n (optional; omit or set n=k=1 for uncoded)
%   k_code   - Message length k  (optional)
%   t_corr   - Error-correcting capability t = floor((d_min - 1)/2) (optional)
%
% Output:
%   ber      - Theoretical (or tight analytical) Bit Error Rate

    if nargin < 3 || isempty(n_code)
        n_code = 1;
        k_code = 1;
        t_corr = 0;
    end

    Rc      = k_code / n_code;            % Channel code rate
    gamma_b = 10.^(EbNo_dB / 10);         % Linear Eb/N0 (per information bit)
    gamma_c = Rc * gamma_b;               % Linear Ec/N0 (per coded channel bit)

    % Step 1: Raw channel bit error probability p (before channel decoding)
    switch upper(strtrim(mod_type))
        case {'BPSK', 'QPSK'}
            % Exact BER for BPSK and Gray-coded QPSK: Q(sqrt(2 * Ec/N0))
            p = 0.5 * erfc(sqrt(gamma_c));

        case '16QAM'
            % Exact BER for Gray-coded square 16-QAM in AWGN
            a = sqrt((2 / 5) * gamma_c);
            p = (3/8) * erfc(a) + (1/4) * erfc(3*a) - (1/8) * erfc(5*a);

        otherwise
            error('Unsupported modulation type: %s', mod_type);
    end

    % Uncoded case: return raw channel BER directly
    if n_code == 1 && k_code == 1
        ber = p;
        return;
    end

    % Step 2: Post-decoding BER for hard-decision decoding
    is_perfect_hamming = (t_corr == 1) && ...
                         (n_code == 2^round(log2(n_code + 1)) - 1) && ...
                         (n_code - k_code == round(log2(n_code + 1)));

    if is_perfect_hamming
        % EXACT post-decoding BER for ANY binary Hamming code (2^m - 1, 2^m - 1 - m)
        % using its exact weight enumerator A_w derived via the MacWilliams identity
        % from the dual simplex code (weight enumerator: 1 + n * z^((n+1)/2)):
        %   A(z) = (1 / (n + 1)) * [(1 + z)^n + n * (1 - z)^((n+1)/2) * (1 + z)^((n-1)/2)]
        % Since Hamming codes are perfect (radius-1 spheres around every codeword),
        % each weight-w codeword captures 1 error pattern of weight w, w patterns of
        % weight w-1, and (n-w) patterns of weight w+1.
        A_w = hamming_weight_enumerator(n_code);
        ber = zeros(size(p));
        for idx = 1:numel(p)
            pv = max(min(p(idx), 1 - eps), eps);
            qv = 1 - pv;
            acc = 0;
            for w = 3:n_code
                Aw = A_w(w + 1);
                if Aw == 0, continue; end
                term = (pv^w) * (qv^(n_code - w)) ...
                     + w * (pv^(w - 1)) * (qv^(n_code - w + 1));
                if w < n_code
                    term = term + (n_code - w) * (pv^(w + 1)) * (qv^(n_code - w - 1));
                end
                acc = acc + w * Aw * term;
            end
            ber(idx) = acc / n_code;
        end
    else
        % Bounded-distance decoding formula using log-gamma (avoids binomial overflow)
        ber = zeros(size(p));
        for idx = 1:numel(p)
            pi_val = max(min(p(idx), 1 - eps), eps);
            i_vec  = (t_corr + 1) : n_code;
            log_C  = gammaln(n_code + 1) - gammaln(i_vec + 1) - gammaln(n_code - i_vec + 1);
            prob_i = exp(log_C + i_vec * log(pi_val) + (n_code - i_vec) * log(1 - pi_val));
            ber(idx) = sum(i_vec .* prob_i) / n_code;
        end
    end
end

function A_w = hamming_weight_enumerator(n)
% HAMMING_WEIGHT_ENUMERATOR Exact weight distribution A_0..A_n of binary Hamming(n,k).
    poly_1pz = [1, 1];       % (1 + z)
    poly_1mz = [1, -1];      % (1 - z)

    p1 = 1;
    for j = 1:n
        p1 = conv(p1, poly_1pz);
    end

    p2 = 1;
    for j = 1:((n + 1) / 2)
        p2 = conv(p2, poly_1mz);
    end
    for j = 1:((n - 1) / 2)
        p2 = conv(p2, poly_1pz);
    end

    % Polynomial coefficients ordered from z^0 to z^n (symmetric in [1,1], careful with [1,-1])
    % Note: conv([1,-1],...) puts constant term FIRST (index 1 = z^0) when written [1, -1]!
    A_w = round((p1 + n * p2) / (n + 1));
end
