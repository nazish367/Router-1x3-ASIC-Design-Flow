`timescale 1ns/1ps

module router_register_tb;
reg clock;
reg resetn;
reg pkt_valid;
reg [7:0]data_in;
reg fifo_full;
reg rst_int_reg;
reg detect_add;
reg ld_state;
reg laf_state;
reg full_state;
reg lfd_state;
wire parity_done;
wire low_pkt_valid;
wire err;
wire [7:0]dout;

router_register DUT(.clock(clock), .resetn(resetn), .pkt_valid(pkt_valid), .data_in(data_in), .fifo_full(fifo_full), .rst_int_reg(rst_int_reg),
.detect_add(detect_add), .ld_state(ld_state), .laf_state(laf_state), .full_state(full_state), .lfd_state(lfd_state), .parity_done(parity_done),
.low_pkt_valid(low_pkt_valid), .err(err), .dout(dout));

initial begin
clock=1'b0;
forever #5 clock=~clock;
end

//monitor signal
initial begin
$monitor("T=%0t | rst=%b | pkt_valid=%b full=%b | din=%h dout=%h | parity_done=%b low_pkt=%b err=%b", $time, resetn, pkt_valid,
fifo_full, data_in, dout, parity_done, low_pkt_valid, err);
end

//Task 1: Reset
task reset_dut;
begin
@(negedge clock);
resetn=1'b0;
pkt_valid=1'b0;
data_in=8'h00;
fifo_full=1'b0;
rst_int_reg=1'b0;
detect_add=1'b0;
ld_state=1'b0;
laf_state=1'b0;
full_state=1'b0;
lfd_state=1'b0;
@(negedge clock);
resetn=1'b1;
end
endtask

//send packet (good parity if error 0, bad if error 1)
reg error;

task send_packet(input error);
begin
@(negedge clock);
//send header
detect_add=1'b1;
pkt_valid=1'b1;
data_in=8'h10;
#10;
detect_add=1'b0;
lfd_state=1'b1;
#10; //dout should now become same as data_in;
//send payloads
lfd_state=1'b0;
ld_state=1'b1;
fifo_full=1'b0;
data_in=8'h01;
#10;
data_in=8'h05;
#10;
data_in=8'h07;
#10;
//send parity
if (!error) begin
ld_state=1'b1;
pkt_valid=1'b0;
data_in=8'h10^8'h01^8'h05^8'h07;
end
else begin
ld_state=1'b1;
pkt_valid=1'b0;
data_in=8'hff;
end
#10;

//end packet
ld_state=1'b0;
rst_int_reg=1'b1;
#10;
rst_int_reg=1'b0;
end
endtask

//mid packet fifo is full
task mid_packet;
begin
@(negedge clock);
//send header
detect_add=1'b1;
pkt_valid=1'b1;
data_in=8'h08;
#10;
detect_add=1'b0;
lfd_state=1'b1;
#10; //dout should now become same as data_in;
//send payload
lfd_state=1'b0;
ld_state=1'b1;
fifo_full=1'b0;
data_in=8'h01;
#10;

//fifo is full when next payload arrives
fifo_full=1'b1;
data_in=8'h05;// to be latched in_fifo internal regsiter
#10;
ld_state=1'b1;
full_state=1'b1;//paused in fifo full state for 2 cycles
#20;

//fifo frees up then FSM enters in laf state
fifo_full=1'b0;
full_state=1'b0;
laf_state=1'b1;
#10;//dout should be 8'h05

//Resume normal send packet
laf_state=1'b0;
ld_state=1;
data_in=8'h07;
#10;
pkt_valid=1'b0;
data_in=8'h08^8'h01^8'h05^8'h07;
#10;
ld_state=1'b0;
rst_int_reg=1'b1;
#10;
rst_int_reg=1'b0;
end
endtask

//fifo full when parity byte sent
task parity_full_packet;
begin
@(negedge clock)
//send header
detect_add=1'b1;
pkt_valid=1'b1;
data_in=8'h08;
#10;
detect_add=1'b0;
lfd_state=1'b1;
#10;

//send payload
lfd_state=1'b0;
ld_state=1'b1;
fifo_full=1'b0;
data_in=8'h03;
#10;

//parity byte same time as fifo is full
pkt_valid=1'b0;
fifo_full=1'b1;
data_in=8'h08^8'h03;//parity byte latched in in_fifo
#10;
//here low packet valid becomes 1, but parity done must be 0
ld_state=1'b0;
full_state=1'b1;
#20;

//fifo frees up and fsm enters in laf_state to push parity byte out
fifo_full=1'b0;
full_state=1'b0;
laf_state=1'b1;
#10;

laf_state=1'b0;
rst_int_reg=1'b1;
#10;
rst_int_reg=1'b0;
end
endtask

initial begin
reset_dut();

$display("\n===TEST 1:GOOD PACKET (err==0)===");
send_packet(1'b0);
#10;
if(err==1'b0) $display("PASS");
else $display("FALSE");

$display("\n===TEST 2:CORRUPTED PACKET (err==1)===");
send_packet(1'b1);
#10;
if(err==1'b0)$display("PASS");
else $display("FAIL");


$display("\n===TEST 3:MID-PACKET FIFO FULL===");
mid_packet();
#10;
if(err==1'b0) $display("PASS");
else $display("FAIL");

$display("\n===TEST 4:FIFO FULL SAME TIME AS PARITY===");
parity_full_packet();
#10;
if(parity_done==1'b1 && err==1'b0) $display("PASS");
else $display("FAIL");

#20;
$finish;
end

endmodule
