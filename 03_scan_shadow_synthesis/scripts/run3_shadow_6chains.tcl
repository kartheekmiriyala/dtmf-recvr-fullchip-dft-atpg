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
# Step 1: Configure Scan Chain
# =========================================================
set_db dft_scan_style muxed_scan
set_db dft_prefix dft_
define_shift_enable -active high scan_en -create
define_test_mode -active high test_mode -create
define_test_clock -create_port scan_clk

# Clock gating test signal control
set_db [current_design] .lp_clock_gating_test_signal test_mode

# =========================================================
# Step 2: Insert DFT Shadow Logic (Lab 9 Task 3)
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
check_dft_rules > reports/task3_dft_drc_mapped.rpt
check_dft_rules

# =========================================================
# Step 4: Allow Mixed Clock Edges and Enforce 6 Scan Chains
# =========================================================
set_db [current_design] .dft_mix_clock_edges_in_scan_chains true
set_db [current_design] .dft_min_number_of_scan_chains 6

# =========================================================
# Step 5: Connect Scan Chains & Optimize
# =========================================================
connect_scan_chains -auto_create_chains

syn_opt

# =========================================================
# Generate Task 3 Deliverables & Scan Reports
# =========================================================
report_scan_chains > reports/task3_scan_chains.rpt
report_scan_chains -summary > reports/task3_scan_chain_summary.rpt
report_scan_setup > reports/task3_scan_setup.rpt
report_scan_registers -lockup > reports/task3_scan_registers_lockup.rpt
check_dft_rules > reports/task3_dft_drc_final.rpt

report_area > reports/task3_area.rpt
report_power > reports/task3_power.rpt
report_timing > reports/task3_timing.rpt
report_gates > reports/task3_gates.rpt
report_qor > reports/task3_qor.rpt

# Export Task 3 Netlist & SDC
write_sdc $design_name > ${design_name}_task3.merged_sdc
write_netlist > ${design_name}_task3_scan.vg

# Generate Task 4 Conformal LEC setup script
write_do_lec -golden rtl -revised ${design_name}_task3_scan.vg -logfile task3_lec.log > task3_lec.do

puts "=== TASK 3 SHADOW LOGIC & 6 SCAN CHAINS COMPLETED SUCCESSFULLY ==="
