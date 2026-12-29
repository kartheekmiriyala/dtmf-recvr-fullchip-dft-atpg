# Stage 2 & 3 (`03_scan_shadow_synthesis`): 45nm Scan Insertion, Shadow Logic & Conformal LEC

Covers **Cadence Genus (`20.11-s111_1`)** synthesis (`slow_vdd1v0` 45nm HVT, `PVT_0P9V_125C`) and **Cadence Conformal LEC** equivalence proof on `dtmf_recvr_core` across three controlled experiments:
* **Run 1 (`run1_baseline.tcl`):** Post-MBIST synthesis with clock gating enabled (`8,658` leaf cells, `20,892.438` area, `+57.5 ps` slack on `m_clk`, `97` `TLATNTSCAX2HVT` cells).
* **Run 2 (`run2_default_scan.tcl`):** Default 5-chain muxed scan insertion (`1,226` scan FFs across `5` domain/edge-split chains; **chain bottleneck = `1,004` flops** on `scan_clk` rise, `+2.4 ps` slack).
* **Run 3 (`run3_shadow_6chains.tcl`):** Added `add_shadow_logic -mode share` around `*RAM_128x16_INST*` (`+496` test-point flops → **`1,722` scan FFs / `99.83%`** scannable, leaving `3` `ltest_clk_buf` flops non-scan) and constrained **6 mixed-edge chains** (`410, 1, 83, 410, 409, 409`), cutting longest chain length by **-59.16%** while meeting timing (`+10.5 ps` slack on `m_clk`, `0` violating paths across 10 clock groups).
* **Formal LEC (`lec/run3_lec.log`):** Proved **`1,377 / 1,377` compare points Equivalent (`0` Non-EQ, `0` Abort — PASS)** against golden RTL.
