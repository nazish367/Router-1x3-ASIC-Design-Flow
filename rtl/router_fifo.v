module router_fifo(
	input clock,
	input resetn,
	input write_enb,
	input soft_reset,
	input read_enb,
	input lfd_state,
	input [7:0] data_in,
	output empty,
	output full,
	output [7:0] data_out);

reg [8:0]mem[15:0];

//1 extra bit in counter to detect empty or full 
reg [4:0]rptr; 
reg [4:0]wptr;

//counter will have max value 64 (63 payload + 1 parity) after detecting 1 header 
reg [6:0]counter;
integer i;
reg lfd_state_d; // required for delaying lfd_state by 1 clock cycle to synchronize with data_in from register 

assign empty=(wptr==rptr);// for empty rptr=0_0000 and wptr=0_0000
// when full case 1: rptr=1_0000 and wptr=0_0000 | case 2: rptr=0_0000 and wptr=1_0000
assign full=(rptr[3:0]==wptr[3:0])&&(rptr[4]!=wptr[4]);

always@(posedge clock)begin
if(!resetn)begin
lfd_state_d<=1'b0;
end
else begin
lfd_state_d<=lfd_state;
end
end

//write operation
always@(posedge clock)begin
if(!resetn)begin
wptr<=0;
for(i=0;i<16;i=i+1)begin
mem[i]<=9'b0;
end
end
else if(soft_reset)begin // separate resetna nd soft_reset because resetn has higher precedence
wptr<=0;
for(i=0;i<16;i=i+1)begin
mem[i]<=9'b0;
end
end
else if(write_enb && !full)begin
mem[wptr[3:0]]<={lfd_state_d,data_in};
wptr<=wptr+1'b1;
end
end

//counter logic
always@(posedge clock)begin
if(!resetn)begin
counter<=7'b0;
end
else if(soft_reset)begin
counter<=7'b0;
end
else if(read_enb && !empty)begin
if(mem[rptr[3:0]][8]==1'b1)begin//if header detected
counter<=mem[rptr[3:0]][7:2]+1'b1;//add payload length+1
end 
else if(counter!=7'b0)begin
counter<=counter-1'b1;
end
end
end

//read operation
reg tri_enb;
reg [7:0]data_out_reg;

assign data_out=tri_enb?data_out_reg:8'bZ;

always@(posedge clock)begin
if(!resetn)begin
rptr<=0;
data_out_reg<=8'b0;
tri_enb<=1'b1;
end
else if(soft_reset)begin
rptr<=0;
tri_enb<=1'b0;
end
else if(read_enb && !empty)begin
data_out_reg<=mem[rptr[3:0]][7:0];//parity, payload, header out
rptr<=rptr+1'b1;
tri_enb<=1'b1;
end
else if(counter==7'b0)begin//packet completely read
tri_enb<=1'b0;
end
end

endmodule
