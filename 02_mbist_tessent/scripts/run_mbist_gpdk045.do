set_context dft -rtl -design_id rtl1
set_tsdb_output_directory tsdb_outdir
read_cell_library /home/l210/L210/work/Student/EC23I2006/lab9/library/standard_cells/tessent/slow_vdd1v0_basicCells_hvt.tcelllib
set_design_sources -format tcd_memory -y ../../library/memories -extension tcd_memory
read_verilog ../../library/memories/*.v -exclude_from_file_dictionary
read_verilog -f rtl_file_list
set_current_design dtmf_recvr_core
set_dft_specification_requirements -memory_test on
add_clocks 0 refclk -period 8.0ns -label refclk
add_clocks TEST_CONTROL_INST/m_clk -reference refclk -label m_clk -freq_divider 2
add_clocks TEST_CONTROL_INST/m_ram_clk -reference refclk -label m_ram_clk -freq_divider 2
add_clocks TEST_CONTROL_INST/m_dsram_clk -reference refclk -label m_dsram_clk -freq_divider 2
register_static_dft_signal_names test_mode
set_design_level physical_block
add_dft_control_points TEST_CONTROL_INST/test_mode -dft_signal_source_name test_mode
check_design_rules
read_config_data mbistTask2.cfg
process_dft_specification
extract_icl
write_design_import_script dtmf_recvr_core_task1_synth.tcl -use_relative_path_to ../synth -replace -format genus
write_design_import_script dtmf_recvr_core_task2_synth.tcl -use_relative_path_to ../synth -replace -format genus
create_patterns_specification -replace
process_patterns_specification
system cp -f romcontent.hex ../../library/memories/
set_simulation_library_sources -v /home/l210/L210/work/Student/EC23I2006/lab9/library/gsclib045_all_v4.8/gsclib045_hvt/verilog/slow_vdd1v0_basicCells_hvt.v -v ../../library/memories/ram_256x16A.v -v ../../library/memories/rom_512x16A.v -v ../../library/memories/pllclk.v
run_testbench_simulations -store_simulation_waveforms on
exit
