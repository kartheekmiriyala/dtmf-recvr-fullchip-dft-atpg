# Stage 4 (`04_atpg_xcelium_signoff`): Cadence Modus ATPG & Xcelium Gate-Level Verification

Covers final scan synthesis (`genus_scan_atpg_setup.tcl`), Modus (`20.12-s002_1`) FULLSCAN ATPG generation, and Xcelium (`20.09-s012`) gate-level pattern verification for `dtmf_recvr_core`:

* **Scan Chains (`reports/chains_summary.rpt`):** `6` balanced chains totaling **`1,721` scan FFs**:
  * `AutoChain_1` (`scan_clk`, mixed): `328`
  * `AutoChain_2` (`ijtag_tck`, mixed): `83`
  * `AutoChain_3` (`scan_clk`, rise): `328`
  * `AutoChain_4` (`scan_clk`, rise): `328`
  * `AutoChain_5` (`scan_clk`, rise): `327`
  * `AutoChain_6` (`scan_clk`, rise): `327`
* **ATPG Statistics (`reports/atpg_statistics.rpt`):**
  * `70,744` FULLSCAN faults (`76,797` global): `68,302` Tested, `208` Possibly Tested, `415` Redundant, `1,819` Untested
  * **Static Test Coverage (`%TCov`): `96.55%`** | **Adjusted Test Coverage (`%ATCov`): `97.12%`**
  * **Patterns:** `956` (`1` Scan + `955` Logic) generated in `4.09 s` (`3.05 s` CPU)
* **Gate-Level Verification (Xcelium `xrun`):**
  * **Parallel Load (`xcelium_parallel_pass_summary.log`):** `3,846` cycles | `956 / 956` tests passed | **`1,634,428 / 1,634,428` compares, `0` miscompares** (`307,680 ns`)
  * **Serial Shift (`xcelium_serial_pass_summary.log`):** `317,766` cycles | `956 / 956` tests passed | **`1,634,428 / 1,634,428` compares, `0` miscompares** (`25,421,280 ns`)
  * Confirmed scan waveforms in [`../figures/atpg_6chains_scan_wave_questasim.png`](../figures/atpg_6chains_scan_wave_questasim.png) and [`../figures/atpg_pattern1_scan_shift_questasim.png`](../figures/atpg_pattern1_scan_shift_questasim.png).
