set log file task1_netlist_lec.log -replace

// 1. Read standard cell library
read library ../../library/standard_cells/liberty/adk.lib -liberty -both

// 2. Blackbox memory macros
add notranslate modules ram_256x16A rom_512x16A -both

// 3. Read Golden Design (Post-MBIST RTL)
read design -file ../mbist/mbist_file_list \
            ../../library/memories/ram_256x16A.v_interface \
            ../../library/memories/rom_512x16A.v \
            -verilog -golden

// 4. Read Revised Design (Synthesized Gate-Level Netlist)
read design dtmf_recvr_core_postmbist.vg \
            ../../library/memories/ram_256x16A.v_interface \
            ../../library/memories/rom_512x16A.v \
            -verilog -revised

// 5. Force root module
set root module dtmf_recvr_core -both

// 6. Constrain Primary Inputs to Functional Mode
add pin constraints 0 scan_en -both
add pin constraints 0 test_mode -both
add pin constraints 0 ijtag_reset -both
add pin constraints 0 ijtag_ce -both
add pin constraints 0 ijtag_se -both
add pin constraints 0 ijtag_ue -both
add pin constraints 0 ijtag_sel -both
add pin constraints 0 ijtag_si -both
add ignored outputs ijtag_so -both

// 7. Cut and Constrain BIST Collar Select Registers to 0 (Forces Functional Mode)
add primary input ROM_512x16_0_INST_interface_inst/BIST_INPUT_SELECT_reg/Q -pin -both
add primary input RAM_128x16_TEST_INST/RAM_128x16_INST_interface_inst/BIST_INPUT_SELECT_reg/Q -pin -both
add primary input RAM_256x16_TEST_INST_1/RAM_256x16_INST_interface_inst/BIST_INPUT_SELECT_reg/Q -pin -both
add primary input RAM_256x16_TEST_INST_2/RAM_256x16_INST_interface_inst/BIST_INPUT_SELECT_reg/Q -pin -both
add primary input RAM_256x16_TEST_INST_3/RAM_256x16_INST_interface_inst/BIST_INPUT_SELECT_reg/Q -pin -both

add pin constraints 0 ROM_512x16_0_INST_interface_inst/BIST_INPUT_SELECT_reg/Q -both
add pin constraints 0 RAM_128x16_TEST_INST/RAM_128x16_INST_interface_inst/BIST_INPUT_SELECT_reg/Q -both
add pin constraints 0 RAM_256x16_TEST_INST_1/RAM_256x16_INST_interface_inst/BIST_INPUT_SELECT_reg/Q -both
add pin constraints 0 RAM_256x16_TEST_INST_2/RAM_256x16_INST_interface_inst/BIST_INPUT_SELECT_reg/Q -both
add pin constraints 0 RAM_256x16_TEST_INST_3/RAM_256x16_INST_interface_inst/BIST_INPUT_SELECT_reg/Q -both

// 8. Cut and Constrain test_control test_mode to 0 (Forces Functional Clocks)
add primary input TEST_CONTROL_INST/test_mode -pin -both
add pin constraints 0 TEST_CONTROL_INST/test_mode -both

// 9. Standard Synthesis Optimization Flattening Directives
set flatten model -seq_constant
set flatten model -seq_constant_x_to 0
set flatten model -nodff_to_dlat_zero
set flatten model -nodff_to_dlat_feedback
set flatten model -hier_seq_merge
set datapath option -flowgraph

// 10. Run Equivalence Check
set system mode lec
add compared point -all
compare

report compare data -class nonequivalent -class abort
exit -f
