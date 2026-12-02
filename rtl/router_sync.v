module router_sync(
input detect_add,
input [1:0]data_in,
input write_enb_reg,
input clock,
input resetn,
input read_enb_0,
input read_enb_1,
input read_enb_2,
input empty_0,
input empty_1,
input empty_2,
input full_0,
input full_1,
input full_2,
output vld_out_0,
output vld_out_1,
output vld_out_2,
output reg[2:0] write_enb,
output reg fifo_full,
output reg soft_reset_0,
output reg soft_reset_1,
output reg soft_reset_2);

reg [1:0]int_addr_reg;
reg [4:0]count0, count1, count2;

//latch internal register on detect address
always@(posedge clock)begin
if(!resetn)begin
int_addr_reg<=2'b11;//unused
end
else if(detect_add)begin
int_addr_reg<=data_in;
end
end 

//data routing
always@(*) begin
write_enb=3'b000;
fifo_full=1'b0;
//combinational fifo_full and write_enb for zero latency with fsm and register
case(int_addr_reg)
2'b00: begin
fifo_full=full_0;
if(write_enb_reg) write_enb=3'b001;
end
2'b01:begin
fifo_full=full_1;
if(write_enb_reg) write_enb=3'b010;
end
2'b10:begin
fifo_full=full_2;
if(write_enb_reg) write_enb=3'b100;
end
default: begin
write_enb=3'b000;
fifo_full=1'b0;
end
endcase
end

//vld_out flag
assign vld_out_0=~empty_0;
assign vld_out_1=~empty_1;
assign vld_out_2=~empty_2;

//enforce soft_reset for FIFO_0
always@(posedge clock)begin
if(!resetn)begin
count0<=5'd0;
soft_reset_0<=1'b0;
end
else if(!vld_out_0 || read_enb_0)begin
count0<=5'd0;
soft_reset_0<=1'b0;
end
else if(count0==5'd29)begin
count0<=5'd0;
soft_reset_0<=1'b1;
end
else begin
count0<=count0+1'b1;
soft_reset_0<=1'b0;
end
end

//enforce soft_reset for FIFO_1
always@(posedge clock)begin
if(!resetn)begin
count1<=5'd0;
soft_reset_1<=1'b0;
end
else if(!vld_out_1 || read_enb_1)begin
count1<=5'd0;
soft_reset_1<=1'b0;
end
else if(count1==5'd29)begin
count1<=5'd0;
soft_reset_1<=1'b1;
end
else begin
count1<=count1+1'b1;
soft_reset_1<=1'b0;
end
end

//enforce soft_reset for FIFO_2
always@(posedge clock)begin
if(!resetn)begin
count2<=5'd0;
soft_reset_2<=1'b0;
end
else if(!vld_out_2 || read_enb_2)begin
count2<=5'd0;
soft_reset_2<=1'b0;
end
else if(count2==5'd29)begin
count2<=5'd0;
soft_reset_2<=1'b1;
end
else begin
count2<=count2+1'b1;
soft_reset_2<=1'b0;
end
end

endmodule
