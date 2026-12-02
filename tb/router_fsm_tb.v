`timescale 1ns/1ps

module router_fsm_tb;
reg clock,resetn,pkt_valid,parity_done;
reg [1:0]data_in;
reg soft_reset_0,soft_reset_1,soft_reset_2;
reg fifo_full,low_pkt_valid;
reg fifo_empty_0,fifo_empty_1,fifo_empty_2;

wire busy,detect_add,ld_state,laf_state,full_state;
wire write_enb_reg, rst_int_reg,lfd_state;

router_fsm DUT(.clock(clock),.resetn(resetn),.pkt_valid(pkt_valid),.parity_done(parity_done),
.data_in(data_in),.soft_reset_0(soft_reset_0),.soft_reset_1(soft_reset_1),.soft_reset_2(soft_reset_2),
.fifo_full(fifo_full),.low_pkt_valid(low_pkt_valid),.fifo_empty_0(fifo_empty_0),.fifo_empty_1(fifo_empty_1),
.fifo_empty_2(fifo_empty_2),.busy(busy),.detect_add(detect_add),.ld_state(ld_state),.laf_state(laf_state),
.full_state(full_state),.write_enb_reg(write_enb_reg),.rst_int_reg(rst_int_reg),.lfd_state(lfd_state));

//clock
initial begin
clock=1'b1;
forever #5 clock=~clock;
end

//monitor signal change
initial begin
$monitor("Time: %0t, detect_add:%b, ld_state:%b, laf_state:%b, full_state:%b, write_enb_reg:%b, rst_int_reg:%b, lfd_state:%b", $time, detect_add, ld_state, laf_state, full_state, write_enb_reg, rst_int_reg, lfd_state);
end

//restart dut
task reset_dut;
begin
@(negedge clock);
resetn=1'b0;
pkt_valid=1'b0;
parity_done=1'b0;
data_in=2'b00;
soft_reset_0=1'b0;
soft_reset_1=1'b0;
soft_reset_2=1'b0;
fifo_full=1'b0;
low_pkt_valid=1'b0;
fifo_empty_0=1'b0;
fifo_empty_1=1'b0;
fifo_empty_2=1'b0;

@(negedge clock);
resetn=1'b1;
end
endtask

//TEST PATH 1: Normal packet routing
task normal_packet;
begin
@(negedge clock);
//decode address state
pkt_valid=1'b1;
data_in=2'b01;
fifo_empty_1=1'b1;
#20;//should go through load first data and load data states
pkt_valid=1'b0;
#30;//should move to load parity -> check parity states -> decode_address
end
endtask

//TEST PATH 2: Fifo busy
task wait_till_empty;
begin
@(negedge clock);
pkt_valid=1'b1;
data_in=2'b01;
fifo_empty_1=1'b0;
#10;//should go through wait_till_empty state
fifo_empty_1=1'b1;
#20;//should go through load first data and load data states
pkt_valid=1'b0;
#30;//should move to load parity -> check parity states -> decode_address
end
endtask

//TEST PATH 3: fifo full path
task fifo_full_path;
begin
@(negedge clock);
//decode address state
pkt_valid=1'b1;
data_in=2'b01;
fifo_empty_1=1'b1;
#20;//should go through load first data and load data states
fifo_full=1'b1;
#20;//should stay in fifo_full_state
fifo_full=1'b0;
parity_done=1'b0;
low_pkt_valid=1'b1;
#40;//load parity ->check error-> decode
low_pkt_valid=1'b0;//clean up
end
endtask

//TEST PATH 4: soft reset abort
task soft_reset_abort;
begin
@(negedge clock);
//decode address state
pkt_valid=1'b1;
data_in=2'b01;
fifo_empty_1=1'b1;
#20;//should go through load first data and load data states
soft_reset_1=1'b1;
pkt_valid=1'b0;
#30;//should go to decode address state
soft_reset_1=1'b0;//clean up
end
endtask

initial begin
reset_dut();

$display("\n====TEST PATH 1: NORMAL PACKET TRANSFER====");
normal_packet();
if(detect_add==1'b1) $display("PASS");
else $display("FAIL");

#10;
$display("\n====TEST PATH 2: FIFO BUSY====");
wait_till_empty();
if(detect_add==1'b1) $display("PASS");
else $display("FAIL");

#10;
$display("\n====TEST PATH 3: FIFO FULL PATH====");
fifo_full_path();
if(detect_add==1'b1) $display("PASS");
else $display("FAIL");

#10;
$display("\n====TEST PATH 3: SOFT RESET ABORT====");
soft_reset_abort();
if(detect_add==1'b1) $display("PASS");
else $display("FAIL");

$finish;
end
endmodule