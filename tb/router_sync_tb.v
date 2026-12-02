module router_sync_tb;
reg detect_add;
reg [1:0]data_in;
reg write_enb_reg;
reg clock;
reg resetn;
reg read_enb_0;
reg read_enb_1;
reg read_enb_2;
reg empty_0;
reg empty_1;
reg empty_2;
reg full_0;
reg full_1;
reg full_2;
wire vld_out_0;
wire vld_out_1;
wire vld_out_2;
wire [2:0] write_enb;
wire fifo_full;
wire soft_reset_0;
wire soft_reset_1;
wire soft_reset_2;

router_synch DUT(.detect_add(detect_add), .data_in(data_in), .write_enb_reg(write_enb_reg), .clock(clock), .resetn(resetn),
.read_enb_0(read_enb_0), .read_enb_1(read_enb_1), .read_enb_2(read_enb_2), .empty_0(empty_0), .empty_1(empty_1), .empty_2(empty_2),
.full_0(full_0), .full_1(full_1), .full_2(full_2), .vld_out_0(vld_out_0),.vld_out_1(vld_out_1),
.vld_out_2(vld_out_2),.write_enb(write_enb),.fifo_full(fifo_full),
.soft_reset_0(soft_reset_0),.soft_reset_1(soft_reset_1),.soft_reset_2(soft_reset_2));

initial begin
clock=1'b0;
forever #5 clock=~clock;
end

task reset_dut;
begin
@(negedge clock);
resetn=1'b0;
detect_add=1'b0;
data_in=2'b00;
write_enb_reg=1'b0;
read_enb_0=1'b0;
read_enb_1=1'b0;
read_enb_2=1'b0;
empty_0=1'b1;
empty_1=1'b1;
empty_2=1'b1;
full_0=1'b0;
full_1=1'b0;
full_2=1'b0;

@(negedge clock);
resetn=1'b1;
end
endtask

task write_pkt(input [1:0]addr);
begin
@(negedge clock);
detect_add=1'b1;
data_in=addr;
write_enb_reg=1'b1;
full_0=(addr==2'b00);
full_1=(addr==2'b01);
full_2=(addr==2'b10);

@(negedge clock);
detect_add=1'b0;
data_in=2'b11;

$display("[ADDR %b] write_enb=%b | fifo_full=%b", addr, write_enb, fifo_full);

@(negedge clock);
write_enb_reg=1'b0;
full_0=1'b0;
full_1=1'b0;
full_2=1'b0;
#10;
end
endtask

task soft_reset0;
begin
@(negedge clock);
empty_0=1'b0;
read_enb_1=1'b0;

repeat(30) @(posedge clock);
#1;
if(soft_reset_0==1'b1)$display("PASS");
else $display("FAIL");

//cleanup
@(negedge clock);
empty_0=1'b1;
end
endtask

task timeout;
begin
@(negedge clock);
empty_1=1'b0;
read_enb_1=1'b0;

repeat(15)@(posedge clock);
@(negedge clock);
read_enb_1=1'b1;

repeat(17)@(posedge clock);
#1;
if(soft_reset_1==1'b0) $display("PASS");
else $display("FAIL");

@(negedge clock);
empty_1=1'b1;
read_enb_1=1'b0;
end
endtask

initial begin
reset_dut();

$display("/n===TEST 1: PACKET ROUTING & FIFO FULL===");
write_pkt(2'b00);
write_pkt(2'b01);
write_pkt(2'b10);

$display("/n===TEST 2: SOFT RESET TIMEOUT===");
soft_reset0;

$display("/n===TEST 3: READ ENABLE PREVENTS TIMEOUT===");
timeout();

#20;
$finish;
end
endmodule
