# Stage 5 (`05_fault_diagnosis_and_dlx`): Silicon Failset Diagnosis & Broken Scan Tracing

Covers post-ATPG defect localization on `dtmf_recvr_core` and scan-integrity debugging on `DLX_ERRORS`:

1. **S@0 Fault Injection & `analyze_failset` Isolation (`reports/analyze_failset.log`):**
   * Forced `.D (1'b0)` on `RESULTS_CONV_INST_go_reg` (`SDFFNSRX1HVT`) in the gate-level netlist (`../figures/fault_inject_python_s0_script.png`).
   * Xcelium serial simulation (`reports/xcelium_fault_injected_fail_summary.log`) reported **`323` failed patterns** and **`323` miscompares** (`1,634,105` good / `323` bad out of `1,634,428` compares), exporting `*FAILSET` (`../figures/xcelium_fault_injected_323_miscompares.png`).
   * Modus `analyze_failset` isolated all `323` failing measure events uniquely to **Scan Chain `1`, Bit `319`**: **`RESULTS_CONV_INST_go_reg.__iNsT8.dff_primitive.Q`** (`../figures/xcelium_failset_chain1_bit319.png`).

2. **`DLX_ERRORS` Broken Scan Chain Tracing (`dlx_broken_scan_playbook.md`):**
   * Classified all **7 broken scan chains** (`WARNING TSV-384 / TSV-385`, `DLX_CHIPTOP_DATA[16..23]`) in Cadence Modus Schematic Viewer (examples in `../figures/dlx_chain_*_schematic.png`): floating `SI`, gated clock during `SE=1`, stuck-low `SE`, active async clear, blocking non-scan combinational gate, tristate bus contention, and opposite-edge clock skew without lockup latch.
