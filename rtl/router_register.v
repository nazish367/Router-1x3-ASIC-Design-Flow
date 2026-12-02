module router_register(
input clock,
input resetn,
input pkt_valid,
input [7:0]data_in,
input fifo_full,
input rst_int_reg,
input detect_add,
input ld_state,
input laf_state,
input full_state,
input lfd_state,
output reg parity_done,
output reg low_pkt_valid,
output reg err,
output reg [7:0]dout);

reg [7:0]in_header; 
reg [7:0]in_fifo; 
reg [7:0]parity_reg;
reg parity_prev;
reg [7:0]in_packet;

//data out block
always@(posedge clock)begin
if(!resetn)begin
dout<=8'b0;
end
else if(lfd_state)begin
dout<=in_header;
end
else if(ld_state && !fifo_full)begin
dout<=data_in;
end
else if(laf_state)begin
dout<=in_fifo;
end
end

//Header & FIFO full holding registers
always@(posedge clock)begin
if(!resetn)begin
in_header<=8'b0;
in_fifo<=8'b0;
end
else begin
if(detect_add && pkt_valid)begin
in_header<=data_in;
end
else if(ld_state && fifo_full)begin
in_fifo<=data_in;
end
end
end

//low_pkt_valid state
always@(posedge clock)begin
if(!resetn)begin
low_pkt_valid<=1'b0;
end
else if(rst_int_reg)begin
low_pkt_valid<=1'b0;
end
else if(ld_state && !pkt_valid)begin
low_pkt_valid<=1'b1;
end
end

//parity done state
always@(posedge clock)begin
if(!resetn)begin
parity_done<=1'b0;
parity_prev<=1'b0;
end
else if(detect_add)begin
parity_done<=1'b0;
parity_prev<=1'b0;
end
else if((ld_state && !fifo_full && !pkt_valid)||(laf_state && low_pkt_valid && !parity_prev)) begin
parity_done<=1'b1;
parity_prev<=1'b1;
end
end

//calculate internal parity
always@(posedge clock)begin
if(!resetn)begin
parity_reg<=8'b0;
end
else if(detect_add)begin
parity_reg<=8'b0;
end
else if(lfd_state)begin
parity_reg<=parity_reg^in_header;
end
else if(ld_state && pkt_valid && !full_state)begin
parity_reg<=parity_reg^data_in;
end
end

//hold parity byte in internal register
always@(posedge clock)begin
if(!resetn)begin
in_packet<=8'b0;
end
else if(detect_add)begin
in_packet<=8'b0;
end
else if((ld_state && !fifo_full && !pkt_valid) || (laf_state && low_pkt_valid && !parity_prev))begin
in_packet<=data_in;
end
end

//calculate error
always@(posedge clock)begin
if(!resetn)begin
err<=1'b0;
end
else if(parity_done)begin
if(parity_reg==in_packet)begin
err<=1'b0;
end
else begin
err<=1'b1;
end
end
end

endmodule
