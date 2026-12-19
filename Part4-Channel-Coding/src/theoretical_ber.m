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

    % Step 2: Post-decoding BER for hard-decision bounded-distance decoding
    % Exact closed form for Hamming (7,4) from its complete coset weight structure;
    % tight bounded-distance analytical formula for Hamming (15,11) and BCH (255,131).
    if n_code == 7 && k_code == 4 && t_corr == 1
        % Exact post-decoding BER for perfect Hamming (7,4) code:
        % i=0,1 -> 0 errors; i=2 -> 3 errors (all 21 patterns);
        % i=3 -> 7*3 + 28*4 = 133; i=4 -> 7*4 + 28*3 = 112;
        % i=5 -> 21*4 = 84; i=6 -> 7*7 = 49; i=7 -> 1*7 = 7.
        q   = 1 - p;
        ber = ( 63  * p.^2 .* q.^5 + ...
                133 * p.^3 .* q.^4 + ...
                112 * p.^4 .* q.^3 + ...
                84  * p.^5 .* q.^2 + ...
                49  * p.^6 .* q    + ...
                7   * p.^7 ) / 7;
    else
        % Bounded-distance decoding approximation using log-gamma to avoid overflow
        % For single-error Hamming codes (t=1), i=2 errors ALWAYS cause a 3rd bit
        % flip (syndrome is non-zero), so weight at i=2 is 3 instead of 2.
        ber = zeros(size(p));
        for idx = 1:numel(p)
            pi_val = max(min(p(idx), 1 - eps), eps);
            i_vec  = (t_corr + 1) : n_code;
            log_C  = gammaln(n_code + 1) - gammaln(i_vec + 1) - gammaln(n_code - i_vec + 1);
            prob_i = exp(log_C + i_vec * log(pi_val) + (n_code - i_vec) * log(1 - pi_val));

            err_wt = i_vec;
            if t_corr == 1 && (n_code == 2^round(log2(n_code + 1)) - 1)
                % Perfect Hamming code: 2 channel errors always miscorrect to 3 bit errors
                err_wt(1) = 3;
            end
            ber(idx) = sum(err_wt .* prob_i) / n_code;
        end
    end
end
