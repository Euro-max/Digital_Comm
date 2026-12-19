%% Digital Communications Project - Part 4 (Channel Coding)
% Master Plotting & Reporting Script (Publication-Grade Edition)
%
% Can be run standalone anytime after main_part4.m generates all_results_part4.mat.
% Automatically prints summary tables (code properties, required Eb/N0, coding
% gain, crossover points, and BER tables) and exports 6 crisp 300-DPI PNG figures
% into Part4-Channel-Coding/figures/ for direct inclusion in the LaTeX report.

close all;

%% 0. Locate Folders & Load Simulation Results
src_dir     = fileparts(mfilename('fullpath'));
part4_dir   = fileparts(src_dir);
results_dir = fullfile(part4_dir, 'results');
figures_dir = fullfile(part4_dir, 'figures');
export_figs = true;   % Auto-save 300-DPI PNGs into figures/

mat_path = fullfile(results_dir, 'all_results_part4.mat');
if exist(mat_path, 'file')
    load(mat_path);
else
    error('all_results_part4.mat not found at %s. Run main_part4.m first.', mat_path);
end

if export_figs && ~exist(figures_dir, 'dir')
    mkdir(figures_dir);
end

% High-contrast, colorblind-safe IEEE publication palette
c_blue    = [0.00, 0.36, 0.68];   % Deep Navy Blue  (Uncoded BPSK / QPSK)
c_orange  = [0.85, 0.28, 0.08];   % Vermilion       (Hamming (7,4) / QPSK+BCH)
c_green   = [0.00, 0.56, 0.36];   % Emerald Green   (Hamming (15,11) / 16-QAM+BCH)
c_purple  = [0.48, 0.16, 0.58];   % Royal Purple    (Uncoded 16-QAM)
c_teal    = [0.00, 0.58, 0.58];   % Teal            (Hamming (15,11) in Fig 5)
c_magenta = [0.78, 0.26, 0.58];   % Magenta         (Hamming (7,4) in Fig 5)
c_slate   = [0.35, 0.38, 0.42];   % Slate Gray      (Annotations & ref lines)

% Compute key analytical benchmarks once
cross_74           = find_crossover(ham.EbNo_fine, ham.theo_74_fine,        ham.theo_uncoded_fine);
cross_1511         = find_crossover(ham.EbNo_fine, ham.theo_1511_fine,      ham.theo_uncoded_fine);
cross_bch_vs_16qam = find_crossover(bch.EbNo_fine, bch.theo_16qam_bch_fine, bch.theo_16qam_uncoded_fine);
cross_bch_vs_qpsk  = find_crossover(bch.EbNo_fine, bch.theo_16qam_bch_fine, bch.theo_qpsk_uncoded_fine);

r4_bpsk_t   = find_ebno_at_ber(ham.EbNo_fine, ham.theo_uncoded_fine,       1e-4);
r5_bpsk_t   = find_ebno_at_ber(ham.EbNo_fine, ham.theo_uncoded_fine,       1e-5);
r4_h74_t    = find_ebno_at_ber(ham.EbNo_fine, ham.theo_74_fine,            1e-4);
r5_h74_t    = find_ebno_at_ber(ham.EbNo_fine, ham.theo_74_fine,            1e-5);
r4_h1511_t  = find_ebno_at_ber(ham.EbNo_fine, ham.theo_1511_fine,          1e-4);
r5_h1511_t  = find_ebno_at_ber(ham.EbNo_fine, ham.theo_1511_fine,          1e-5);
r4_16u_t    = find_ebno_at_ber(bch.EbNo_fine, bch.theo_16qam_uncoded_fine, 1e-4);
r5_16u_t    = find_ebno_at_ber(bch.EbNo_fine, bch.theo_16qam_uncoded_fine, 1e-5);
r4_16b_t    = find_ebno_at_ber(bch.EbNo_fine, bch.theo_16qam_bch_fine,     1e-4);
r5_16b_t    = find_ebno_at_ber(bch.EbNo_fine, bch.theo_16qam_bch_fine,     1e-5);
r4_qu_t     = find_ebno_at_ber(bch.EbNo_fine, bch.theo_qpsk_uncoded_fine,  1e-4);
r5_qu_t     = find_ebno_at_ber(bch.EbNo_fine, bch.theo_qpsk_uncoded_fine,  1e-5);
r4_qb_t     = find_ebno_at_ber(bch.EbNo_fine, bch.theo_qpsk_bch_fine,      1e-4);
r5_qb_t     = find_ebno_at_ber(bch.EbNo_fine, bch.theo_qpsk_bch_fine,      1e-5);

%% ========================================================================
%  COMMAND WINDOW SUMMARY TABLES (For Verification & LaTeX Report)
%  ========================================================================

fprintf('============================================================================\n');
fprintf('  TABLE 1: Channel Code Structural Parameters\n');
fprintf('============================================================================\n');
fprintf('  Code             | (n, k)    | Rate Rc | Rate Loss | d_min | t  | Asymp. HD Gain\n');
fprintf('  -----------------+-----------+---------+-----------+-------+----+---------------\n');
fprintf('  Hamming (7,4)    | (7, 4)    |  0.5714 |  -2.43 dB |   %d   | %2d |   %+5.2f dB\n', ...
        ham.codes(1).d_min, ham.codes(1).t, ham.codes(1).asymp_hard_gain_dB);
fprintf('  Hamming (15,11)  | (15, 11)  |  0.7333 |  -1.35 dB |   %d   | %2d |   %+5.2f dB\n', ...
        ham.codes(2).d_min, ham.codes(2).t, ham.codes(2).asymp_hard_gain_dB);
fprintf('  BCH (255,131)    | (255,131) |  0.5137 |  -2.89 dB | >=%2d  | %2d |   %+5.2f dB\n', ...
        bch.d_min_bound, bch.t, 10*log10(bch.Rc * (bch.t + 1)));
fprintf('============================================================================\n\n');

fprintf('============================================================================\n');
fprintf('  TABLE 2: Crossover Eb/N0 Points (Analytical)\n');
fprintf('============================================================================\n');
fprintf('  Hamming (7,4)  beats Uncoded BPSK   above Eb/N0 = %5.2f dB\n', cross_74);
fprintf('  Hamming (15,11) beats Uncoded BPSK  above Eb/N0 = %5.2f dB\n', cross_1511);
fprintf('  16-QAM+BCH beats Uncoded 16-QAM     above Eb/N0 = %5.2f dB\n', cross_bch_vs_16qam);
fprintf('  16-QAM+BCH beats Uncoded QPSK       above Eb/N0 = %5.2f dB\n', cross_bch_vs_qpsk);
fprintf('============================================================================\n\n');

schemes_tbl = { ...
    'Uncoded BPSK',            1.000, ham.EbNo_dB, ham.sim_uncoded,       ham.EbNo_fine, ham.theo_uncoded_fine; ...
    'BPSK + Hamming (7,4)',    4/7,   ham.EbNo_dB, ham.sim_74,            ham.EbNo_fine, ham.theo_74_fine; ...
    'BPSK + Hamming (15,11)',  11/15, ham.EbNo_dB, ham.sim_1511,          ham.EbNo_fine, ham.theo_1511_fine; ...
    'Uncoded 16-QAM',          4.000, bch.EbNo_dB, bch.sim_16qam_uncoded, bch.EbNo_fine, bch.theo_16qam_uncoded_fine; ...
    '16-QAM + BCH (255,131)',  bch.eta_16qam_coded, bch.EbNo_dB, bch.sim_16qam_bch, bch.EbNo_fine, bch.theo_16qam_bch_fine; ...
    'Uncoded QPSK',            2.000, bch.EbNo_dB, bch.sim_qpsk_uncoded,  bch.EbNo_fine, bch.theo_qpsk_uncoded_fine; ...
    'QPSK + BCH (255,131)',    bch.eta_qpsk_coded,  bch.EbNo_dB, bch.sim_qpsk_bch,  bch.EbNo_fine, bch.theo_qpsk_bch_fine ...
};

req4_sim = zeros(size(schemes_tbl, 1), 1);
req4_th  = zeros(size(schemes_tbl, 1), 1);
req5_sim = zeros(size(schemes_tbl, 1), 1);
req5_th  = zeros(size(schemes_tbl, 1), 1);

fprintf('=========================================================================================\n');
fprintf('  TABLE 3: Required Eb/N0 (dB) at BER = 1e-4 and 1e-5 (Sim / Theory)\n');
fprintf('=========================================================================================\n');
fprintf('  Scheme                   | eta (b/sym) | @1e-4 Sim/Theo (dB) | @1e-5 Sim/Theo (dB)\n');
fprintf('  -------------------------+-------------+---------------------+--------------------\n');
for i = 1:size(schemes_tbl, 1)
    req4_sim(i) = find_ebno_at_ber(schemes_tbl{i,3}, schemes_tbl{i,4}, 1e-4);
    req4_th(i)  = find_ebno_at_ber(schemes_tbl{i,5}, schemes_tbl{i,6}, 1e-4);
    req5_sim(i) = find_ebno_at_ber(schemes_tbl{i,3}, schemes_tbl{i,4}, 1e-5);
    req5_th(i)  = find_ebno_at_ber(schemes_tbl{i,5}, schemes_tbl{i,6}, 1e-5);
    fprintf('  %-24s |    %5.3f    |   %5.2f / %5.2f     |   %5.2f / %5.2f\n', ...
            schemes_tbl{i,1}, schemes_tbl{i,2}, req4_sim(i), req4_th(i), req5_sim(i), req5_th(i));
end
fprintf('=========================================================================================\n\n');

fprintf('=====================================================================================\n');
fprintf('  TABLE 4: Tasks 1 & 2 BER Verification (Simulated / Analytical)\n');
fprintf('=====================================================================================\n');
fprintf('Eb/N0 |    Uncoded BPSK     |  BPSK+Hamming(7,4)  | BPSK+Hamming(15,11)\n');
fprintf(' (dB) |     Sim / Theo      |     Sim / Theo      |     Sim / Theo\n');
fprintf('------+---------------------+---------------------+---------------------\n');
for val = [0, 2, 4, 6, 7, 8, 8.5, 9, 10]
    idx = find(abs(ham.EbNo_dB - val) < 1e-9, 1);
    if ~isempty(idx)
        fprintf(' %4.1f | %.2e / %.2e | %.2e / %.2e | %.2e / %.2e\n', val, ...
            ham.sim_uncoded(idx), ham.theo_uncoded(idx), ...
            ham.sim_74(idx),      ham.theo_74(idx), ...
            ham.sim_1511(idx),    ham.theo_1511(idx));
    end
end
fprintf('=====================================================================================\n\n');

fprintf('======================================================================================================\n');
fprintf('  TABLE 5: Task 3 BER Verification (Simulated / Analytical)\n');
fprintf('======================================================================================================\n');
fprintf('Eb/N0 |   Uncoded 16-QAM    | 16-QAM+BCH(255,131) |    Uncoded QPSK     |  QPSK+BCH(255,131)\n');
fprintf(' (dB) |     Sim / Theo      |     Sim / Theo      |     Sim / Theo      |     Sim / Theo\n');
fprintf('------+---------------------+---------------------+---------------------+---------------------\n');
for val = [2, 4, 4.5, 5, 5.5, 6, 7, 7.5, 8, 8.5, 9, 10, 12]
    idx = find(abs(bch.EbNo_dB - val) < 1e-9, 1);
    if ~isempty(idx)
        fprintf(' %4.1f | %.2e / %.2e | %.2e / %.2e | %.2e / %.2e | %.2e / %.2e\n', val, ...
            bch.sim_16qam_uncoded(idx), bch.theo_16qam_uncoded(idx), ...
            bch.sim_16qam_bch(idx),     bch.theo_16qam_bch(idx), ...
            bch.sim_qpsk_uncoded(idx),  bch.theo_qpsk_uncoded(idx), ...
            bch.sim_qpsk_bch(idx),      bch.theo_qpsk_bch(idx));
    end
end
fprintf('======================================================================================================\n\n');

%% ========================================================================
%  FIGURE 1: Task 1 - BPSK with (7,4) Hamming Code vs. Uncoded BPSK
%  (Shaded Rate-Loss vs. Coding-Gain Regions + Zoomed High-SNR Inset)
%  ========================================================================
f1 = figure('Name', 'Task 1: BPSK + Hamming (7,4)', 'Color', 'w', 'Position', [50, 60, 1040, 650]);
ax1 = axes('Position', [0.095, 0.12, 0.875, 0.79]);
hold(ax1, 'on');

% Subtle background shading separating Rate-Loss and Coding-Gain regions
patch(ax1, [0, cross_74, cross_74, 0], [1e-6, 1e-6, 1, 1], [0.99, 0.94, 0.93], ...
      'EdgeColor', 'none', 'HandleVisibility', 'off');
patch(ax1, [cross_74, 11, 11, cross_74], [1e-6, 1e-6, 1, 1], [0.93, 0.98, 0.95], ...
      'EdgeColor', 'none', 'HandleVisibility', 'off');

% Plot Theory + Crisp White-Filled Simulation Markers
semilogy(ax1, ham.EbNo_fine, ham.theo_uncoded_fine, '-', 'Color', c_blue, 'LineWidth', 2.2, ...
         'HandleVisibility', 'off');
plot_sim_crisp(ax1, ham.EbNo_dB, ham.sim_uncoded, 'o', c_blue, 7.2);

semilogy(ax1, ham.EbNo_fine, ham.theo_74_fine, '-', 'Color', c_orange, 'LineWidth', 2.2, ...
         'HandleVisibility', 'off');
plot_sim_crisp(ax1, ham.EbNo_dB, ham.sim_74, 's', c_orange, 7.2);

% Clean combined legend handles (showing both line AND marker clearly!)
h1_u = plot(ax1, NaN, NaN, '-o', 'Color', c_blue, 'LineWidth', 2.1, 'MarkerSize', 7.2, ...
            'MarkerFaceColor', 'w', 'DisplayName', 'Uncoded BPSK (Line = Theory, $\circ$ = Sim)');
h1_c = plot(ax1, NaN, NaN, '-s', 'Color', c_orange, 'LineWidth', 2.1, 'MarkerSize', 7.2, ...
            'MarkerFaceColor', 'w', 'DisplayName', 'BPSK + Hamming $(7,4)$ ($R_c=4/7$, $d_{\min}=3$)');

% Crossover line & top region banners (100% clear of curves)
xline(ax1, cross_74, '--', 'Color', c_slate, 'LineWidth', 1.3, 'HandleVisibility', 'off');
text(ax1, cross_74 - 0.15, 0.56, 'Rate-Loss Region (Coding Hurts)', ...
     'Color', [0.65, 0.20, 0.15], 'FontSize', 10, 'FontWeight', 'bold', ...
     'HorizontalAlignment', 'right');
text(ax1, cross_74 + 0.15, 0.56, sprintf('Coding Gain Region (Crossover = %.2f dB)', cross_74), ...
     'Color', [0.05, 0.45, 0.25], 'FontSize', 10, 'FontWeight', 'bold', ...
     'HorizontalAlignment', 'left');

% Reference BER lines
yline(ax1, 1e-4, ':', 'Color', c_slate, 'LineWidth', 1.1, 'HandleVisibility', 'off');
yline(ax1, 1e-5, ':', 'Color', c_slate, 'LineWidth', 1.0, 'HandleVisibility', 'off');
text(ax1, 10.85, 1.35e-4, '$\mathrm{BER} = 10^{-4}$', 'Interpreter', 'latex', ...
     'Color', c_slate, 'FontSize', 9.5, 'HorizontalAlignment', 'right');
text(ax1, 10.85, 1.35e-5, '$\mathrm{BER} = 10^{-5}$', 'Interpreter', 'latex', ...
     'Color', c_slate, 'FontSize', 9.5, 'HorizontalAlignment', 'right');

% Highlight zoom window on main axes
rectangle(ax1, 'Position', [7.3, 8e-6, 2.5, 4.92e-4], 'EdgeColor', [0.25 0.25 0.25], ...
          'LineStyle', '--', 'LineWidth', 1.0);

style_ber_axes(ax1, [0, 11], [1e-6, 1], ...
    'Task 1: BPSK with (7,4) Hamming Code vs. Uncoded BPSK over AWGN');
lg1 = legend(ax1, [h1_u, h1_c], 'Interpreter', 'latex', 'Location', 'northeast', ...
             'FontSize', 10.2, 'Box', 'on');
set(lg1, 'Color', 'w', 'EdgeColor', [0.7 0.7 0.7]);
% Slightly lower legend so it sits cleanly below the top region banner
lg1.Position(2) = lg1.Position(2) - 0.06;

% --- Zoomed Inset in Empty Lower-Left Corner ---
ax1_in = axes('Position', [0.155, 0.19, 0.365, 0.345], 'Color', 'w', 'Box', 'on');
hold(ax1_in, 'on');
semilogy(ax1_in, ham.EbNo_fine, ham.theo_uncoded_fine, '-', 'Color', c_blue, 'LineWidth', 2.0);
plot_sim_crisp(ax1_in, ham.EbNo_dB, ham.sim_uncoded, 'o', c_blue, 6.8);
semilogy(ax1_in, ham.EbNo_fine, ham.theo_74_fine, '-', 'Color', c_orange, 'LineWidth', 2.0);
plot_sim_crisp(ax1_in, ham.EbNo_dB, ham.sim_74, 's', c_orange, 6.8);
yline(ax1_in, 1e-4, '--', 'Color', [0.4 0.4 0.4], 'LineWidth', 1.0);

% Crisp coding-gain marker & callout inside inset
plot(ax1_in, [r4_h74_t, r4_bpsk_t], [1e-4, 1e-4], '-k', 'LineWidth', 2.0);
plot(ax1_in, [r4_h74_t, r4_bpsk_t], [1e-4, 1e-4], '|k', 'MarkerSize', 9, 'LineWidth', 1.8);
text(ax1_in, 7.42, 4.2e-5, sprintf('Gain @ 10^{-4}: +%.2f dB\n(%.2f vs. %.2f dB)', ...
     r4_bpsk_t - r4_h74_t, r4_h74_t, r4_bpsk_t), ...
     'FontSize', 8.8, 'FontWeight', 'bold', 'Color', [0.15 0.15 0.15], ...
     'BackgroundColor', [1 0.99 0.94], 'EdgeColor', [0.75 0.70 0.55], 'Margin', 3);

set(ax1_in, 'YScale', 'log', 'FontSize', 9, 'LineWidth', 1.0, ...
            'GridAlpha', 0.35, 'MinorGridAlpha', 0.15);
grid(ax1_in, 'on'); grid(ax1_in, 'minor');
xlim(ax1_in, [7.3, 9.8]); ylim(ax1_in, [8e-6, 5e-4]);
title(ax1_in, 'Zoom: Coding Gain Region (7.3-9.8 dB)', 'FontSize', 9.5, 'FontWeight', 'bold');
xlabel(ax1_in, '$E_b/N_0$ (dB)', 'Interpreter', 'latex', 'FontSize', 9.5);
ylabel(ax1_in, 'BER', 'Interpreter', 'latex', 'FontSize', 9.5);

save_fig(f1, figures_dir, 'fig1_bpsk_hamming74', export_figs);

%% ========================================================================
%  FIGURE 2: Task 2 - BPSK with (15,11) Hamming Code vs. Uncoded BPSK
%  (Exact MacWilliams Theory + Shaded Regions + Direct Gain Callouts)
%  ========================================================================
f2 = figure('Name', 'Task 2: BPSK + Hamming (15,11)', 'Color', 'w', 'Position', [80, 50, 1040, 650]);
ax2 = axes('Position', [0.095, 0.12, 0.875, 0.79]);
hold(ax2, 'on');

patch(ax2, [0, cross_1511, cross_1511, 0], [1e-6, 1e-6, 1, 1], [0.99, 0.94, 0.93], ...
      'EdgeColor', 'none', 'HandleVisibility', 'off');
patch(ax2, [cross_1511, 11, 11, cross_1511], [1e-6, 1e-6, 1, 1], [0.93, 0.98, 0.95], ...
      'EdgeColor', 'none', 'HandleVisibility', 'off');

semilogy(ax2, ham.EbNo_fine, ham.theo_uncoded_fine, '-', 'Color', c_blue, 'LineWidth', 2.2, ...
         'HandleVisibility', 'off');
plot_sim_crisp(ax2, ham.EbNo_dB, ham.sim_uncoded, 'o', c_blue, 7.2);

semilogy(ax2, ham.EbNo_fine, ham.theo_1511_fine, '-', 'Color', c_green, 'LineWidth', 2.2, ...
         'HandleVisibility', 'off');
plot_sim_crisp(ax2, ham.EbNo_dB, ham.sim_1511, '^', c_green, 7.4);

h2_u = plot(ax2, NaN, NaN, '-o', 'Color', c_blue, 'LineWidth', 2.1, 'MarkerSize', 7.2, ...
            'MarkerFaceColor', 'w', 'DisplayName', 'Uncoded BPSK (Line = Theory, $\circ$ = Sim)');
h2_c = plot(ax2, NaN, NaN, '-^', 'Color', c_green, 'LineWidth', 2.1, 'MarkerSize', 7.4, ...
            'MarkerFaceColor', 'w', 'DisplayName', 'BPSK + Hamming $(15,11)$ ($R_c=11/15$, $d_{\min}=3$)');

xline(ax2, cross_1511, '--', 'Color', c_slate, 'LineWidth', 1.3, 'HandleVisibility', 'off');
text(ax2, cross_1511 - 0.15, 0.56, 'Rate-Loss Region', ...
     'Color', [0.65, 0.20, 0.15], 'FontSize', 10, 'FontWeight', 'bold', ...
     'HorizontalAlignment', 'right');
text(ax2, cross_1511 + 0.15, 0.56, sprintf('Coding Gain Region (Crossover = %.2f dB)', cross_1511), ...
     'Color', [0.05, 0.45, 0.25], 'FontSize', 10, 'FontWeight', 'bold', ...
     'HorizontalAlignment', 'left');

yline(ax2, 1e-4, ':', 'Color', c_slate, 'LineWidth', 1.1, 'HandleVisibility', 'off');
yline(ax2, 1e-5, ':', 'Color', c_slate, 'LineWidth', 1.0, 'HandleVisibility', 'off');
text(ax2, 0.20, 1.4e-4, '$\mathrm{BER} = 10^{-4}$', 'Interpreter', 'latex', 'Color', c_slate, 'FontSize', 9.5);
text(ax2, 0.20, 1.4e-5, '$\mathrm{BER} = 10^{-5}$', 'Interpreter', 'latex', 'Color', c_slate, 'FontSize', 9.5);

% Direct coding-gain callout brackets at BER = 1e-4 and 1e-5
plot(ax2, [r4_h1511_t, r4_bpsk_t], [1e-4, 1e-4], '-k', 'LineWidth', 2.0, 'HandleVisibility', 'off');
plot(ax2, [r4_h1511_t, r4_bpsk_t], [1e-4, 1e-4], '|k', 'MarkerSize', 10, 'LineWidth', 1.8, 'HandleVisibility', 'off');
text(ax2, r4_bpsk_t + 0.22, 1.05e-4, sprintf('+%.2f dB @ 10^{-4}\n(%.2f vs. %.2f dB)', ...
     r4_bpsk_t - r4_h1511_t, r4_h1511_t, r4_bpsk_t), ...
     'FontSize', 9.2, 'FontWeight', 'bold', 'Color', [0.05 0.35 0.22], ...
     'BackgroundColor', [1 1 1], 'EdgeColor', c_green, 'Margin', 3);

plot(ax2, [r5_h1511_t, r5_bpsk_t], [1e-5, 1e-5], '-k', 'LineWidth', 2.0, 'HandleVisibility', 'off');
plot(ax2, [r5_h1511_t, r5_bpsk_t], [1e-5, 1e-5], '|k', 'MarkerSize', 10, 'LineWidth', 1.8, 'HandleVisibility', 'off');
text(ax2, r5_h1511_t - 0.25, 1.1e-5, sprintf('+%.2f dB @ 10^{-5}\n(%.2f vs. %.2f dB)', ...
     r5_bpsk_t - r5_h1511_t, r5_h1511_t, r5_bpsk_t), ...
     'FontSize', 9.2, 'FontWeight', 'bold', 'Color', [0.05 0.35 0.22], ...
     'HorizontalAlignment', 'right', 'BackgroundColor', [1 1 1], 'EdgeColor', c_green, 'Margin', 3);

style_ber_axes(ax2, [0, 11], [1e-6, 1], ...
    'Task 2: BPSK with (15,11) Hamming Code vs. Uncoded BPSK over AWGN');
lg2 = legend(ax2, [h2_u, h2_c], 'Interpreter', 'latex', 'Location', 'southwest', ...
             'FontSize', 10.2, 'Box', 'on');
set(lg2, 'Color', 'w', 'EdgeColor', [0.7 0.7 0.7]);

save_fig(f2, figures_dir, 'fig2_bpsk_hamming1511', export_figs);

%% ========================================================================
%  FIGURE 3: Combined Hamming Comparison - Uncoded vs (7,4) vs (15,11)
%  (Southwest Legend + Zoomed High-SNR Inset in Lower-Left / Upper-Right)
%  ========================================================================
f3 = figure('Name', 'Tasks 1 & 2 Combined: Hamming Comparison', 'Color', 'w', 'Position', [110, 45, 1040, 650]);
ax3 = axes('Position', [0.095, 0.12, 0.875, 0.79]);
hold(ax3, 'on');

semilogy(ax3, ham.EbNo_fine, ham.theo_uncoded_fine, '-', 'Color', c_blue, 'LineWidth', 2.2, ...
         'HandleVisibility', 'off');
plot_sim_crisp(ax3, ham.EbNo_dB, ham.sim_uncoded, 'o', c_blue, 7.0);

semilogy(ax3, ham.EbNo_fine, ham.theo_74_fine, '--', 'Color', c_orange, 'LineWidth', 2.2, ...
         'HandleVisibility', 'off');
plot_sim_crisp(ax3, ham.EbNo_dB, ham.sim_74, 's', c_orange, 7.0);

semilogy(ax3, ham.EbNo_fine, ham.theo_1511_fine, '-', 'Color', c_green, 'LineWidth', 2.3, ...
         'HandleVisibility', 'off');
plot_sim_crisp(ax3, ham.EbNo_dB, ham.sim_1511, '^', c_green, 7.2);

h3_u = plot(ax3, NaN, NaN, '-o', 'Color', c_blue, 'LineWidth', 2.1, 'MarkerSize', 7.0, ...
            'MarkerFaceColor', 'w', 'DisplayName', 'Uncoded BPSK ($R_c=1$)');
h3_74 = plot(ax3, NaN, NaN, '--s', 'Color', c_orange, 'LineWidth', 2.1, 'MarkerSize', 7.0, ...
             'MarkerFaceColor', 'w', 'DisplayName', 'Hamming $(7,4)$ ($R_c=0.57$, $-2.43$ dB loss)');
h3_15 = plot(ax3, NaN, NaN, '-^', 'Color', c_green, 'LineWidth', 2.2, 'MarkerSize', 7.2, ...
             'MarkerFaceColor', 'w', 'DisplayName', 'Hamming $(15,11)$ ($R_c=0.73$, $-1.35$ dB loss)');

yline(ax3, 1e-4, ':', 'Color', c_slate, 'LineWidth', 1.1, 'HandleVisibility', 'off');
yline(ax3, 1e-5, ':', 'Color', c_slate, 'LineWidth', 1.0, 'HandleVisibility', 'off');
text(ax3, 10.85, 1.35e-4, '$\mathrm{BER} = 10^{-4}$', 'Interpreter', 'latex', ...
     'Color', c_slate, 'FontSize', 9.5, 'HorizontalAlignment', 'right');
text(ax3, 10.85, 1.35e-5, '$\mathrm{BER} = 10^{-5}$', 'Interpreter', 'latex', ...
     'Color', c_slate, 'FontSize', 9.5, 'HorizontalAlignment', 'right');

rectangle(ax3, 'Position', [7.0, 5e-6, 2.8, 4.95e-4], 'EdgeColor', [0.25 0.25 0.25], ...
          'LineStyle', '--', 'LineWidth', 1.0);

style_ber_axes(ax3, [0, 11], [1e-6, 1], ...
    'BPSK Channel Coding Comparison: Uncoded vs. Hamming (7,4) vs. Hamming (15,11)');
lg3 = legend(ax3, [h3_u, h3_74, h3_15], 'Interpreter', 'latex', 'Location', 'northeast', ...
             'FontSize', 10.0, 'Box', 'on');
set(lg3, 'Color', 'w', 'EdgeColor', [0.7 0.7 0.7]);

% --- Zoomed Inset in Empty Lower-Left Corner ---
ax3_in = axes('Position', [0.155, 0.19, 0.38, 0.36], 'Color', 'w', 'Box', 'on');
hold(ax3_in, 'on');
semilogy(ax3_in, ham.EbNo_fine, ham.theo_uncoded_fine, '-', 'Color', c_blue, 'LineWidth', 2.0);
plot_sim_crisp(ax3_in, ham.EbNo_dB, ham.sim_uncoded, 'o', c_blue, 6.5);
semilogy(ax3_in, ham.EbNo_fine, ham.theo_74_fine, '--', 'Color', c_orange, 'LineWidth', 2.0);
plot_sim_crisp(ax3_in, ham.EbNo_dB, ham.sim_74, 's', c_orange, 6.5);
semilogy(ax3_in, ham.EbNo_fine, ham.theo_1511_fine, '-', 'Color', c_green, 'LineWidth', 2.1);
plot_sim_crisp(ax3_in, ham.EbNo_dB, ham.sim_1511, '^', c_green, 6.8);
yline(ax3_in, 1e-4, '--', 'Color', [0.4 0.4 0.4], 'LineWidth', 1.0);

plot(ax3_in, [r4_h1511_t, r4_bpsk_t], [1e-4, 1e-4], '-k', 'LineWidth', 1.8);
plot(ax3_in, [r4_h1511_t, r4_h74_t, r4_bpsk_t], [1e-4, 1e-4, 1e-4], '|k', 'MarkerSize', 9, 'LineWidth', 1.6);
text(ax3_in, 7.08, 1.35e-5, sprintf('@ 10^{-4}:\n(15,11): %.2f dB (+%.2f dB)\n(7,4):   %.2f dB (+%.2f dB)\nUncoded: %.2f dB', ...
     r4_h1511_t, r4_bpsk_t - r4_h1511_t, r4_h74_t, r4_bpsk_t - r4_h74_t, r4_bpsk_t), ...
     'FontSize', 8.2, 'FontName', 'Consolas', 'Color', [0.12 0.12 0.12], ...
     'BackgroundColor', [1 0.99 0.95], 'EdgeColor', [0.75 0.72 0.62], 'Margin', 3);

set(ax3_in, 'YScale', 'log', 'FontSize', 9, 'LineWidth', 1.0, ...
            'GridAlpha', 0.35, 'MinorGridAlpha', 0.15);
grid(ax3_in, 'on'); grid(ax3_in, 'minor');
xlim(ax3_in, [7.0, 9.8]); ylim(ax3_in, [5e-6, 5e-4]);
title(ax3_in, 'Zoom: High-SNR Separation (7.0-9.8 dB)', 'FontSize', 9.5, 'FontWeight', 'bold');
xlabel(ax3_in, '$E_b/N_0$ (dB)', 'Interpreter', 'latex', 'FontSize', 9.5);
ylabel(ax3_in, 'BER', 'Interpreter', 'latex', 'FontSize', 9.5);

save_fig(f3, figures_dir, 'fig3_bpsk_hamming_comparison', export_figs);

%% ========================================================================
%  FIGURE 4: Task 3 - 16-QAM + BCH(255,131) vs. Uncoded & Encoded QPSK
%  (Zero-Overlap Northeast Legend + Dense 0.25 dB Waterfall + Crossover Zoom)
%  ========================================================================
f4 = figure('Name', 'Task 3: 16-QAM + BCH(255,131) vs QPSK', 'Color', 'w', 'Position', [140, 40, 1080, 660]);
ax4 = axes('Position', [0.09, 0.12, 0.88, 0.79]);
hold(ax4, 'on');

% Use 0.5 dB subset for uncoded curves (uncluttered) & full 0.25 dB grid for steep BCH waterfalls
is_half_dB = abs(bch.EbNo_dB * 2 - round(bch.EbNo_dB * 2)) < 1e-6;

semilogy(ax4, bch.EbNo_fine, bch.theo_16qam_uncoded_fine, '-', 'Color', c_purple, 'LineWidth', 2.1, ...
         'HandleVisibility', 'off');
plot_sim_crisp(ax4, bch.EbNo_dB(is_half_dB), bch.sim_16qam_uncoded(is_half_dB), 's', c_purple, 6.8);

semilogy(ax4, bch.EbNo_fine, bch.theo_16qam_bch_fine, '-', 'Color', c_green, 'LineWidth', 2.4, ...
         'HandleVisibility', 'off');
plot_sim_crisp(ax4, bch.EbNo_dB, bch.sim_16qam_bch, '^', c_green, 7.2);

semilogy(ax4, bch.EbNo_fine, bch.theo_qpsk_uncoded_fine, '--', 'Color', c_blue, 'LineWidth', 2.1, ...
         'HandleVisibility', 'off');
plot_sim_crisp(ax4, bch.EbNo_dB(is_half_dB), bch.sim_qpsk_uncoded(is_half_dB), 'o', c_blue, 6.8);

semilogy(ax4, bch.EbNo_fine, bch.theo_qpsk_bch_fine, '-.', 'Color', c_orange, 'LineWidth', 2.3, ...
         'HandleVisibility', 'off');
plot_sim_crisp(ax4, bch.EbNo_dB, bch.sim_qpsk_bch, 'd', c_orange, 7.2);

% Clean combined legend entries (1 column in empty top-right -- ZERO overlap!)
h4_16u = plot(ax4, NaN, NaN, '-s', 'Color', c_purple, 'LineWidth', 2.1, 'MarkerSize', 6.8, ...
              'MarkerFaceColor', 'w', 'DisplayName', 'Uncoded 16-QAM ($\eta = 4.00$ b/sym)');
h4_16b = plot(ax4, NaN, NaN, '-^', 'Color', c_green, 'LineWidth', 2.3, 'MarkerSize', 7.2, ...
              'MarkerFaceColor', 'w', 'DisplayName', '16-QAM + BCH$(255,131)$ ($\eta = 2.05$ b/sym)');
h4_qu  = plot(ax4, NaN, NaN, '--o', 'Color', c_blue, 'LineWidth', 2.1, 'MarkerSize', 6.8, ...
              'MarkerFaceColor', 'w', 'DisplayName', 'Uncoded QPSK ($\eta = 2.00$ b/sym)');
h4_qb  = plot(ax4, NaN, NaN, '-.d', 'Color', c_orange, 'LineWidth', 2.2, 'MarkerSize', 7.2, ...
              'MarkerFaceColor', 'w', 'DisplayName', 'QPSK + BCH$(255,131)$ ($\eta = 1.03$ b/sym)');

yline(ax4, 1e-4, ':', 'Color', c_slate, 'LineWidth', 1.1, 'HandleVisibility', 'off');
yline(ax4, 1e-5, ':', 'Color', c_slate, 'LineWidth', 1.0, 'HandleVisibility', 'off');
text(ax4, 13.85, 1.35e-4, '$\mathrm{BER} = 10^{-4}$', 'Interpreter', 'latex', ...
     'Color', c_slate, 'FontSize', 9.5, 'HorizontalAlignment', 'right');
text(ax4, 13.85, 1.35e-5, '$\mathrm{BER} = 10^{-5}$', 'Interpreter', 'latex', ...
     'Color', c_slate, 'FontSize', 9.5, 'HorizontalAlignment', 'right');

% Direct horizontal coding-gain & comparison brackets at BER = 1e-4
% (A) 16-QAM + BCH vs. Uncoded 16-QAM (+3.77 dB)
plot(ax4, [r4_16b_t, r4_16u_t], [1e-4, 1e-4], '-k', 'LineWidth', 1.8, 'HandleVisibility', 'off');
plot(ax4, [r4_16b_t, r4_16u_t], [1e-4, 1e-4], '|k', 'MarkerSize', 9, 'LineWidth', 1.6, 'HandleVisibility', 'off');
text(ax4, 0.5*(r4_16b_t + r4_16u_t), 2.1e-4, sprintf('BCH Gain vs. 16-QAM:\n+%.2f dB @ 10^{-4}', r4_16u_t - r4_16b_t), ...
     'FontSize', 8.8, 'FontWeight', 'bold', 'Color', [0.05 0.40 0.25], ...
     'HorizontalAlignment', 'center', 'BackgroundColor', [1 1 1], 'EdgeColor', c_green, 'Margin', 2.5);

% (B) QPSK + BCH vs. 16-QAM + BCH (~3.32 dB power vs. 2x throughput)
plot(ax4, [r4_qb_t, r4_16b_t], [3e-5, 3e-5], '-', 'Color', c_orange, 'LineWidth', 1.7, 'HandleVisibility', 'off');
plot(ax4, [r4_qb_t, r4_16b_t], [3e-5, 3e-5], '|', 'Color', c_orange, 'MarkerSize', 9, 'LineWidth', 1.6, 'HandleVisibility', 'off');
text(ax4, 0.5*(r4_qb_t + r4_16b_t) - 0.15, 1.2e-5, sprintf('%.2f dB gap\n(half throughput)', r4_16b_t - r4_qb_t), ...
     'FontSize', 8.5, 'FontWeight', 'bold', 'Color', [0.68 0.20 0.05], ...
     'HorizontalAlignment', 'center', 'BackgroundColor', [1 1 1], 'EdgeColor', c_orange, 'Margin', 2.5);

% Highlight equal-spectral-efficiency crossover zoom box
rectangle(ax4, 'Position', [7.8, 4e-6, 2.2, 5.96e-4], 'EdgeColor', [0.25 0.25 0.25], ...
          'LineStyle', '--', 'LineWidth', 1.0);

style_ber_axes(ax4, [0, 14], [1e-6, 1], ...
    'Task 3: 16-QAM with (255,131) BCH Code vs. Uncoded and BCH-Encoded QPSK');
lg4 = legend(ax4, [h4_16u, h4_16b, h4_qu, h4_qb], 'Interpreter', 'latex', ...
             'Location', 'northeast', 'FontSize', 9.8, 'Box', 'on');
set(lg4, 'Color', 'w', 'EdgeColor', [0.7 0.7 0.7]);

% --- Zoomed Inset in Empty Lower-Left Corner (Left of QPSK+BCH cliff!) ---
ax4_in = axes('Position', [0.135, 0.185, 0.24, 0.33], 'Color', 'w', 'Box', 'on');
hold(ax4_in, 'on');
semilogy(ax4_in, bch.EbNo_fine, bch.theo_16qam_bch_fine, '-', 'Color', c_green, 'LineWidth', 2.1);
plot_sim_crisp(ax4_in, bch.EbNo_dB, bch.sim_16qam_bch, '^', c_green, 6.4);
semilogy(ax4_in, bch.EbNo_fine, bch.theo_qpsk_uncoded_fine, '--', 'Color', c_blue, 'LineWidth', 2.0);
plot_sim_crisp(ax4_in, bch.EbNo_dB(is_half_dB), bch.sim_qpsk_uncoded(is_half_dB), 'o', c_blue, 6.2);
xline(ax4_in, cross_bch_vs_qpsk, ':', 'Color', c_slate, 'LineWidth', 1.1);
yline(ax4_in, 1e-5, '--', 'Color', [0.45 0.45 0.45], 'LineWidth', 0.9);

plot(ax4_in, [r5_16b_t, r5_qu_t], [1e-5, 1e-5], '-k', 'LineWidth', 1.7);
text(ax4_in, 9.92, 3.0e-4, sprintf('Cross: %.2f dB\n+%.2f dB @10^{-5}', ...
     cross_bch_vs_qpsk, r5_qu_t - r5_16b_t), ...
     'FontSize', 7.8, 'FontWeight', 'bold', 'Color', [0.1 0.1 0.1], ...
     'HorizontalAlignment', 'right', 'BackgroundColor', [1 0.99 0.95], ...
     'EdgeColor', [0.75 0.70 0.58], 'Margin', 2);

set(ax4_in, 'YScale', 'log', 'FontSize', 8.5, 'LineWidth', 1.0, ...
            'GridAlpha', 0.35, 'MinorGridAlpha', 0.15);
grid(ax4_in, 'on'); grid(ax4_in, 'minor');
xlim(ax4_in, [7.8, 10.0]); ylim(ax4_in, [4e-6, 6e-4]);
title(ax4_in, 'Zoom: Equal-Rate Crossover', 'FontSize', 8.8, 'FontWeight', 'bold');
xlabel(ax4_in, '$E_b/N_0$ (dB)', 'Interpreter', 'latex', 'FontSize', 8.8);
ylabel(ax4_in, 'BER', 'Interpreter', 'latex', 'FontSize', 8.8);

save_fig(f4, figures_dir, 'fig4_16qam_bch_vs_qpsk', export_figs);

%% ========================================================================
%  FIGURE 5: Master Overview - All Part 4 Coded & Uncoded Schemes
%  (Combined Line+Marker Legend in Empty Northeast + Crisp Visual Separation)
%  ========================================================================
f5 = figure('Name', 'Part 4 Summary: All Coded & Uncoded Schemes', 'Color', 'w', 'Position', [170, 35, 1080, 660]);
ax5 = axes('Position', [0.09, 0.12, 0.88, 0.79]);
hold(ax5, 'on');

% Plot curves + simulation markers
semilogy(ax5, bch.EbNo_fine, bch.theo_qpsk_bch_fine, '-', 'Color', c_orange, 'LineWidth', 2.2, 'HandleVisibility', 'off');
plot_sim_crisp(ax5, bch.EbNo_dB, bch.sim_qpsk_bch, 'd', c_orange, 6.8);

semilogy(ax5, ham.EbNo_fine, ham.theo_1511_fine, '-', 'Color', c_teal, 'LineWidth', 2.1, 'HandleVisibility', 'off');
plot_sim_crisp(ax5, ham.EbNo_dB, ham.sim_1511, '^', c_teal, 6.8);

semilogy(ax5, ham.EbNo_fine, ham.theo_74_fine, '--', 'Color', c_magenta, 'LineWidth', 2.0, 'HandleVisibility', 'off');
plot_sim_crisp(ax5, ham.EbNo_dB, ham.sim_74, 's', c_magenta, 6.5);

semilogy(ax5, ham.EbNo_fine, ham.theo_uncoded_fine, '-', 'Color', c_blue, 'LineWidth', 2.1, 'HandleVisibility', 'off');
plot_sim_crisp(ax5, ham.EbNo_dB, ham.sim_uncoded, 'o', c_blue, 6.5);

semilogy(ax5, bch.EbNo_fine, bch.theo_16qam_bch_fine, '-', 'Color', c_green, 'LineWidth', 2.3, 'HandleVisibility', 'off');
plot_sim_crisp(ax5, bch.EbNo_dB, bch.sim_16qam_bch, 'p', c_green, 8.0);

semilogy(ax5, bch.EbNo_fine, bch.theo_16qam_uncoded_fine, '--', 'Color', c_purple, 'LineWidth', 2.1, 'HandleVisibility', 'off');
plot_sim_crisp(ax5, bch.EbNo_dB(is_half_dB), bch.sim_16qam_uncoded(is_half_dB), 'x', c_purple, 7.2);

% Combined line+marker legend handles (ordered left-to-right at BER = 1e-5!)
h5 = gobjects(6, 1);
h5(1) = plot(ax5, NaN, NaN, '-d',  'Color', c_orange,  'LineWidth', 2.1, 'MarkerSize', 6.8, 'MarkerFaceColor', 'w', 'DisplayName', 'QPSK + BCH$(255,131)$ ($\eta=1.03$ b/sym)');
h5(2) = plot(ax5, NaN, NaN, '-^',  'Color', c_teal,    'LineWidth', 2.1, 'MarkerSize', 6.8, 'MarkerFaceColor', 'w', 'DisplayName', 'BPSK + Hamming$(15,11)$ ($\eta=0.73$ b/sym)');
h5(3) = plot(ax5, NaN, NaN, '-p',  'Color', c_green,   'LineWidth', 2.2, 'MarkerSize', 8.0, 'MarkerFaceColor', 'w', 'DisplayName', '16-QAM + BCH$(255,131)$ ($\eta=2.05$ b/sym)');
h5(4) = plot(ax5, NaN, NaN, '--s', 'Color', c_magenta, 'LineWidth', 2.0, 'MarkerSize', 6.5, 'MarkerFaceColor', 'w', 'DisplayName', 'BPSK + Hamming$(7,4)$ ($\eta=0.57$ b/sym)');
h5(5) = plot(ax5, NaN, NaN, '-o',  'Color', c_blue,    'LineWidth', 2.1, 'MarkerSize', 6.5, 'MarkerFaceColor', 'w', 'DisplayName', 'Uncoded BPSK / QPSK ($\eta=1.0 / 2.0$ b/sym)');
h5(6) = plot(ax5, NaN, NaN, '--x', 'Color', c_purple,  'LineWidth', 2.1, 'MarkerSize', 7.2, 'MarkerFaceColor', 'w', 'DisplayName', 'Uncoded 16-QAM ($\eta=4.00$ b/sym)');

yline(ax5, 1e-4, ':', 'Color', c_slate, 'LineWidth', 1.1, 'HandleVisibility', 'off');
yline(ax5, 1e-5, ':', 'Color', c_slate, 'LineWidth', 1.0, 'HandleVisibility', 'off');
text(ax5, 0.20, 1.35e-4, '$\mathrm{BER} = 10^{-4}$', 'Interpreter', 'latex', 'Color', c_slate, 'FontSize', 9.5);
text(ax5, 0.20, 1.35e-5, '$\mathrm{BER} = 10^{-5}$', 'Interpreter', 'latex', 'Color', c_slate, 'FontSize', 9.5);

% Clean style key in empty lower-left
text(ax5, 0.25, 2.2e-6, 'Lines = Analytical Theory   |   Markers = Monte Carlo Simulation', ...
     'FontSize', 9.2, 'Color', [0.25 0.25 0.25], 'BackgroundColor', [0.98 0.98 0.99], ...
     'EdgeColor', [0.78 0.78 0.80], 'Margin', 4);

style_ber_axes(ax5, [0, 14], [1e-6, 1], ...
    'Part 4 Master Overview: All Coded and Uncoded Schemes over AWGN');
lg5 = legend(ax5, h5, 'Interpreter', 'latex', 'Location', 'northeast', ...
             'FontSize', 9.6, 'Box', 'on');
set(lg5, 'Color', 'w', 'EdgeColor', [0.7 0.7 0.7]);

save_fig(f5, figures_dir, 'fig5_all_coded_schemes', export_figs);

%% ========================================================================
%  FIGURE 6 (NEW): Executive Dashboard - Required Eb/N0 & Shannon Plane
%  ========================================================================
f6 = figure('Name', 'Part 4 Executive Summary: Coding Gain & Shannon Efficiency Plane', ...
            'Color', 'w', 'Position', [60, 60, 1320, 560]);

% --- Panel (a): Required Eb/N0 Bar Chart at BER = 1e-4 and 1e-5 ---
ax6a = subplot(1, 2, 1);
set(ax6a, 'Position', [0.165, 0.14, 0.345, 0.74]);
hold(ax6a, 'on');

labels_bar = { ...
    'QPSK + BCH(255,131)', ...
    'BPSK + Hamming(15,11)', ...
    '16-QAM + BCH(255,131)', ...
    'BPSK + Hamming(7,4)', ...
    'Uncoded BPSK / QPSK', ...
    'Uncoded 16-QAM' ...
};
eb4_vals = [r4_qb_t, r4_h1511_t, r4_16b_t, r4_h74_t, r4_bpsk_t, r4_16u_t];
eb5_vals = [r5_qb_t, r5_h1511_t, r5_16b_t, r5_h74_t, r5_bpsk_t, r5_16u_t];
gains_5  = [r5_qu_t - r5_qb_t, r5_bpsk_t - r5_h1511_t, r5_16u_t - r5_16b_t, ...
            r5_bpsk_t - r5_h74_t, 0, 0];

y_pos = 1:length(labels_bar);
b_h = barh(ax6a, y_pos, [eb4_vals(:), eb5_vals(:)], 0.78, 'grouped');
b_h(1).FaceColor = [0.22, 0.50, 0.76];
b_h(2).FaceColor = [0.06, 0.24, 0.45];
b_h(1).EdgeColor = 'none';
b_h(2).EdgeColor = 'none';

for k_i = 1:length(labels_bar)
    text(ax6a, eb4_vals(k_i) + 0.12, y_pos(k_i) - 0.16, sprintf(' %.2f dB', eb4_vals(k_i)), ...
         'FontSize', 8.0, 'Color', [0.22 0.42 0.65], 'VerticalAlignment', 'middle');
    if gains_5(k_i) > 0
        lbl_txt = sprintf(' %.2f dB (+%.2f dB)', eb5_vals(k_i), gains_5(k_i));
    else
        lbl_txt = sprintf(' %.2f dB (baseline)', eb5_vals(k_i));
    end
    text(ax6a, eb5_vals(k_i) + 0.12, y_pos(k_i) + 0.16, lbl_txt, ...
         'FontSize', 8.5, 'FontWeight', 'bold', 'Color', [0.10 0.10 0.10], ...
         'VerticalAlignment', 'middle');
end

set(ax6a, 'YTick', y_pos, 'YTickLabel', labels_bar, 'YDir', 'reverse', ...
          'FontSize', 10, 'LineWidth', 1.0, 'Box', 'on', 'XGrid', 'on', 'GridAlpha', 0.3);
xlim(ax6a, [0, 19.2]);
xlabel(ax6a, 'Required $E_b/N_0$ (dB) [Lower is Better]', 'Interpreter', 'latex', 'FontSize', 11.5);
title(ax6a, '(a) Power Efficiency & Coding Gain Summary', 'FontSize', 11.5, 'FontWeight', 'bold');
legend(ax6a, {'@ $\mathrm{BER} = 10^{-4}$', '@ $\mathrm{BER} = 10^{-5}$'}, ...
       'Interpreter', 'latex', 'Location', 'northeast', 'FontSize', 9.2);

% --- Panel (b): Power-Bandwidth Efficiency Plane vs. Shannon Capacity ---
ax6b = subplot(1, 2, 2);
set(ax6b, 'Position', [0.585, 0.14, 0.385, 0.74]);
hold(ax6b, 'on');

eta_shannon = linspace(0.05, 4.4, 400);
ebno_shannon_dB = 10 * log10((2.^eta_shannon - 1) ./ eta_shannon);

% Shade infeasible region (beyond Shannon capacity)
fill(ax6b, [-3, ebno_shannon_dB, -3], [0.05, eta_shannon, 4.4], [0.94, 0.95, 0.96], ...
     'EdgeColor', 'none', 'HandleVisibility', 'off');
plot(ax6b, ebno_shannon_dB, eta_shannon, '-k', 'LineWidth', 2.2, ...
     'DisplayName', 'AWGN Shannon Capacity Limit');
xline(ax6b, -1.59, ':', 'Color', [0.45 0.45 0.45], 'LineWidth', 1.2, 'HandleVisibility', 'off');
text(ax6b, -1.35, 3.85, {'Ultimate Limit', '-1.59 dB'}, 'FontSize', 8.5, 'Color', [0.35 0.35 0.35]);
text(ax6b, -0.5, 2.55, {'Infeasible', 'Region'}, 'FontSize', 9.5, 'FontWeight', 'bold', ...
     'Color', [0.55 0.58 0.62], 'HorizontalAlignment', 'center');

% Plot operating points at BER = 1e-5: (Req Eb/N0, eta, marker, color, label, [dx, dy], halign)
pts = {
    r5_bpsk_t,  1.000, 'o', c_blue,    'Uncoded BPSK',      [ 0.30,  0.02], 'left';
    r5_qu_t,    2.000, 'o', c_blue,    'Uncoded QPSK',      [ 0.30,  0.00], 'left';
    r5_16u_t,   4.000, 's', c_purple,  'Uncoded 16-QAM',    [-0.38,  0.00], 'right';
    r5_h74_t,   4/7,   's', c_magenta, 'BPSK+Ham(7,4)',     [ 0.30, -0.06], 'left';
    r5_h1511_t, 11/15, '^', c_teal,    'BPSK+Ham(15,11)',   [-0.35, -0.02], 'right';
    r5_16b_t,   bch.eta_16qam_coded, 'p', c_green,  '16-QAM+BCH', [-0.35,  0.22], 'right';
    r5_qb_t,    bch.eta_qpsk_coded,  'd', c_orange, 'QPSK+BCH',   [-0.25,  0.25], 'right';
};

% Dashed movement arrows from uncoded to coded operating points
quiver(ax6b, r5_16u_t, 4.000, r5_16b_t - r5_16u_t, bch.eta_16qam_coded - 4.000, 0.94, ...
       '--', 'Color', c_green, 'LineWidth', 1.4, 'MaxHeadSize', 0.14, 'HandleVisibility', 'off');
quiver(ax6b, r5_qu_t,  2.000, r5_qb_t  - r5_qu_t,  bch.eta_qpsk_coded  - 2.000, 0.93, ...
       '--', 'Color', c_orange, 'LineWidth', 1.4, 'MaxHeadSize', 0.16, 'HandleVisibility', 'off');
quiver(ax6b, r5_bpsk_t, 1.000, r5_h1511_t - r5_bpsk_t, 11/15 - 1.000, 0.88, ...
       '--', 'Color', c_teal, 'LineWidth', 1.3, 'MaxHeadSize', 0.35, 'HandleVisibility', 'off');

for p_i = 1:size(pts, 1)
    msz = 8.5;
    if strcmp(pts{p_i,3}, 'p'), msz = 10.5; end
    plot(ax6b, pts{p_i,1}, pts{p_i,2}, pts{p_i,3}, 'Color', pts{p_i,4}, ...
         'MarkerFaceColor', pts{p_i,4}, 'MarkerEdgeColor', 'k', ...
         'MarkerSize', msz, 'LineWidth', 1.0, 'HandleVisibility', 'off');
    off = pts{p_i,6};
    text(ax6b, pts{p_i,1} + off(1), pts{p_i,2} + off(2), pts{p_i,5}, ...
         'FontSize', 8.8, 'FontWeight', 'bold', 'Color', pts{p_i,4}, ...
         'HorizontalAlignment', pts{p_i,7});
end

set(ax6b, 'FontSize', 10, 'LineWidth', 1.0, 'Box', 'on', 'GridAlpha', 0.35);
grid(ax6b, 'on');
xlim(ax6b, [-2.5, 15.2]); ylim(ax6b, [0.1, 4.4]);
xlabel(ax6b, 'Required $E_b/N_0$ at $\mathrm{BER} = 10^{-5}$ (dB)', 'Interpreter', 'latex', 'FontSize', 11.5);
ylabel(ax6b, 'Spectral Efficiency $\eta = k_{\mathrm{mod}} R_c$ (info bits/sym)', 'Interpreter', 'latex', 'FontSize', 11.5);
title(ax6b, '(b) Power-Bandwidth Plane vs. Shannon Limit', 'FontSize', 11.5, 'FontWeight', 'bold');
legend(ax6b, 'Location', 'northwest', 'FontSize', 9.2);

save_fig(f6, figures_dir, 'fig6_coding_gain_and_efficiency', export_figs);

fprintf('All 6 high-clarity figures exported to: %s\n', figures_dir);

%% ========================================================================
%  LOCAL HELPER FUNCTIONS
%  ========================================================================

function plot_sim_crisp(ax, ebno, ber, marker, color_rgb, msize)
    valid = ber > 0;
    if strcmp(marker, 'x')
        semilogy(ax, ebno(valid), ber(valid), marker, 'Color', color_rgb, ...
                 'MarkerSize', msize, 'LineWidth', 1.8, 'HandleVisibility', 'off');
    else
        semilogy(ax, ebno(valid), ber(valid), marker, 'Color', color_rgb, ...
                 'MarkerFaceColor', 'w', 'MarkerSize', msize, ...
                 'LineWidth', 1.6, 'HandleVisibility', 'off');
    end
end

function style_ber_axes(ax, x_lims, y_lims, title_str)
    set(ax, 'YScale', 'log', 'FontSize', 11.5, 'LineWidth', 1.1, 'Box', 'on', ...
            'GridColor', [0.72 0.72 0.72], 'GridAlpha', 0.55, ...
            'MinorGridColor', [0.82 0.82 0.82], 'MinorGridAlpha', 0.25, ...
            'TickDir', 'in');
    grid(ax, 'on'); grid(ax, 'minor');
    xlim(ax, x_lims);
    ylim(ax, y_lims);
    xlabel(ax, '$E_b/N_0$ (dB) [Energy per Information Bit]', 'Interpreter', 'latex', 'FontSize', 13);
    ylabel(ax, 'Bit Error Rate (BER)', 'Interpreter', 'latex', 'FontSize', 13);
    title(ax, title_str, 'FontSize', 13, 'FontWeight', 'bold');
end

function ebno_req = find_ebno_at_ber(ebno_vec, ber_vec, target)
    % Log-linear interpolation to find Eb/N0 (dB) where BER crosses 'target'
    idx = find(ber_vec > 0 & ber_vec <= target, 1, 'first');
    if isempty(idx) || idx == 1 || ber_vec(idx - 1) <= 0
        ebno_req = NaN;
        return;
    end
    y1 = log10(ber_vec(idx - 1));
    y2 = log10(ber_vec(idx));
    x1 = ebno_vec(idx - 1);
    x2 = ebno_vec(idx);
    ebno_req = x1 + (log10(target) - y1) * (x2 - x1) / (y2 - y1);
end

function ebno_cross = find_crossover(ebno_vec, ber_coded, ber_ref)
    % Finds Eb/N0 (dB) where ber_coded first drops below ber_ref
    diff_v = ber_coded - ber_ref;
    idx    = find(diff_v <= 0, 1, 'first');
    if isempty(idx) || idx == 1
        ebno_cross = NaN;
        return;
    end
    x1 = ebno_vec(idx - 1);
    x2 = ebno_vec(idx);
    d1 = diff_v(idx - 1);
    d2 = diff_v(idx);
    ebno_cross = x1 - d1 * (x2 - x1) / (d2 - d1);
end

function save_fig(fig_handle, out_dir, base_name, do_export)
    if do_export
        out_path = fullfile(out_dir, [base_name '.png']);
        exportgraphics(fig_handle, out_path, 'Resolution', 300, 'BackgroundColor', 'white');
    end
end
