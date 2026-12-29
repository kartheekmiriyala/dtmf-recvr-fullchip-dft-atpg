# ==============================================================================
# Course: EC5034 / EC5002 - VLSI Testing & Testable Design
# Lab 11 - Task 2: Synthesis & Modus ATPG Script Generation for dtmf_recvr_core
# Student: Kartheek Miriyala (EC23I2006)
# ==============================================================================

source setup.tcl

set design_name dtmf_recvr_core
set design_id rtl1

# Load Post-MBIST design
source ../mbist/dtmf_recvr_core_task1_synth.tcl

# Elaborate
elaborate
current_design ${design_name}
check_design -unresolved

# Apply functional constraints
source ../constraints/constraints.sdc

# Apply Tessent post-elaboration SDC & boundary optimization
source ./mbist_postelab.tcl

# Enable clock gating
set_db / .lp_insert_clock_gating true

# =========================================================
# Step 1: Configure Scan Architecture
# =========================================================
set_db dft_scan_style muxed_scan
set_db dft_prefix dft_
define_shift_enable -active high scan_en -create
define_test_mode -active high test_mode -create
define_test_clock -create_port scan_clk

# Clock gating test signal control
set_db [current_design] .lp_clock_gating_test_signal test_mode

# =========================================================
# Step 2: Insert DFT Shadow Logic (Around embedded RAMs)
# =========================================================
add_shadow_logic -around [get_db hinsts *RAM_128x16_INST*] \
  -mode share -test_control test_mode \
  -test_clock_pin scan_clk

# Step 3: Check DRC after shadow logic addition & fix violations
check_dft_rules

fix_dft_violations -test_control test_mode -async_reset -async_set -clock

# =========================================================
# Synthesis
# =========================================================
syn_generic
syn_map

# Verify DRC on mapped netlist
file mkdir reports
check_dft_rules > reports/task2_dft_drc_mapped.rpt
check_dft_rules

# =========================================================
# Step 4: Mixed Clock Edges & 6 Scan Chains Enforced
# =========================================================
set_db [current_design] .dft_mix_clock_edges_in_scan_chains true
set_db [current_design] .dft_min_number_of_scan_chains 6

# =========================================================
# Step 5: Connect Scan Chains & Incremental Optimization
# =========================================================
connect_scan_chains -auto_create_chains

syn_opt

# =========================================================
# Scan Reports & Netlists
# =========================================================
report_scan_chains > reports/task2_scan_chains.rpt
report_scan_chains -summary > reports/task2_scan_chain_summary.rpt
report_scan_setup > reports/task2_scan_setup.rpt
report_scan_registers -lockup > reports/task2_scan_registers_lockup.rpt
check_dft_rules > reports/task2_dft_drc_final.rpt

report_area > reports/task2_area.rpt
report_power > reports/task2_power.rpt
report_timing > reports/task2_timing.rpt
report_gates > reports/task2_gates.rpt
report_qor > reports/task2_qor.rpt

# Export Netlist & SDC
write_sdc $design_name > ${design_name}_task2.merged_sdc
write_netlist > ${design_name}_task2_scan.vg

# Generate Conformal LEC setup script
write_do_lec -golden rtl -revised ${design_name}_task2_scan.vg -logfile task2_lec.log > task2_lec.do

# =========================================================
# Step 6: Generate Cadence Modus ATPG Scripts (Lab 11 Task 2)
# =========================================================
write_dft_atpg -directory dtmf_recvr_core_atpg -library ./include_libraries.v

puts "=========================================================================="
puts "=== LAB 11 TASK 2 SCAN SYNTHESIS & MODUS SCRIPT GENERATION COMPLETED ==="
puts "=========================================================================="
