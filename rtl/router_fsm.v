module router_fsm(
input clock,
input resetn,
input pkt_valid,
input parity_done,
input [1:0]data_in,
input soft_reset_0,
input soft_reset_1,
input soft_reset_2,
input fifo_full,
input low_pkt_valid,
input fifo_empty_0,
input fifo_empty_1,
input fifo_empty_2,
output busy,
output detect_add,
output ld_state,
output laf_state,
output full_state,
output write_enb_reg,
output rst_int_reg,
output lfd_state);

parameter
DECODE_ADDRESS=3'b000,
LOAD_FIRST_DATA=3'b001,
LOAD_DATA=3'b010,
WAIT_TILL_EMPTY=3'b011,
LOAD_PARITY=3'b100,
CHECK_PARITY_ERROR=3'b101,
FIFO_FULL_STATE=3'b110,
LOAD_AFTER_FULL=3'b111;

reg [2:0]state, next_state;
reg [1:0]addr;

//Address detection block
always@(posedge clock)begin
if(!resetn) addr<=2'b00;
else if (detect_add) addr<=data_in;
end

//present state block
always@(posedge clock)begin
if(!resetn) state<=DECODE_ADDRESS;
else if((soft_reset_0 && addr==2'b00)||(soft_reset_1 && addr==2'b01)||(soft_reset_2 && addr==2'b10)) state<=DECODE_ADDRESS;
else state<=next_state;
end

//state transition combinational block
always@(*) begin
next_state=DECODE_ADDRESS;
case(state)
DECODE_ADDRESS: begin
if((pkt_valid && data_in[1:0]==2'b00 && fifo_empty_0)
||(pkt_valid && data_in[1:0]==2'b01 && fifo_empty_1)
||(pkt_valid && data_in[1:0]==2'b10 && fifo_empty_2)) next_state=LOAD_FIRST_DATA;
else if((pkt_valid && data_in[1:0]==2'b00 && !fifo_empty_0)
||(pkt_valid && data_in[1:0]==2'b01 && !fifo_empty_1)
||(pkt_valid && data_in[1:0]==2'b10 && !fifo_empty_2)) next_state=WAIT_TILL_EMPTY;
end
LOAD_FIRST_DATA: begin
next_state=LOAD_DATA;
end
LOAD_DATA: begin
if(fifo_full)next_state=FIFO_FULL_STATE;
else if(!fifo_full && !pkt_valid)next_state=LOAD_PARITY;
else next_state=LOAD_DATA;
end
WAIT_TILL_EMPTY: begin
if((fifo_empty_0 && addr==2'b00)||(fifo_empty_1 && addr==2'b01)||(fifo_empty_2 && addr==2'b10)) next_state=LOAD_FIRST_DATA;
else next_state=WAIT_TILL_EMPTY;
end
LOAD_PARITY: begin
next_state=CHECK_PARITY_ERROR;
end
CHECK_PARITY_ERROR: begin
if(fifo_full) next_state=FIFO_FULL_STATE;
else if (!fifo_full) next_state=DECODE_ADDRESS;
end
FIFO_FULL_STATE: begin
if(!fifo_full)next_state=LOAD_AFTER_FULL;
else if(fifo_full) next_state=FIFO_FULL_STATE;
end
LOAD_AFTER_FULL: begin
if(!parity_done && low_pkt_valid)next_state=LOAD_PARITY;
else if(!parity_done && !low_pkt_valid) next_state=LOAD_DATA;
else if(parity_done) next_state=DECODE_ADDRESS;
end
endcase
end

//output
assign detect_add=(state==DECODE_ADDRESS);
assign lfd_state=(state==LOAD_FIRST_DATA);
assign ld_state=(state==LOAD_DATA);
assign rst_int_reg=(state==CHECK_PARITY_ERROR);
assign full_state=(state==FIFO_FULL_STATE);
assign laf_state=(state==LOAD_AFTER_FULL);
assign write_enb_reg=(state==LOAD_DATA)||(state==LOAD_PARITY)||(state==LOAD_AFTER_FULL);
assign busy=(state==LOAD_FIRST_DATA)||(state==LOAD_PARITY)||(state==CHECK_PARITY_ERROR)||(state==FIFO_FULL_STATE)||(state==LOAD_AFTER_FULL)||(state==WAIT_TILL_EMPTY);

endmodule
