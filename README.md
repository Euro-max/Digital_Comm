# Digital Communications Projects — EECE 3rd Year

**Cairo University — Faculty of Engineering**  
**Electronics and Communications Engineering Department (EECE)**  
**Course:** EECG331 — Advanced Communication Systems / Digital Communications  
**Academic Year:** 2026/2027  
**Course Instructor:** Dr. Mohammed Khairy | **Teaching Assistant:** Eng. Mohammed Khaled

---

## 👥 Team Members

| Student Name | Student ID | Section | Bench Number (BN) |
| :--- | :---: | :---: | :---: |
| **Ahmed Wael Mohammed** | 91240930 | 1 | 16 |
| **Adham Mohamed ElSadiq** | 91240142 | 1 | 17 |
| **Kerolos Samir Karas** | 91240586 | 3 | 7 |

---

## 📌 Repository Overview & Project Deliverables

This repository consolidates all **four parts** of the EECG331 Digital Communications course project, progressing from single-carrier baseband AWGN modulation to Rayleigh flat fading, multi-carrier OFDM over frequency-selective fading, and forward error correction (FEC) channel coding.

| Part | Topic & Scope | Source Branch | Directory | Deliverables & Status |
| :---: | :--- | :---: | :--- | :--- |
| **Part 1** | **Single-Carrier Digital Modulation over AWGN**<br>BPSK, QPSK (Gray vs. Non-Gray), 8-PSK, 16-QAM, Coherent BFSK + Welch PSD | `part-1` | [`Part1-Single-Carrier-Modulation/`](./Part1-Single-Carrier-Modulation) | ✅ Complete: [Spec](./Part1-Single-Carrier-Modulation/specs/Project%20part%201%202027.pdf) · [Code](./Part1-Single-Carrier-Modulation/src) · [Results](./Part1-Single-Carrier-Modulation/results) · [Report (38 pp.)](./Part1-Single-Carrier-Modulation/report/Single-Carrier%20Digital%20Modulation.pdf) |
| **Part 2** | **Rayleigh Flat Fading Channel Performance**<br>Passband BPSK, QPSK, 16-QAM with ZF channel inversion & `bertool` validation | `part-2` | [`Part2-Rayleigh-Flat-Fading/`](./Part2-Rayleigh-Flat-Fading) | ✅ Complete: [Spec](./Part2-Rayleigh-Flat-Fading/specs/Project%20Part%202%202027.pdf) · [Code](./Part2-Rayleigh-Flat-Fading/code) · [Results](./Part2-Rayleigh-Flat-Fading/results) · [Report (28 pp.)](./Part2-Rayleigh-Flat-Fading/report/PartII_DigitalComm_.pdf) |
| **Part 3** | **OFDM over Flat & Frequency-Selective Fading**<br>256-subcarrier OFDM (BPSK & 16-QAM), uncoded vs. rate-1/5 repetition code + interleaving | `Part3` | [`Part3-OFDM-Fading-Channels/`](./Part3-OFDM-Fading-Channels) | ⚠️ Code Ready: [Code (`Part3.m`)](./Part3-OFDM-Fading-Channels/src/Part3.m) *(Spec PDF, saved plots, and report PDF pending)* |
| **Part 4** | **Channel Coding Performance over AWGN**<br>BPSK + Hamming $(7,4)$ & $(15,11)$; 16-QAM + BCH $(255,131)$ vs. QPSK | `part_4` | [`Part4-Channel-Coding/`](./Part4-Channel-Coding) | ✅ Complete: [Spec](./Part4-Channel-Coding/specs/Project%20part%204%202027.pdf) · [Code](./Part4-Channel-Coding/src) · [Figures](./Part4-Channel-Coding/figures) · [Report (37 pp.)](./Part4-Channel-Coding/report/Part4_Channel_Coding_Report.pdf) |

---

## 📂 Repository Directory Structure

```text
Digital_Comm/
├── .gitignore
├── README.md                                          # Master documentation for all 4 projects (this file)
│
├── Part1-Single-Carrier-Modulation/                   # Project Part 1 (AWGN Single-Carrier Modulation)
│   ├── README.md                                      # Detailed Part 1 documentation & formulas
│   ├── specs/Project part 1 2027.pdf                  # Official specification sheet
│   ├── src/                                           # Modular MATLAB simulator (main.m, mapper.m, awgn_channel.m, demapper.m, ...)
│   ├── results/                                       # Exported BER/PSD/constellation plots (.png) & all_results_part1.mat
│   └── report/
│       ├── Single-Carrier Digital Modulation.pdf      # Final 38-page technical report (with Appendix A source code)
│       └── Single-Carrier Digital Modulation.tex      # LaTeX source
│
├── Part2-Rayleigh-Flat-Fading/                        # Project Part 2 (Rayleigh Flat Fading)
│   ├── specs/Project Part 2 2027.pdf                  # Official specification sheet
│   ├── code/                                          # Passband TX.m, rayleigh_channel.m, RX.m, Main.m, bertool wrapper
│   ├── results/                                       # Constellation snapshots (before/after ZF) & BER validation plots
│   └── report/
│       └── PartII_DigitalComm_.pdf                    # Final 28-page technical report
│
├── Part3-OFDM-Fading-Channels/                        # Project Part 3 (OFDM Fading & Repetition Coding)
│   └── src/
│       └── Part3.m                                    # 256-subcarrier OFDM Monte Carlo simulation (8 branches)
│
└── Part4-Channel-Coding/                              # Project Part 4 (Hamming & BCH Channel Coding)
    ├── specs/Project part 4 2027.pdf                  # Official specification sheet
    ├── src/                                           # main_part4.m, part4_hamming_bpsk.m, part4_bch_16qam.m, plots_part4.m, ...
    ├── results/all_results_part4.mat                  # Saved Monte Carlo + analytical datasets
    ├── figures/                                       # 6 publication-quality 300-DPI plots (fig1–fig6, incl. zoomed insets & Shannon plane)
    └── report/
        ├── Part4_Channel_Coding_Report.pdf            # Final 37-page technical report (with Table A.1 & complete Appendix A source code)
        └── Part4_Channel_Coding_Report.tex            # LaTeX source
```

---

## 🔬 Technical Summary of All Four Parts

### Part 1 — Single-Carrier Digital Modulation over AWGN
- **Lead:** Adham Mohamed ElSadiq | **Folder:** [`Part1-Single-Carrier-Modulation/`](./Part1-Single-Carrier-Modulation) | **Detailed Docs:** [`Part1-Single-Carrier-Modulation/README.md`](./Part1-Single-Carrier-Modulation/README.md)
- **System Model:** Pure baseband equivalent AWGN transceiver (`mapper` → `awgn_channel` strictly via `randn` → minimum-Euclidean-distance ML `demapper` → BER calculator), with $N = 1.2 \times 10^6$ bits per $E_b/N_0$ point over $-2\text{ to }15\text{ dB}$ (`rng(42)`).
- **Tasks Covered:**
  1. **Multi-Modulation BER Comparison:** BPSK, Gray QPSK, Gray 8-PSK, and Gray 16-QAM simulated vs. theoretical BER / tight nearest-neighbor bounds.
  2. **QPSK Bit Mapping Study:** Gray mapping (Fig. 2, $P_b = p$) vs. non-Gray mapping (Fig. 3, $P_b = \frac{3}{2}p - p^2$), confirming a $1.5\times$ high-SNR BER penalty ($\approx 0.2\text{ dB}$) at identical symbol error rate.
  3. **Coherent Orthogonal BFSK:** Orthonormal basis functions $\phi_i(t) = \sqrt{2/T_b}\cos(2\pi f_i t)$, midpoint carrier $f_c = (n_c + 1.5)/T_b$, baseband equivalents $s_{1,2,\text{bb}}(t) = \sqrt{2E_b/T_b}\,e^{\mp j\pi t/T_b}$, BER vs. $Q(\sqrt{E_b/N_0})$ ($+3.0\text{ dB}$ penalty vs. BPSK), and Welch PSD estimate confirming discrete lines at $f = \pm 1/(2T_b)$ and $1/f^4$ sidelobe decay.

| Scheme | Theory $E_b/N_0$ @ $10^{-4}$ | Simulated $E_b/N_0$ @ $10^{-4}$ | Penalty vs. BPSK |
| :--- | :---: | :---: | :---: |
| **BPSK** | 8.40 dB | 8.41 dB | 0.0 dB |
| **QPSK (Gray)** | 8.40 dB | 8.35 dB | 0.0 dB |
| **QPSK (Non-Gray, Fig. 3)** | 8.63 dB | 8.51 dB | +0.2 dB |
| **8-PSK (Gray)** | 11.72 dB | 11.71 dB | +3.3 dB |
| **16-QAM (Gray)** | 12.20 dB | 12.20 dB | +3.8 dB |
| **BFSK (Coherent)** | 11.41 dB | 11.33 dB | +3.0 dB |

---

### Part 2 — Digital Modulation over Rayleigh Flat Fading Channels
- **Lead:** Ahmed Wael Mohammed | **Folder:** [`Part2-Rayleigh-Flat-Fading/`](./Part2-Rayleigh-Flat-Fading)
- **System Model:** Modular passband transceiver (`TX.m` → `rayleigh_channel.m` → `RX.m`, driven by `Main.m`) with $N = 100{,}000$ bits per SNR point over $E_b/N_0 = 0 : 2 : 30\text{ dB}$, symbol duration $T_s = 1\text{ ms}$, carrier $f_c = 10\text{ kHz}$, sampling rate $f_s = 200\text{ kHz}$ ($L = 200$ samples/symbol).
- **Channel & Receiver:** Flat slow Rayleigh fading $h_k = h_r + j h_i$ with $h_r, h_i \sim \mathcal{N}(0, 1/2)$ ($\mathbb{E}[|h|^2] = 1$), Zero-Forcing (ZF) channel inversion $y_{\text{inv}}(t) = y(t)/h(t)$ under perfect CSI, carrier correlation, and hard decision decoding.
- **Tasks & Key Findings Covered:**
  1. Complete theoretical derivation of Rayleigh amplitude PDF $p_R(r) = 2re^{-r^2}$, uniform phase PDF, exponential power gain PDF $p_W(w) = e^{-w}$, and exact closed-form Rayleigh BER formulas for BPSK, QPSK, and 16-QAM.
  2. Constellation plots before and after ZF channel inversion at $E_b/N_0 = 5\text{ dB}$ and $15\text{ dB}$ (`plot_constellation.m`).
  3. Independent BER verification via MATLAB `bertool` wrapper (`berapp_bpsk_rayleigh.m`) matching built-in exact Rayleigh curves across $0\text{--}30\text{ dB}$.
  4. Quantitative analysis of the severe Rayleigh fading penalty ($P_e \propto 1/\bar{\gamma}$ instead of exponential decay; $\sim 16.5\text{ dB}$ penalty for 16-QAM at $\text{BER} = 10^{-3}$) and irreducible BER error floor under imperfect channel estimation ($\hat{h} = h + e$).

---

### Part 3 — OFDM over Rayleigh Flat & Frequency-Selective Fading
- **Lead:** Kerolos Samir Karas | **Folder:** [`Part3-OFDM-Fading-Channels/`](./Part3-OFDM-Fading-Channels)
- **System Model (`src/Part3.m`):** 256-subcarrier OFDM transceiver simulated over $30{,}000$ frames per SNR across $E_b/N_0 = -4 : 2 : 20\text{ dB}$ using parallel execution (`parfor`), comparing **8 system branches**:
  - **Modulations:** BPSK ($256$ coded bits/OFDM symbol) and 16-QAM ($1024$ coded bits/OFDM symbol).
  - **Coding & Interleaving:** Uncoded vs. Rate-$1/5$ repetition code ($51$ info bits + $1$ pad for BPSK; $204$ info bits + $4$ pad for 16-QAM) with matrix block interleaving (`32×8` for BPSK, `32×32` for 16-QAM) and majority-voting hard decoding (threshold $\ge 3$).
  - **Channels:** Rayleigh flat fading (single complex tap $h$ across all 256 subcarriers) vs. frequency-selective fading (256 independent Rayleigh subchannel gains $h_k \sim \mathcal{CN}(0,1)$ with per-subcarrier ZF equalization).
- **Key Insight:** Under flat fading, all 5 repetitions experience the same deep fade so repetition coding yields minimal diversity gain; under frequency-selective fading + interleaving, the 5 copies see independent subchannel fades, delivering steep diversity-order-5 BER decay verified against analytical `berfading` + majority-voting curves.

---

### Part 4 — Channel Coding Performance over AWGN (Hamming & BCH Codes)
- **Lead:** Adham Mohamed ElSadiq | **Folder:** [`Part4-Channel-Coding/`](./Part4-Channel-Coding)
- **System Model:** Direct extension of Part 1's baseband AWGN architecture where $E_b/N_0$ is strictly defined per **information bit** ($E_b = E_s / (k_{\text{mod}} R_c)$, $E_c/N_0 = R_c \cdot E_b/N_0$), using adaptive Monte Carlo stopping (`main_part4.m`).
- **Tasks & Key Findings Covered:**
  1. **Task 1 — BPSK + Hamming $(7,4)$** ($R_c = 4/7$, rate loss $-2.43\text{ dB}$, MATLAB `encode`/`decode`): Proven algebraically and verified programmatically via `hammgen` that **$d_{\min} = 3$** ($t = 1$). Crosses uncoded BPSK only at $5.85\text{ dB}$, yielding a modest $+0.32\text{ dB}$ gain at $10^{-4}$ (asymptotic hard-decision limit $+0.58\text{ dB}$) — **generally not recommended** for hard-decision links.
  2. **Task 2 — BPSK + Hamming $(15,11)$** ($R_c = 11/15$, rate loss $-1.35\text{ dB}$): Same $d_{\min} = 3$ ($t = 1$), but higher rate shifts crossover down to $4.15\text{ dB}$ and achieves $+0.97\text{ dB}$ gain at $10^{-4}$ / $+1.15\text{ dB}$ at $10^{-5}$ (limit $+1.66\text{ dB}$) — **clearly recommended** when transmit time is disregarded.
  3. **Task 3 — 16-QAM + BCH $(255,131)$** ($R_c = 131/255$, $t = 18$, $d_{\min} \ge 37$, MATLAB `comm.BCHEncoder`/`comm.BCHDecoder`): Steep waterfall saves $+3.77\text{ dB}$ at $10^{-4}$ and $+4.55\text{ dB}$ at $10^{-5}$ vs. uncoded 16-QAM. Compared to **BCH-encoded QPSK** ($\eta = 1.03\text{ b/sym}$), encoded QPSK saves $\sim 3.3\text{ dB}$ at half the throughput; compared to **uncoded QPSK** (equal spectral efficiency $\eta \approx 2\text{ b/sym}$), coded 16-QAM crosses below at $8.45\text{ dB}$ and gains $+0.71\text{ dB}$ at $10^{-5}$ with zero bandwidth expansion.

| Scheme | $\eta$ (info b/sym) | Req. $E_b/N_0$ @ $10^{-4}$ (Sim / Theo) | Req. $E_b/N_0$ @ $10^{-5}$ (Sim / Theo) | Coding Gain @ $10^{-4}$ / $10^{-5}$ |
| :--- | :---: | :---: | :---: | :---: |
| **Uncoded BPSK** | 1.000 | 8.37 / 8.40 dB | 9.60 / 9.59 dB | 0.00 / 0.00 dB |
| **BPSK + Hamming $(7,4)$** | 0.571 | 8.09 / 8.08 dB | 9.15 / 9.17 dB | +0.31 / +0.41 dB |
| **BPSK + Hamming $(15,11)$** | 0.733 | 7.43 / 7.43 dB | 8.45 / 8.43 dB | +0.97 / +1.15 dB |
| **Uncoded 16-QAM** | 4.000 | 12.21 / 12.20 dB | 13.48 / 13.43 dB | 0.00 / 0.00 dB |
| **16-QAM + BCH $(255,131)$** | 2.055 | 8.42 / 8.43 dB | 8.80 / 8.88 dB | +3.77 / +4.56 dB |
| **Uncoded QPSK** | 2.000 | 8.43 / 8.40 dB | 9.61 / 9.59 dB | 0.00 / 0.00 dB |
| **QPSK + BCH $(255,131)$** | 1.027 | 5.10 / 5.11 dB | 5.50 / 5.50 dB | +3.29 / +4.09 dB |

---

## 🚀 How to Run the Simulations

### Prerequisites
- **MATLAB** R2021a or newer (R2024a verified)
- **Communications Toolbox** (required for Parts 2 `bertool`/`comm.ConstellationDiagram`, Part 3 `pskmod`/`qammod`/`matintrlv`/`berfading`, and Part 4 `encode`/`decode`/`comm.BCHEncoder`/`comm.BCHDecoder`; Part 1 is completely toolbox-free)
- **Parallel Computing Toolbox** *(optional, speeds up `parfor` in Part 3)*

### Quick-Start Commands (in MATLAB)
```matlab
% Part 1 — Single-Carrier Modulation over AWGN
cd 'Part1-Single-Carrier-Modulation/src'
main        % Full simulation + saves all_results_part1.mat + generates all figures
plots       % Instant re-plotting from saved results

% Part 2 — Rayleigh Flat Fading (edit mod_scheme = 'BPSK' | 'QPSK' | '16QAM' inside script)
cd 'Part2-Rayleigh-Flat-Fading/code'
Main                 % Runs passband BER sweep vs. theoretical Rayleigh curve
plot_constellation   % Displays TX, pre-ZF, and post-ZF constellations

% Part 3 — OFDM over Flat & Frequency-Selective Fading
cd 'Part3-OFDM-Fading-Channels/src'
Part3       % Runs all 8 OFDM branches (30,000 frames/SNR) and plots comparison figures

% Part 4 — Channel Coding (Hamming & BCH)
cd 'Part4-Channel-Coding/src'
main_part4  % Runs Tasks 1–3 (~26 s), saves all_results_part4.mat, and exports 300-DPI figures
plots_part4 % Instant re-plotting and summary tables from saved results
```
