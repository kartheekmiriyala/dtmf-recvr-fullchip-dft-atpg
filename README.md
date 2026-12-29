# `dtmf_recvr_core` Full-Chip DFT Portfolio: Tessent MBIST, Shadow-Logic Scan, Conformal LEC, Modus ATPG & Silicon Diagnosis

End-to-end industrial **Design-for-Testability (DFT)** and verification portfolio built around the **Dual-Tone Multi-Frequency Receiver Core (`dtmf_recvr_core`)**, spanning **IEEE 1687 IJTAG + Multi-Controller MBIST**, **45nm Scan Insertion & Shadow Logic**, **Formal Logic Equivalence Checking (LEC)**, **FULLSCAN ATPG & Xcelium Gate-Level Signoff**, **Post-Silicon Failset Diagnosis (`analyze_failset`)**, and **Broken Scan Chain Debug (`DLX`)**.

> **IP & PDK Hygiene Notice:** Proprietary **Cadence Design Systems** reference DSP RTL (`dtmf_recvr_core` submodules) and foundry technology libraries (`adk` 90nm / `gsclib045_hvt` 45nm) are intentionally excluded from this public repository. All student-authored DFT glue logic (`test_control.v`), SDC constraints, Tessent/Genus/Conformal/Modus/Xcelium scripts, complete QoR/ATPG/LEC reports, failure logs, and original EDA waveform/schematic captures are included and cross-linked directly below.

---

## End-to-End Flow & Verified Signoff Summary

```text
  [01] RTL + DRC-C1 Fix (test_control.v, constraints.sdc)
        │
        ▼
  [02] Siemens Tessent IJTAG + MBIST (5 memories = 22,528 bits; 0 miscompares in sim)
        │   • adk_typ 90nm study: 3 controllers (c1, shared c2, c3), +79.37% area, 0 ps slack @ 125 MHz
        │   • gsclib045 45nm flow: 4 controllers (c1..c4) for downstream scan/ATPG signoff
        ▼
  [03] Cadence Genus 45nm Scan + Shadow Logic + Conformal LEC
        │   • add_shadow_logic -mode share (+496 test-point flops around embedded RAMs)
        │   • 6 mixed-edge chains cut max chain length 1,004 ──▶ 410 flops (-59.16%)
        │   • Conformal LEC: 1,377 / 1,377 compare points EQ (0 Non-EQ, 0 Abort, PASS)
        ▼
  [04] Cadence Modus FULLSCAN ATPG + Xcelium Gate-Level Signoff
        │   • 6 chains (max 328 flops, 1,721 scan FFs), 956 patterns in 4.09 s
        │   • 70,744 faults: 96.55% TCov / 97.12% ATCov
        │   • Xcelium Parallel (3,846 cyc) & Serial (317,766 cyc): 1,634,428 / 1,634,428 compares, 0 miscompares
        ▼
  [05] Fault Diagnosis & Broken Scan Debug
            • S@0 injected at RESULTS_CONV_INST_go_reg/D ──▶ 323 failing patterns isolated via analyze_failset (Chain 1, Bit 319)
            • DLX_ERRORS: 7 broken scan chains (WARNING TSV-384 / TSV-385) root-caused in Modus GUI
```

| Stage | Toolchain | Key Verified Results | Evidence |
| :--- | :--- | :--- | :--- |
| **1. IJTAG & MBIST** | Siemens Tessent 2022.4, QuestaSim | **5 embedded memories** (`22,528` bits); **DRC-C1 resolved** via `test_control.v`; `280` 0/1 compares / **0 miscompares**; injected `16'hdead` fault caught; `adk_typ` `125 MHz` **0 ps slack**; pre-syn LEC **558/558 EQ** | [`02_mbist_tessent/`](./02_mbist_tessent/README.md) |
| **2. Scan & Shadow Logic** | Cadence Genus 20.11 (`slow_vdd1v0` 45nm) | **+496 shadow test-point flops** (`1,722/1,725` scannable, **99.83%**); 6 mixed-edge chains cut max length **1,004 → 410 (-59.16%)**; **0 violating paths** across 10 clock groups (`m_clk` `+10.5 ps` slack) | [`03_scan_shadow_synthesis/`](./03_scan_shadow_synthesis/README.md) |
| **3. Formal Equivalence** | Cadence Conformal LEC | Post-MBIST + Shadow-Logic + 6-Chain Scan netlist vs. golden RTL: **1,377 / 1,377 EQ** (`37 PO`, `1,320 DFF`, `15 DLAT`, `5 BBOX`), **0 Non-EQ, 0 Abort, PASS** | [`03_scan_shadow_synthesis/lec/`](./03_scan_shadow_synthesis/lec/run3_lec.log) |
| **4. ATPG & Gate-Level Sim** | Cadence Modus 20.12, Xcelium 20.09 | **1,721 scan FFs** across 6 chains (**max 328 flops**); **96.55% TCov / 97.12% ATCov** (`70,744` faults, `956` patterns); Parallel (`3,846` cyc) & Serial (`317,766` cyc): **1,634,428 / 1,634,428 compares, 0 miscompares** | [`04_atpg_xcelium_signoff/`](./04_atpg_xcelium_signoff/README.md) |
| **5. Fault Diagnosis & Debug** | Cadence Modus (`analyze_failset`), Xcelium | Injected S@0 (`.D (1'b0)`) triggered **323 miscompares**, traced directly to **Chain 1 Bit 319 (`RESULTS_CONV_INST_go_reg`)**; plus **7 broken scan chains (`TSV-385`)** diagnosed on `DLX_ERRORS` | [`05_fault_diagnosis_and_dlx/`](./05_fault_diagnosis_and_dlx/README.md) |

---

## Original EDA Verification Captures

| Tessent MBIST March Pass (QuestaSim) | MBIST Fault Detection (`16'hdead` Caught) |
| :---: | :---: |
| ![Tessent MBIST March Overview](./figures/mbist_march_overview_questasim.png) | ![MBIST Fault Detection 16hdead](./figures/mbist_fault_16hdead_detection.png) |

| 6-Chain Scan Shift Waveform (QuestaSim) | S@0 Fault Injection (`inject.py` on Netlist) |
| :---: | :---: |
| ![6-Chain ATPG Scan Shift Waveform](./figures/atpg_6chains_scan_wave_questasim.png) | ![Python S@0 Fault Injection Script](./figures/fault_inject_python_s0_script.png) |

| Xcelium Fault-Injected Failure (`323` Miscompares) | Modus `FULLSCAN` Pin Assignments & Failset Diagnosis |
| :---: | :---: |
| ![Xcelium Fault-Injected 323 Miscompares](./figures/xcelium_fault_injected_323_miscompares.png) | ![Modus FULLSCAN Pin Assignment](./figures/modus_dtmf_fullscan_pinassign.png) |

---

## Key Architecture & Metric Highlights

### Scan Chain Balancing & Shadow Logic Progression (`45nm slow_vdd1v0`)

| Configuration | Leaf Cells (+5 Memory BBOX = Total) | Sequential FFs (Scannable) | Longest Scan Chain | Cell Area ($\mu\text{m}^2$) | Total Power (W) | Worst Setup Slack (`m_clk`) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Run 1:** Post-MBIST + Clock Gating | 8,658 (`8,663`) | 1,229 (`0` scan) | N/A | 20,892.44 | $3.917\times10^{-5}$ | +57.5 ps (`0` viol.) |
| **Run 2:** 5-Chain Default Scan | 8,974 (`8,979`) | 1,229 (`1,226` scan) | **1,004 flops** | 23,667.55 | $4.098\times10^{-5}$ | +2.4 ps (`0` viol.) |
| **Run 3:** Shadow Logic (`-mode share`) + 6 Mixed Chains | 9,704 (`9,709`) | 1,725 (`1,722` scan / **99.83%**) | **410 flops (-59.16%)** | 27,827.86 | $4.518\times10^{-5}$ | +10.5 ps (`0` viol.) |
| **Task 2 (ATPG Signoff Build):** 6 Balanced Chains | — | **1,721 scan FFs** | **328 flops** | — | — | **97.12% ATCov / 0 errors** |

*(Note: All Run 1–3 runs preserve `97` integrated clock-gating cells `TLATNTSCAX2HVT` gated by `test_mode` and leave only `3` Tessent IJTAG `ltest_clk_buf` retiming flops non-scan due to `CLOCK-02`.)*

---

## Repository Structure

| Directory / File | Contents |
| :--- | :--- |
| [`DESIGN_WALKTHROUGH.md`](./DESIGN_WALKTHROUGH.md) | Deep architectural explanation of DRC-C1 muxing, shadow logic, mixed-edge lockup balancing, ATPG metrics, and failset diagnosis |
| [`01_rtl_core/`](./01_rtl_core/) | Student-modified `test_control.v`, multi-clock `constraints.sdc`, and synthesis filelists |
| [`02_mbist_tessent/`](./02_mbist_tessent/) | Tessent `.do`/`.cfg` configurations, `adk_typ` overhead reports, SMarch/ROM-MISR setup, and Conformal LEC logs |
| [`03_scan_shadow_synthesis/`](./03_scan_shadow_synthesis/) | Cadence Genus Run 1–3 scripts & reports + Conformal LEC `1,377/1,377` equivalence proof |
| [`04_atpg_xcelium_signoff/`](./04_atpg_xcelium_signoff/) | Modus ATPG setup, `atpg_statistics.rpt` (`97.12% ATCov`), `chains_summary.rpt`, and Xcelium parallel/serial pass summaries |
| [`05_fault_diagnosis_and_dlx/`](./05_fault_diagnosis_and_dlx/) | S@0 fault injection analysis, `analyze_failset.log` (`RESULTS_CONV_INST_go_reg`), and `DLX_ERRORS` 7-chain diagnostic guide |
| [`figures/`](./figures/) | Original QuestaSim, Tessent, Xcelium, and Cadence Modus GUI captures |
