set log file prembist_postmbist_lec.log -replace

// 1. Read standard cell library
read library ../../library/standard_cells/liberty/adk.lib -liberty -both

// 2. Blackbox memory macros (skips translating internal array)
add notranslate modules ram_256x16A rom_512x16A -both

// 3. Read Golden Design (Pre-MBIST RTL + memory models in ONE command)
read design -file ../mbist/rtl_file_list \
            ../../library/memories/ram_256x16A.v_interface \
            ../../library/memories/rom_512x16A.v \
            -verilog -golden

// 4. Read Revised Design (Post-MBIST RTL via mbist_file_list + memory models)
read design -file ../mbist/mbist_file_list \
            ../../library/memories/ram_256x16A.v_interface \
            ../../library/memories/rom_512x16A.v \
            -verilog -revised

// 5. Force the root module to dtmf_recvr_core for BOTH designs
set root module dtmf_recvr_core -both

// 6. Constrain Primary Inputs
add pin constraints 0 scan_en -both
add pin constraints 0 test_mode -both
add pin constraints 0 ijtag_reset -revised
add pin constraints 0 ijtag_ce -revised
add pin constraints 0 ijtag_se -revised
add pin constraints 0 ijtag_ue -revised
add pin constraints 0 ijtag_sel -revised
add pin constraints 0 ijtag_si -revised
add ignored outputs ijtag_so -revised

// 7. Cut and Constrain BIST Collar Select Registers to 0 (Forces Functional Mode)
add primary input ROM_512x16_0_INST_interface_inst/BIST_INPUT_SELECT_reg/Q -pin -revised
add primary input RAM_128x16_TEST_INST/RAM_128x16_INST_interface_inst/BIST_INPUT_SELECT_reg/Q -pin -revised
add primary input RAM_256x16_TEST_INST_1/RAM_256x16_INST_interface_inst/BIST_INPUT_SELECT_reg/Q -pin -revised
add primary input RAM_256x16_TEST_INST_2/RAM_256x16_INST_interface_inst/BIST_INPUT_SELECT_reg/Q -pin -revised
add primary input RAM_256x16_TEST_INST_3/RAM_256x16_INST_interface_inst/BIST_INPUT_SELECT_reg/Q -pin -revised

add pin constraints 0 ROM_512x16_0_INST_interface_inst/BIST_INPUT_SELECT_reg/Q -revised
add pin constraints 0 RAM_128x16_TEST_INST/RAM_128x16_INST_interface_inst/BIST_INPUT_SELECT_reg/Q -revised
add pin constraints 0 RAM_256x16_TEST_INST_1/RAM_256x16_INST_interface_inst/BIST_INPUT_SELECT_reg/Q -revised
add pin constraints 0 RAM_256x16_TEST_INST_2/RAM_256x16_INST_interface_inst/BIST_INPUT_SELECT_reg/Q -revised
add pin constraints 0 RAM_256x16_TEST_INST_3/RAM_256x16_INST_interface_inst/BIST_INPUT_SELECT_reg/Q -revised

// 8. Cut and Constrain test_control test_mode to 0 (Forces Functional Memory Clocks)
add primary input TEST_CONTROL_INST/test_mode -pin -revised
add pin constraints 0 TEST_CONTROL_INST/test_mode -revised

// 9. Run Equivalence Check
set system mode lec
add compared point -all
compare