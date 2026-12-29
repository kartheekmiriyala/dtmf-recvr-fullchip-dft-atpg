# ====================================================================
# Lab 7 - Task 1: Memory BIST Insertion Script for dtmf_recvr_core
# ====================================================================

# Step 5: Setup Context and Read Libraries & Design
set_context dft -rtl

# Read Cell Library and Memory Models
read_cell_library ../../library/standard_cells/tessent/adk.tcelllib
read_cell_library ../../library/memories/ram_256x16A.tcd_memory
read_cell_library ../../library/memories/rom_512x16A.tcd_memory

# Load Design Sources
set_design_sources -format verilog -f rtl_file_list -y ../rtl +libext+.v
set_current_design dtmf_recvr_core

# Set DFT Requirements
set_dft_specification_requirements -memory_test on

# Step 6: Create Primary Reference Clock
add_clocks 0 refclk -period 8.0ns -label refclk

# Step 7: Initial DRC Check (will flag DRC_C1 violations)
# check_design_rules

# Step 8: Add Derived Clocks & Control Points to resolve DRC_C1
add_clocks TEST_CONTROL_INST/m_clk -reference refclk -label m_clk -freq_divider 2
add_clocks TEST_CONTROL_INST/m_ram_clk -reference refclk -label m_ram_clk -freq_divider 2
add_clocks TEST_CONTROL_INST/m_dsram_clk -reference refclk -label m_dsram_clk -freq_divider 2
register_static_dft_signal_names test_mode
add_dft_control_points TEST_CONTROL_INST/test_mode -dft_signal_source_name test_mode

# Rerun DRC Check (DRC_C1 will now be clean)
check_design_rules

# Step 9: Report Memory Instances (Q3)
report_memory_instances

# Step 10: Create and Report DFT Specification (Q4)
create_dft_specification
report_config_data

# Step 12 - 15: Apply ROM content file and Insert MBIST
# Either via GUI or direct config command:
set_config_value DftSpecification/MemoryBist/Controller(c3)/Step/MemoryInterface/rom_content_file "romcontent.cfg"
process_dft_specification

# Step 16: Extract ICL Network and Export Synthesis Setup
extract_icl
write_design_import_script dtmf_recvr_core_task1_synth.tcl -use_relative_path_to ../synth -replace -format genus

# Step 17: Pattern Specification & Generation
create_patterns_spec
process_pattern_specification

# Step 18: Point to Simulation Libraries and Run Simulations
set_simulation_library_sources -v ../../library/standard_cells/verilog/adk.v -v ../../library/memories/*.v
run_testbench_simulations -store_simulation_waveforms on

puts "Task 1 MBIST Insertion and Simulation Completed Successfully."
