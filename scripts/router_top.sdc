###################################################################

# Created by write_sdc on Thu Nov 26 10:25:44 2026

###################################################################
set sdc_version 2.2

set_units -time ns -resistance 1.000000e+04kOhm -capacitance 1.000000e-04pF    \
-voltage V -current uA
create_clock [get_ports clock]  -period 10  -waveform {0 5}
set_output_delay -clock clock  2  [get_ports {data_out_0[7]}]
set_output_delay -clock clock  2  [get_ports {data_out_0[6]}]
set_output_delay -clock clock  2  [get_ports {data_out_0[5]}]
set_output_delay -clock clock  2  [get_ports {data_out_0[4]}]
set_output_delay -clock clock  2  [get_ports {data_out_0[3]}]
set_output_delay -clock clock  2  [get_ports {data_out_0[2]}]
set_output_delay -clock clock  2  [get_ports {data_out_0[1]}]
set_output_delay -clock clock  2  [get_ports {data_out_0[0]}]
set_output_delay -clock clock  2  [get_ports {data_out_1[7]}]
set_output_delay -clock clock  2  [get_ports {data_out_1[6]}]
set_output_delay -clock clock  2  [get_ports {data_out_1[5]}]
set_output_delay -clock clock  2  [get_ports {data_out_1[4]}]
set_output_delay -clock clock  2  [get_ports {data_out_1[3]}]
set_output_delay -clock clock  2  [get_ports {data_out_1[2]}]
set_output_delay -clock clock  2  [get_ports {data_out_1[1]}]
set_output_delay -clock clock  2  [get_ports {data_out_1[0]}]
set_output_delay -clock clock  2  [get_ports {data_out_2[7]}]
set_output_delay -clock clock  2  [get_ports {data_out_2[6]}]
set_output_delay -clock clock  2  [get_ports {data_out_2[5]}]
set_output_delay -clock clock  2  [get_ports {data_out_2[4]}]
set_output_delay -clock clock  2  [get_ports {data_out_2[3]}]
set_output_delay -clock clock  2  [get_ports {data_out_2[2]}]
set_output_delay -clock clock  2  [get_ports {data_out_2[1]}]
set_output_delay -clock clock  2  [get_ports {data_out_2[0]}]
set_output_delay -clock clock  2  [get_ports valid_out_0]
set_output_delay -clock clock  2  [get_ports valid_out_1]
set_output_delay -clock clock  2  [get_ports valid_out_2]
set_output_delay -clock clock  2  [get_ports error]
set_output_delay -clock clock  2  [get_ports busy]
