source setup.tcl

set design_name dtmf_recvr_core
set design_id rtl1

# Load Post-MBIST design
source ../mbist/dtmf_recvr_core_task1_synth.tcl

# Elaborate
elaborate
current_design ${design_name}
check_design -unresolved

# Apply constraints
source ../constraints/constraints.sdc

# Apply Tessent post-elaboration SDC & boundary optimization
source ./mbist_postelab.tcl

# Make sure clock gating is enabled
set_db / .lp_insert_clock_gating true

# =========================================================
# Configure Scan Chain (Task 2)
# =========================================================
set_db dft_scan_style muxed_scan
set_db dft_prefix dft_
define_shift_enable -active high scan_en -create
define_test_mode -active high test_mode -create
define_test_clock -create_port scan_clk

# Clock gating test signal control
set_db [current_design] .lp_clock_gating_test_signal test_mode

# Run initial DRC check
check_dft_rules

# Fix DFT DRC violations
fix_dft_violations -test_control test_mode -async_reset -async_set -clock

# =========================================================
# Synthesis
# =========================================================
syn_generic
syn_map

# Check DRC on mapped netlist
file mkdir reports
check_dft_rules > reports/task2_dft_drc.rpt
check_dft_rules

# =========================================================
# Connect Scan Chains
# =========================================================
connect_scan_chains -auto_create_chains

syn_opt

# =========================================================
# Generate Task 2 Scan Reports & Deliverables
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

# Export Task 2 Netlist
write_sdc $design_name > ${design_name}_task2.merged_sdc
write_netlist > ${design_name}_task2_scan.vg

puts "=== TASK 2 SCAN INSERTION COMPLETED SUCCESSFULLY ==="
