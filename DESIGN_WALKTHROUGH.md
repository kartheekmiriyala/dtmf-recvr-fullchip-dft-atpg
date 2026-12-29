# Engineering Walkthrough: `dtmf_recvr_core` DFT Architecture & Signoff

This document explains the root engineering decisions, tool constraints, and diagnostic workflows across all five phases of the `dtmf_recvr_core` DFT flow.

---

## 1. Resolving Clock Controllability (`DRC-C1`) Before MBIST
In functional mode, `dtmf_recvr_core` derives `m_clk`, `m_ram_clk`, `m_dsram_clk`, `m_digit_clk`, `m_spi_clk`, and `m_rcc_clk` from an internal PLL clock divider tree. Because ATE shift/BIST controllers cannot directly control gated or internally divided PLL clocks cleanly, initial Tessent rule checks raise **DRC-C1**.

* **Fix implemented in [`01_rtl_core/test_control.v`](./01_rtl_core/test_control.v):**
  * During `test_mode = 1`, all functional and memory clock branches (`m_clk`, `m_ram_clk`, `m_dsram_clk`, `m_digit_clk`, `m_spi_clk`, `m_rcc_clk`) bypass internal logic and multiplex directly to primary pin `scan_clk`.
  * Wait-free ATE shift synchronization is declared explicitly in [`run_mbist_gpdk045.do`](./02_mbist_tessent/scripts/run_mbist_gpdk045.do) using `add_clocks ... -freq_divider 2`, `register_static_dft_signal_names test_mode`, and `add_dft_control_points TEST_CONTROL_INST/test_mode`.

---

## 2. Multi-Memory MBIST Architecture (`22,528` Bits) & Overhead Analysis
`dtmf_recvr_core` contains five hard embedded memory macros totaling **22,528 storage bits**:
* `RAM_128x16_TEST_INST/RAM_128x16_INST` (`128 x 16` = `2,048` bits)
* `RAM_256x16_TEST_INST_1/RAM_256x16_INST` (`256 x 16` = `4,096` bits)
* `RAM_256x16_TEST_INST_2/RAM_256x16_INST` (`256 x 16` = `4,096` bits)
* `RAM_256x16_TEST_INST_3/RAM_256x16_INST` (`256 x 16` = `4,096` bits)
* `ROM_512x16_0_INST` (`512 x 16` = `8,192` bits, signature MISR verified via [`romcontent.cfg`](./02_mbist_tessent/cfg/romcontent.cfg))

### Key Design Trade-Offs
* **Shared vs. Dedicated Controllers:** In the `adk_typ` baseline study (`mbistTask1.cfg`), the three `256 x 16` RAMs share controller `c2` via `ReusedMemoryInterface`, reducing area overhead versus fully separate controllers, while `c1` tests `RAM_128x16` and `c3` runs MISR signature verification on `ROM_512x16`. In the 45nm downstream signoff flow, four controllers (`c1`–`c4`) are instantiated under `dtmf_recvr_core_rtl1_tessent_mbist_bap_inst`.
* **IEEE 1687 (IJTAG) Infrastructure:** Tessent inserts Segment Insertion Bits (`SIB`s `sib_sri`, `sib_sti`, `sib_mbist`) and `tdr_sri_ctrl`, controlled over `ijtag_tck` (`80 ns` / `12.5 MHz`), enabling programmable BIST activation without dedicated parallel BIST pins per controller.
* **Why Fault Simulation Proof Matters:** Under `task4_p1_waveform.png` (`figures/mbist_fault_16hdead_detection.png`), forcing a corrupted word `16'hdead` in place of `16'hffff` on `RAM_256x16_TEST_INST_3` triggers comparator failure (`MBISTPG_GO -> 0`), verifying end-to-end BIST observability.

---

## 3. Why Shadow Logic (`-mode share`) and Mixed-Edge Chains Were Critical in Genus

### Problem 1: Non-Scannable RAM Shadow Logic
Hard RAM/ROM macros act as combinational black boxes during ATPG. Any logic cone feeding RAM inputs (`D`, `A`, `WEN`, `CEN`) or driven by RAM `Q` pins loses controllability/observability across functional capture cycles.
* Enabling **`add_shadow_logic -around [get_db hinsts *RAM_128x16_INST*] -mode share -test_control test_mode -test_clock_pin scan_clk`** inserts **`+496` shared boundary test-point flip-flops (`dft_tpi_flop*`)** (`1,229 -> 1,725` FFs in Run 3).
* Only **3** sequential flops fail DFT rules (`CLOCK-02`: `occ_ctrl_so_retimed_reg` retiming registers clocked by constant `ltest_clk_buf` inside `tessent_sib_sti_inst`), yielding **`1,722 / 1,725` (`99.83%`)** scannability.

### Problem 2: Scan Chain Skew (`1,004` vs. `1` Flop) & ATE Shift Time
* Without `.dft_mix_clock_edges_in_scan_chains true` (Run 2), Cadence Genus segregated rising-edge vs. falling-edge flops into separate chains, starving chains (`refclk` length `1`) and leaving **`scan_clk` rise at `1,004` flops** — making total ATE shift time bottlenecked at `1,004` cycles per pattern.
* Enabling **mixed-edge chains** with `.dft_min_number_of_scan_chains 6` (inserting automatic lockup latches across clock/edge boundaries) balanced the chains in Run 3 (`410, 1, 83, 410, 409, 409` → **-59.16% max shift length**), and in the final Lab 11 ATPG build to **max `328` flops** (`328, 83, 328, 328, 327, 327` = `1,721` FFs).

---

## 4. Conformal LEC Progression: Debugging False Non-Equivalences
* **Pre-Synthesis MBIST Equivalence (`task1_mbist_lec.log`):** Proved **`558 / 558` compare points EQ** between uninstrumented baseline RTL and post-MBIST RTL by constraining `test_mode = 0` and collar select states to mission mode.
* **Lab 7 Initial Post-Synthesis (`task1_netlist_lec.log`):** Exposed `146` non-equivalent points and `55` aborts at flattened RAM wrapper boundaries before unifying flowgraph datapath settings and implementation aliases.
* **Final Signoff Equivalence (`run3_lec.log`):** Using Genus-generated `write_do_lec -golden rtl -revised dtmf_recvr_core_task3_scan.vg` with `set wlec_analyze_dp_flowgraph true`, Conformal proved **1,377 / 1,377 compare points Equivalent (`0` Non-EQ, `0` Abort — PASS)** even with `97` clock-gating cells, `496` shadow-logic flops, MBIST controllers, and 6 scan chains inserted.

---

## 5. Modus ATPG Coverage Analysis (`atpg_statistics.rpt`)
Out of **70,744** static faults in `FULLSCAN` testmode (`76,797` global):
* **Tested:** `68,302` (**96.55% TCov**)
* **Redundant:** `415` → Excluded from denominator for Adjusted Test Coverage: **97.12% ATCov**
* **Possibly Detected:** `208`
* **Untested:** `1,819` (principally tied/constant logic around black-box memory boundaries and the 3 un-scannable OCC retiming registers)
* **Pattern Count & Runtime:** **`956` patterns** (`1` Scan integrity sequence + `955` Logic sequences) generated in **`4.09 s`**, achieving **0 miscompares across `1,634,428` compares** in both Xcelium Parallel (`3,846` cycles) and Serial (`317,766` cycles) verification.

---

## 6. How `analyze_failset` Pinpoints Silicon Faults & `TSV-385` Diagnostics
1. **Stuck-At-0 Fault Injection (`05_fault_diagnosis_and_dlx/`):** Replacing `.D (t_addrs[3])` with `.D (1'b0)` on `RESULTS_CONV_INST_go_reg` (`SDFFNSRX1HVT`) in the gate-level netlist caused **`323` failed logic tests** and **`323` failing measure events** solely on **`dft_sdo_1`** during serial Xcelium simulation. Feeding the Xcelium `+FAILSET` file into Cadence Modus `analyze_failset` traced backwards across captured shift/unload signatures (`1.2.1.4.3.6.1` .. `1.2.1.69.12.6.1`) and isolated the exact defect to **`RESULTS_CONV_INST_go_reg.__iNsT8.dff_primitive.Q`** at **Scan Chain `1`, Bit `319`**.
2. **`DLX_ERRORS` Broken Chain Taxonomy:** Using Modus Schematic Viewer (`Scan+` state, tracing forward `f` / backward `b`), 7 independent scan-break signatures (`WARNING TSV-384 / TSV-385`) on `DLX_CHIPTOP_DATA[16..23]` were classified across unconnected `SI`, gated/inverted scan clocks, inactive `SE`, active async clear, combinational blocking gates, tristate contention, and opposite-edge race violations.
