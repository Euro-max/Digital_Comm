%% Digital Communications Project - Part 4 (Channel Coding)
% Master Plotting & Reporting Script
%
% Can be run standalone anytime after main_part4.m generates all_results_part4.mat.
% Automatically prints summary tables (code properties, required Eb/N0, coding
% gain, crossover points, and BER tables) and exports 300-DPI PNG figures into
% part_4/figures/ for direct inclusion in the LaTeX report.

close all;

%% 0. Locate Folders & Load Simulation Results
src_dir     = fileparts(mfilename('fullpath'));
part4_dir   = fileparts(src_dir);
results_dir = fullfile(part4_dir, 'results');
figures_dir = fullfile(part4_dir, 'figures');
export_figs = true;   % Auto-save 300-DPI PNGs into part_4/figures/

mat_path = fullfile(results_dir, 'all_results_part4.mat');
if exist(mat_path, 'file')
    load(mat_path);
else
    error('all_results_part4.mat not found at %s. Run main_part4.m first.', mat_path);
end

if export_figs && ~exist(figures_dir, 'dir')
    mkdir(figures_dir);
end

% Consistent colorblind-friendly palette (matching Part 1)
c_blue   = [0.0000, 0.4470, 0.7410];   % Uncoded BPSK / Uncoded QPSK
c_orange = [0.8500, 0.3250, 0.0980];   % Hamming (7,4) / BCH-Encoded QPSK
c_green  = [0.4660, 0.6740, 0.1880];   % Hamming (15,11) / 16-QAM + BCH
c_purple = [0.4940, 0.1840, 0.5560];   % Uncoded 16-QAM
c_dark   = [0.2000, 0.2000, 0.2000];

%% ========================================================================
%  COMMAND WINDOW SUMMARY TABLES (For Verification & LaTeX Report)
%  ========================================================================

% --- Table 1: Channel Code Parameters ---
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

% --- Table 2: Crossover SNRs & Required Eb/N0 at BER = 1e-4 and 1e-5 ---
cross_74   = find_crossover(ham.EbNo_fine, ham.theo_74_fine,   ham.theo_uncoded_fine);
cross_1511 = find_crossover(ham.EbNo_fine, ham.theo_1511_fine, ham.theo_uncoded_fine);
cross_bch_vs_16qam = find_crossover(bch.EbNo_fine, bch.theo_16qam_bch_fine, bch.theo_16qam_uncoded_fine);
cross_bch_vs_qpsk  = find_crossover(bch.EbNo_fine, bch.theo_16qam_bch_fine, bch.theo_qpsk_uncoded_fine);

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

fprintf('=========================================================================================\n');
fprintf('  TABLE 3: Required Eb/N0 (dB) at BER = 1e-4 and 1e-5 (Sim / Theory)\n');
fprintf('=========================================================================================\n');
fprintf('  Scheme                   | eta (b/sym) | @1e-4 Sim/Theo (dB) | @1e-5 Sim/Theo (dB)\n');
fprintf('  -------------------------+-------------+---------------------+--------------------\n');
for i = 1:size(schemes_tbl, 1)
    r4_s = find_ebno_at_ber(schemes_tbl{i,3}, schemes_tbl{i,4}, 1e-4);
    r4_t = find_ebno_at_ber(schemes_tbl{i,5}, schemes_tbl{i,6}, 1e-4);
    r5_s = find_ebno_at_ber(schemes_tbl{i,3}, schemes_tbl{i,4}, 1e-5);
    r5_t = find_ebno_at_ber(schemes_tbl{i,5}, schemes_tbl{i,6}, 1e-5);
    fprintf('  %-24s |    %5.3f    |   %5.2f / %5.2f     |   %5.2f / %5.2f\n', ...
            schemes_tbl{i,1}, schemes_tbl{i,2}, r4_s, r4_t, r5_s, r5_t);
end
fprintf('=========================================================================================\n\n');

% --- Table 4: Selected BER Values for Tasks 1 & 2 ---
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

% --- Table 5: Selected BER Values for Task 3 ---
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
%  ========================================================================
f1 = figure('Name', 'Task 1: BPSK + Hamming (7,4)', 'Color', 'w', 'Position', [60, 80, 900, 580]);
hold on;
semilogy(ham.EbNo_fine, ham.theo_uncoded_fine, '-', 'Color', c_blue, 'LineWidth', 1.9, ...
         'DisplayName', 'Uncoded BPSK (Theory)');
plot_sim_nonzero(ham.EbNo_dB, ham.sim_uncoded, 'o', c_blue, 7.5, 'Uncoded BPSK (Sim)');

semilogy(ham.EbNo_fine, ham.theo_74_fine, '-', 'Color', c_orange, 'LineWidth', 1.9, ...
         'DisplayName', 'BPSK + Hamming (7,4) (Theory, $R_c = 4/7$)');
plot_sim_nonzero(ham.EbNo_dB, ham.sim_74, 's', c_orange, 7.5, 'BPSK + Hamming (7,4) (Sim)');

if ~isnan(cross_74)
    xline(cross_74, ':', sprintf('Crossover \\approx %.2f dB', cross_74), ...
          'Color', [0.35 0.35 0.35], 'LineWidth', 1.3, ...
          'LabelVerticalAlignment', 'bottom', 'HandleVisibility', 'off');
end
yline(1e-4, '--', 'BER = 10^{-4}', 'Color', [0.45 0.45 0.45], ...
      'LabelHorizontalAlignment', 'left', 'HandleVisibility', 'off');

style_ber_axes([0, 11], [2e-6, 1], ...
    'Task 1: BPSK with (7,4) Hamming Code vs. Uncoded BPSK over AWGN');
legend('Interpreter', 'latex', 'Location', 'northeast', 'FontSize', 10.5);
hold off;
save_fig(f1, figures_dir, 'fig1_bpsk_hamming74', export_figs);

%% ========================================================================
%  FIGURE 2: Task 2 - BPSK with (15,11) Hamming Code vs. Uncoded BPSK
%  ========================================================================
f2 = figure('Name', 'Task 2: BPSK + Hamming (15,11)', 'Color', 'w', 'Position', [100, 70, 900, 580]);
hold on;
semilogy(ham.EbNo_fine, ham.theo_uncoded_fine, '-', 'Color', c_blue, 'LineWidth', 1.9, ...
         'DisplayName', 'Uncoded BPSK (Theory)');
plot_sim_nonzero(ham.EbNo_dB, ham.sim_uncoded, 'o', c_blue, 7.5, 'Uncoded BPSK (Sim)');

semilogy(ham.EbNo_fine, ham.theo_1511_fine, '-', 'Color', c_green, 'LineWidth', 1.9, ...
         'DisplayName', 'BPSK + Hamming (15,11) (Theory, $R_c = 11/15$)');
plot_sim_nonzero(ham.EbNo_dB, ham.sim_1511, '^', c_green, 7.5, 'BPSK + Hamming (15,11) (Sim)');

if ~isnan(cross_1511)
    xline(cross_1511, ':', sprintf('Crossover \\approx %.2f dB', cross_1511), ...
          'Color', [0.35 0.35 0.35], 'LineWidth', 1.3, ...
          'LabelVerticalAlignment', 'bottom', 'HandleVisibility', 'off');
end
yline(1e-4, '--', 'BER = 10^{-4}', 'Color', [0.45 0.45 0.45], ...
      'LabelHorizontalAlignment', 'left', 'HandleVisibility', 'off');

style_ber_axes([0, 11], [2e-6, 1], ...
    'Task 2: BPSK with (15,11) Hamming Code vs. Uncoded BPSK over AWGN');
legend('Interpreter', 'latex', 'Location', 'northeast', 'FontSize', 10.5);
hold off;
save_fig(f2, figures_dir, 'fig2_bpsk_hamming1511', export_figs);

%% ========================================================================
%  FIGURE 3: Combined Hamming Comparison - Uncoded vs (7,4) vs (15,11)
%  ========================================================================
f3 = figure('Name', 'Tasks 1 & 2 Combined: Hamming Comparison', 'Color', 'w', 'Position', [140, 60, 920, 600]);
hold on;
semilogy(ham.EbNo_fine, ham.theo_uncoded_fine, '-', 'Color', c_blue, 'LineWidth', 1.9, ...
         'DisplayName', 'Uncoded BPSK (Theory)');
plot_sim_nonzero(ham.EbNo_dB, ham.sim_uncoded, 'o', c_blue, 7.5, 'Uncoded BPSK (Sim)');

semilogy(ham.EbNo_fine, ham.theo_74_fine, '--', 'Color', c_orange, 'LineWidth', 1.9, ...
         'DisplayName', 'Hamming (7,4) (Theory, $R_c = 4/7$)');
plot_sim_nonzero(ham.EbNo_dB, ham.sim_74, 's', c_orange, 7.5, 'Hamming (7,4) (Sim)');

semilogy(ham.EbNo_fine, ham.theo_1511_fine, '-.', 'Color', c_green, 'LineWidth', 2.0, ...
         'DisplayName', 'Hamming (15,11) (Theory, $R_c = 11/15$)');
plot_sim_nonzero(ham.EbNo_dB, ham.sim_1511, '^', c_green, 7.5, 'Hamming (15,11) (Sim)');

yline(1e-4, '--', 'BER = 10^{-4}', 'Color', [0.45 0.45 0.45], ...
      'LabelHorizontalAlignment', 'left', 'HandleVisibility', 'off');
yline(1e-5, ':', 'BER = 10^{-5}', 'Color', [0.45 0.45 0.45], ...
      'LabelHorizontalAlignment', 'left', 'HandleVisibility', 'off');

style_ber_axes([0, 11], [2e-6, 1], ...
    'BPSK Channel Coding Comparison: Uncoded vs. Hamming (7,4) vs. Hamming (15,11)');
legend('Interpreter', 'latex', 'Location', 'northeast', 'FontSize', 9.5, 'NumColumns', 2);
hold off;
save_fig(f3, figures_dir, 'fig3_bpsk_hamming_comparison', export_figs);

%% ========================================================================
%  FIGURE 4: Task 3 - 16-QAM + BCH(255,131) vs. Uncoded/Encoded QPSK
%  ========================================================================
f4 = figure('Name', 'Task 3: 16-QAM + BCH(255,131) vs QPSK', 'Color', 'w', 'Position', [180, 50, 960, 620]);
hold on;
semilogy(bch.EbNo_fine, bch.theo_16qam_uncoded_fine, '-', 'Color', c_purple, 'LineWidth', 1.8, ...
         'DisplayName', 'Uncoded 16-QAM (Theory, $\eta = 4.00$ b/sym)');
plot_sim_nonzero(bch.EbNo_dB, bch.sim_16qam_uncoded, 's', c_purple, 7.0, ...
                 'Uncoded 16-QAM (Sim)');

semilogy(bch.EbNo_fine, bch.theo_16qam_bch_fine, '-', 'Color', c_green, 'LineWidth', 2.0, ...
         'DisplayName', '16-QAM + BCH(255,131) (Theory, $\eta = 2.05$ b/sym)');
plot_sim_nonzero(bch.EbNo_dB, bch.sim_16qam_bch, '^', c_green, 7.5, ...
                 '16-QAM + BCH(255,131) (Sim)');

semilogy(bch.EbNo_fine, bch.theo_qpsk_uncoded_fine, '--', 'Color', c_blue, 'LineWidth', 1.8, ...
         'DisplayName', 'Uncoded QPSK (Theory, $\eta = 2.00$ b/sym)');
plot_sim_nonzero(bch.EbNo_dB, bch.sim_qpsk_uncoded, 'o', c_blue, 7.0, ...
                 'Uncoded QPSK (Sim)');

semilogy(bch.EbNo_fine, bch.theo_qpsk_bch_fine, '-.', 'Color', c_orange, 'LineWidth', 2.0, ...
         'DisplayName', 'QPSK + BCH(255,131) (Theory, $\eta = 1.03$ b/sym)');
plot_sim_nonzero(bch.EbNo_dB, bch.sim_qpsk_bch, 'd', c_orange, 7.5, ...
                 'QPSK + BCH(255,131) (Sim)');

yline(1e-4, '--', 'BER = 10^{-4}', 'Color', [0.45 0.45 0.45], ...
      'LabelHorizontalAlignment', 'left', 'HandleVisibility', 'off');
yline(1e-5, ':', 'BER = 10^{-5}', 'Color', [0.45 0.45 0.45], ...
      'LabelHorizontalAlignment', 'left', 'HandleVisibility', 'off');

style_ber_axes([0, 14], [2e-6, 1], ...
    'Task 3: 16-QAM with (255,131) BCH Code vs. Uncoded and BCH-Encoded QPSK');
legend('Interpreter', 'latex', 'Location', 'northeast', 'FontSize', 9.0, 'NumColumns', 2);
hold off;
save_fig(f4, figures_dir, 'fig4_16qam_bch_vs_qpsk', export_figs);

%% ========================================================================
%  FIGURE 5: Master Summary - All Part 4 Coded & Uncoded Schemes
%  ========================================================================
f5 = figure('Name', 'Part 4 Summary: All Coded & Uncoded Schemes', 'Color', 'w', 'Position', [220, 40, 980, 620]);
hold on;

semilogy(bch.EbNo_fine, bch.theo_qpsk_bch_fine, '-', 'Color', c_orange, 'LineWidth', 1.9, ...
         'DisplayName', 'QPSK + BCH(255,131) ($\eta=1.03$)');
plot_sim_nonzero(bch.EbNo_dB, bch.sim_qpsk_bch, 'd', c_orange, 6.5, '');

semilogy(ham.EbNo_fine, ham.theo_1511_fine, '-', 'Color', [0.00 0.60 0.50], 'LineWidth', 1.8, ...
         'DisplayName', 'BPSK + Hamming(15,11) ($\eta=0.73$)');
plot_sim_nonzero(ham.EbNo_dB, ham.sim_1511, '^', [0.00 0.60 0.50], 6.5, '');

semilogy(ham.EbNo_fine, ham.theo_74_fine, '--', 'Color', [0.80 0.40 0.70], 'LineWidth', 1.8, ...
         'DisplayName', 'BPSK + Hamming(7,4) ($\eta=0.57$)');
plot_sim_nonzero(ham.EbNo_dB, ham.sim_74, 's', [0.80 0.40 0.70], 6.5, '');

semilogy(ham.EbNo_fine, ham.theo_uncoded_fine, '-', 'Color', c_blue, 'LineWidth', 1.8, ...
         'DisplayName', 'Uncoded BPSK / QPSK ($\eta=1, 2$)');
plot_sim_nonzero(ham.EbNo_dB, ham.sim_uncoded, 'o', c_blue, 6.5, '');

semilogy(bch.EbNo_fine, bch.theo_16qam_bch_fine, '-', 'Color', c_green, 'LineWidth', 2.0, ...
         'DisplayName', '16-QAM + BCH(255,131) ($\eta=2.05$)');
plot_sim_nonzero(bch.EbNo_dB, bch.sim_16qam_bch, 'p', c_green, 8.0, '');

semilogy(bch.EbNo_fine, bch.theo_16qam_uncoded_fine, '--', 'Color', c_purple, 'LineWidth', 1.8, ...
         'DisplayName', 'Uncoded 16-QAM ($\eta=4.00$)');
plot_sim_nonzero(bch.EbNo_dB, bch.sim_16qam_uncoded, 'x', c_purple, 7.5, '');

yline(1e-4, '--', 'BER = 10^{-4}', 'Color', [0.45 0.45 0.45], ...
      'LabelHorizontalAlignment', 'left', 'HandleVisibility', 'off');
yline(1e-5, ':', 'BER = 10^{-5}', 'Color', [0.45 0.45 0.45], ...
      'LabelHorizontalAlignment', 'left', 'HandleVisibility', 'off');

style_ber_axes([0, 14], [2e-6, 1], ...
    'Part 4 Overview: All Coded and Uncoded Schemes (Lines = Theory, Markers = Sim)');
legend('Interpreter', 'latex', 'Location', 'northeast', 'FontSize', 9.5);
hold off;
save_fig(f5, figures_dir, 'fig5_all_coded_schemes', export_figs);

fprintf('All 5 figures exported to: %s\n', figures_dir);

%% ========================================================================
%  LOCAL HELPER FUNCTIONS
%  ========================================================================

function plot_sim_nonzero(ebno, ber, marker, color_rgb, msize, disp_name)
    valid = ber > 0;
    if isempty(disp_name)
        semilogy(ebno(valid), ber(valid), marker, 'Color', color_rgb, ...
                 'MarkerSize', msize, 'LineWidth', 1.4, 'HandleVisibility', 'off');
    else
        semilogy(ebno(valid), ber(valid), marker, 'Color', color_rgb, ...
                 'MarkerSize', msize, 'LineWidth', 1.4, 'DisplayName', disp_name);
    end
end

function style_ber_axes(x_lims, y_lims, title_str)
    set(gca, 'YScale', 'log', 'FontSize', 11.5, 'LineWidth', 1.1, 'Box', 'on');
    grid on; grid minor;
    xlim(x_lims);
    ylim(y_lims);
    xlabel('$E_b/N_0$ (dB) [Energy per Information Bit]', 'Interpreter', 'latex', 'FontSize', 13);
    ylabel('Bit Error Rate (BER)', 'Interpreter', 'latex', 'FontSize', 13);
    title(title_str, 'FontSize', 12.5, 'FontWeight', 'bold');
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
        set(fig_handle, 'PaperPositionMode', 'auto');
        print(fig_handle, fullfile(out_dir, [base_name '.png']), '-dpng', '-r300');
    end
end
