# Stage 1 (`02_mbist_tessent`): Tessent IJTAG & Multi-Controller MBIST Insertion

This directory covers **Memory BIST (MBIST)** insertion, clock DRC closure (`DRC-C1`), post-MBIST Genus synthesis, Mentor QuestaSim verification, and Conformal LEC on `dtmf_recvr_core` (`5` memories = `22,528` bits).

## Files
* `scripts/run_mbist_adk90.do` — 90nm `adk` baseline flow (`3` controllers: `c1`, shared `c2`, `c3` ROM MISR)
* `scripts/run_mbist_gpdk045.do` — 45nm `slow_vdd1v0` (`gsclib045_hvt`) flow (`4` controllers `c1..c4`) used for downstream Scan/ATPG signoff
* `scripts/synth_postmbist_adk90.tcl` — Genus post-MBIST synthesis script
* `cfg/` — Tessent IJTAG + MBIST specifications (`mbistTask1.cfg`..`mbist_task4.cfg`, `pattern_specification.cfg`, `romcontent.cfg`)
* `reports/` — `task1_area.rpt`, `task1_gates.rpt`, `task1_power.rpt`, `task1_timing.rpt`, and Tessent insertion logs
* `lec/` — `task1_mbist.do` / `task1_mbist_lec.log` (**558/558 EQ PASS**) & `task1_netlist_lec.*` (`852 EQ / 146 Non-eq / 55 Abort` intermediate study)

## Key Verified Metrics (`adk_typ` 90nm @ 125 MHz)
* **Post-MBIST Cell Count / Area:** `9,372` mapped leaf cells (`9,377` incl. 5 memory BBOX) | `16,303.111` total area (`+79.37%` vs. `9,088.83` baseline)
* **Post-MBIST Power:** `9.333 mW` (`+79.65%` vs. `5.195 mW` baseline)
* **Timing:** `m_clk` `8.00 ns` (`7.931 ns` data path, `0 ps` setup slack — **MET**)
* **MBIST Sim:** `280` 0/1 compares with **0 miscompares** (`../figures/mbist_tessent_sim_0miscompares.png`), plus injected `16'hdead` fault caught on `RAM_256x16_TEST_INST_3` (`../figures/mbist_fault_16hdead_detection.png`)
