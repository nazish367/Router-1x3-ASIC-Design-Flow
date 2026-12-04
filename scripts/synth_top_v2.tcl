
set search_path [list . ../lib]
set target_library "lsi_10k.db"
set link_library "* $target_library"

analyze -format verilog {
../rtl/router_fifo.v
../rtl/router_sync.v
../rtl/router_register.v
../rtl/router_fsm.v
../rtl/router_top.v
}
elaborate router_top > router_top_elaborate.rpt
current_design router_top
link

check_design > router_top_check.rpt

create_clock -name clock -period 6.5 [get_ports clock]
set_dont_touch_network [get_clocks clock]
set_input_delay 1.3 -clock clock [remove_from_collection [all_inputs] [get_ports clock]]
set_output_delay 1.3 -clock clock [all_outputs]

compile_ultra

report_area -hierarchy > router_top_area_v2.rpt
report_timing          > router_top_timing_v2.rpt
report_power           > router_top_power_v2.rpt
report_qor             > router_top_qor_v2.rpt
report_reference       > router_top_cells_v2.rpt

write -format verilog -hierarchy -output router_top_netlist.v
write_sdc router_top.sdc

exit
