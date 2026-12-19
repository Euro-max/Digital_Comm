function [rx_symbols, noise] = awgn_channel(tx_symbols, EbNo_dB, k_mod, code_rate)
% AWGN_CHANNEL Adds complex AWGN scaled so Eb/N0 refers to Energy per INFORMATION bit.
%
% Key Energy Relationship (with normalized average symbol energy Es = 1):
%   - Coded bit energy:        Ec = Es / k_mod
%   - Information bit energy:  Eb = Ec / code_rate = Es / (k_mod * code_rate)
%   - Noise PSD:               N0 = Eb / (Eb/N0)_linear
%   - Noise std per I/Q axis:  sigma = sqrt(N0 / 2)
%
% Notice that for a coded system with rate Rc = k/n < 1:
%   Ec/N0 = Rc * (Eb/N0)  <==>  (Ec/N0)_dB = (Eb/N0)_dB + 10*log10(Rc)
% Because the same information bit energy Eb is spread across n/k coded bits,
% each coded bit experiences a lower SNR by 10*log10(Rc) dB (the code-rate loss).
%
% Inputs:
%   tx_symbols - Transmitted complex baseband symbols (average Es = 1)
%   EbNo_dB    - Energy per INFORMATION bit to noise PSD ratio (Eb/N0) in dB
%   k_mod      - Coded bits per symbol: log2(M) (1=BPSK, 2=QPSK, 4=16QAM)
%   code_rate  - Channel code rate Rc = k/n (optional; default = 1 for uncoded)
%
% Outputs:
%   rx_symbols - Received noisy complex symbols
%   noise      - Generated complex AWGN samples

    if nargin < 4 || isempty(code_rate)
        code_rate = 1;
    end

    % Convert Eb/N0 (per information bit) from dB to linear scale
    EbNo_lin = 10^(EbNo_dB / 10);

    % Normalized symbol energy Es = 1 -> energy per information bit Eb
    Es = 1;
    Eb = Es / (k_mod * code_rate);

    % One-sided noise PSD N0 and per-dimension noise standard deviation sigma
    N0    = Eb / EbNo_lin;
    sigma = sqrt(N0 / 2);

    % Complex AWGN with independent I and Q components of variance N0/2 each
    noise      = sigma * (randn(size(tx_symbols)) + 1j * randn(size(tx_symbols)));
    rx_symbols = tx_symbols + noise;
end
