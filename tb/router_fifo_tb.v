`timescale 1ns/1ps

module router_fifo_tb;
reg clock,resetn,write_enb,soft_reset,read_enb,lfd_state;
reg [7:0] data_in;
wire empty,full;
wire [7:0] data_out;

router_fifo DUT(.clock(clock), .resetn(resetn), .write_enb(write_enb), .soft_reset(soft_reset), .read_enb(read_enb), .lfd_state(lfd_state),
.data_in(data_in), .empty(empty), .full(full), .data_out(data_out));

integer k;

//clock 100 MHz (10 ns time period)
initial begin
clock=1'b0;
forever #5 clock=~clock;
end

initial begin
$monitor("Time=%0t | reset=%b | write=%b read=%b| din=%h dout=%h | empty=%b full=%b",
$time, resetn, write_enb, read_enb, data_in, data_out, empty, full);
end

task reset_dut;
begin
@(negedge clock);
resetn=1'b0;
write_enb=1'b0;
soft_reset=1'b0;
read_enb=1'b0;
lfd_state=1'b0;
data_in=8'b0;

@(negedge clock);
resetn=1'b1;
end
endtask

//send packet = header+payload+parity
task send_packet(input [5:0]length, input[1:0]addr);
reg [7:0]header, parity, payload;
begin
//initialize parity and header
parity=8'b0;
header={length,addr};

//send lfd_state 1 data 1 clock cycle prior (due to data_in from register)
@(negedge clock);
lfd_state=1'b1;

//send header byte
@(negedge clock);
lfd_state=1'b0;
write_enb=1'b1;
data_in=header;
parity=parity^header;
$display("Header sent in %0t | Header:%h, length=%0d, addr=%b",$time, header, length, addr);

//send payload bytes
for(k=0;k<length;k=k+1)
begin
@(negedge clock);
payload={$random}%256;
data_in=payload;
parity=parity^payload;
$display("Payload sent in %0t | Payload:%h, k=%0d",$time, payload, k);
end

//send parity byte
@(negedge clock);
data_in=parity;
$display("Parity sent in %0t | Parity:%h",$time, parity);

//stop sending packet
@(negedge clock);
write_enb=1'b0;
data_in=8'h00;
end
endtask

//read packet
task read_packet;
begin
@(negedge clock);
read_enb=1'b1;
wait(empty==1'b1);
@(negedge clock);
read_enb=1'b0;
$display("Packet read in %0t",$time);
end
endtask

//Verification
initial begin

//TEST 1: Basic send and read test
reset_dut();
send_packet(6'd5,2'b10);
#20;
read_packet();
#30;//data out should go 8'bz

//TEST 2: Full payload stress test
reset_dut();
send_packet(6'd14,2'b01);//all 16 bytes
#10;
if (full==1'b1)
$display("pass:full payload test");
else
$display("fail:full payload test");
read_packet();
#30;//again data_out should go to high impedence

//TEST 3: Soft Reset test
reset_dut();
send_packet(6'd4,2'b00);
#20;
@(negedge clock);
soft_reset=1'b1;
@(negedge clock);
soft_reset=1'b0;
#20;
read_packet();
if(empty==1'b1 && data_out==8'bz)
$display("pass:soft reset");
else
$display("fail:soft reset");

#40;
$display("All tests complete");
$finish;
end
endmodule