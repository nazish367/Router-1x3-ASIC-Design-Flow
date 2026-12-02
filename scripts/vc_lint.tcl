
#Liberty files are needed for logical and physical netlist designs
set search_path "./"
set link_library " "

set_app_var enable_lint true

configure_lint_setup -goal lint_rtl

analyze -verbose -format verilog "../../Router1X3/rtl/router_fifo.v"
analyze -verbose -format verilog "../../Router1X3/rtl/router_fsm.v"
analyze -verbose -format verilog "../../Router1X3/rtl/router_register.v"
analyze -verbose -format verilog "../../Router1X3/rtl/router_sync.v"
analyze -verbose -format verilog "../../Router1X3/rtl/router_top.v"

elaborate router_top

check_lint

report_lint -verbose -file report_lint_router.txt

