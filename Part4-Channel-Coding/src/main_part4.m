%% Digital Communications Project - Part 4 (Channel Coding)
% Master Simulation Script (High-Precision Monte Carlo Edition)
%
% Implements all three requirements of Project Part 4 (continuation of Part 1):
%   Task 1: BPSK with (7,4) Hamming code   (MATLAB encode/decode)
%   Task 2: BPSK with (15,11) Hamming code (MATLAB encode/decode)
%   Task 3: 16-QAM with (255,131) BCH code compared to QPSK (uncoded & BCH-coded)
%
% All Eb/N0 values strictly refer to Energy per INFORMATION bit.
%
% Dependencies (all in Part4-Channel-Coding/src/):
%   mapper.m, demapper.m, awgn_channel.m, theoretical_ber.m,
%   part4_hamming_bpsk.m, part4_bch_16qam.m, plots_part4.m

clc; clear; close all;

% Ensure paths work regardless of MATLAB's current working directory
src_dir     = fileparts(mfilename('fullpath'));
part4_dir   = fileparts(src_dir);
results_dir = fullfile(part4_dir, 'results');
figures_dir = fullfile(part4_dir, 'figures');

if ~exist(results_dir, 'dir'), mkdir(results_dir); end
if ~exist(figures_dir, 'dir'), mkdir(figures_dir); end
addpath(src_dir);

%% 1. Global Simulation Parameters (High-Precision Grid & Adaptive Stopping)
params.seed            = 42;                 % Fixed seed for reproducibility
params.EbNo_ham_dB     = 0 : 0.5 : 10.5;     % Tasks 1 & 2 Eb/N0 sweep (0.5 dB step)
params.EbNo_ham_fine   = linspace(0, 11, 400);

% Task 3 Eb/N0 grid: 0.5 dB baseline + dense 0.25 dB sampling across both BCH waterfalls
params.EbNo_bch_dB     = unique([0 : 0.5 : 14, 3.75 : 0.25 : 5.75, 6.25 : 0.25 : 9.25]);
params.EbNo_bch_fine   = linspace(0, 14, 500);

% High-precision adaptive Monte Carlo stopping criteria:
%   Simulates batches until >= min_errors bit errors are observed OR max_bits
%   information bits are transmitted (gives smooth, low-variance curves down to 1e-6).
params.min_errors_ham  = 500;
params.max_bits_ham    = 1.5e7;
params.min_errors_bch  = 400;
params.max_bits_bch    = 6.0e6;

fprintf('======================================================================\n');
fprintf('  Digital Communications Project - Part 4: Channel Coding Simulation  \n');
fprintf('======================================================================\n\n');
t_start = tic;

%% 2. Tasks 1 & 2: BPSK with (7,4) and (15,11) Hamming Codes
fprintf('[1/2] Running Tasks 1 & 2: BPSK + Hamming (7,4) and (15,11)...\n');
ham = part4_hamming_bpsk(params.EbNo_ham_dB, params.EbNo_ham_fine, ...
                         params.min_errors_ham, params.max_bits_ham, params.seed);

%% 3. Task 3: 16-QAM with (255,131) BCH Code vs. QPSK
fprintf('\n[2/2] Running Task 3: 16-QAM + BCH (255,131) vs. QPSK...\n');
bch = part4_bch_16qam(params.EbNo_bch_dB, params.EbNo_bch_fine, ...
                      params.min_errors_bch, params.max_bits_bch, params.seed + 1);

elapsed_sec = toc(t_start);

%% 4. Save All Simulation Data & Launch Master Plotting Script
mat_path = fullfile(results_dir, 'all_results_part4.mat');
save(mat_path, 'params', 'ham', 'bch', 'elapsed_sec');
fprintf('\nAll Part 4 simulations completed in %.1f seconds.\n', elapsed_sec);
fprintf('Results saved to: %s\n\n', mat_path);

plots_part4;
