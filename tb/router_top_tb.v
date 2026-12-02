`timescale 1ns/1ps

module router_top_tb;
reg clock, resetn;
reg read_enb_0, read_enb_1, read_enb_2;
reg pkt_valid;
reg [7:0]data_in;

wire [7:0]data_out_0, data_out_1, data_out_2;
wire vld_out_0, vld_out_1, vld_out_2;
wire err, busy;

integer i;

router_top DUT(.clock(clock), .resetn(resetn), .read_enb_0(read_enb_0), .read_enb_1(read_enb_1), .read_enb_2(read_enb_2),
.pkt_valid(pkt_valid), .data_in(data_in), .data_out_0(data_out_0), .data_out_1(data_out_1), .data_out_2(data_out_2),
.vld_out_0(vld_out_0), .vld_out_1(vld_out_1), .vld_out_2(vld_out_2), .err(err), .busy(busy));

//clock
initial begin
clock=1'b1;
forever #5 clock=~clock;
end

//reset
task reset_dut;
begin
@(negedge clock);
resetn=1'b0;
pkt_valid=1'b0;
data_in=8'h00;
read_enb_0=1'b0;
read_enb_1=1'b0;
read_enb_2=1'b0;

 @(negedge clock);
resetn=1'b1;
end
endtask

//send packet(header, payload, parity)
task send_packet(input [5:0]length, input [1:0]addr, input inject_error);
reg [7:0]header, payload, parity;
begin
parity=8'h00;
header={length, addr};

//header
@(negedge clock);
wait(!busy);
pkt_valid=1'b1;
data_in=header;
parity=parity^header;

//payload
for(i=0;i<length;i=i+1)begin
@(negedge clock);
wait(!busy);
pkt_valid=1'b1;
payload={$random}%256;
data_in=payload;
parity=parity^payload;
end

//parity
@(negedge clock);
wait(!busy);
pkt_valid=1'b0;
if(inject_error)
data_in=~parity;
else
data_in=parity;

@(negedge clock);
data_in=8'h00;
end
endtask

//destination read
task read_channel(input [1:0]addr);
begin
case(addr)
2'b00: begin
wait(vld_out_0==1'b1);
@(negedge clock);
read_enb_0=1'b1;
wait(vld_out_0==1'b0);
@(negedge clock);
read_enb_0=1'b0;
end

2'b01: begin
wait(vld_out_1==1'b1);
@(negedge clock);
read_enb_1=1'b1;
wait(vld_out_1==1'b0);
@(negedge clock);
read_enb_1=1'b0;
end

2'b10: begin
wait(vld_out_2==1'b1);
@(negedge clock);
read_enb_2=1'b1;
wait(vld_out_2==1'b0);
@(negedge clock);
read_enb_2=1'b0;
end
endcase
end
endtask

initial begin
reset_dur();

//TEST 1: Send normal packet
$display("\n===TEST 1: NORMAL PACKET SENT TO RECEIVER 1===");
fork
send_packet(6'd3,2'b01,1'b0);
read_channel(2'b01);
join
#20;
if(err==1'b0) $display("PASS");
else $display("FAIL");

//TEST 2: Force busy by sending extra bytes in payload
$display("/n===TEST2:FORCE BUSY===");
fork
send_packet(6'd20,2'b10,1'b0);
begin
#80;//wait to assert busy
read_channel(2'b01);
end
join
#20;
if(err==1'b0)$display("PASS");
else $display("FAIL");

//TEST 3: Send corrupted packet to destination 2
$display("\n===TEST 3:Send corrupted packet===");
fork
send_packet(6'd7,2'b10,1'b1);
read_channel(2'b10);
join
#20;
if(err==1'b1)$display("PASS");
else $display("FALSE");

//TEST 4:30 cycle Timeout soft reset
$display("/n===TEST 4:Test Soft Reset");
send_packet(6'd4,2'b00,1'b0);
wait(vld_out_0==1'b1);
repeat(34)@(posedge clock);
#1;
if(vld_out_0==1'b0) $display("PASS");
else $display("FAIL");
#30;
$finish;
end
endmodule