`timescale 1ns/1ps

module async_fifo_tb;
parameter DATA_WIDTH=8;
parameter ADDR_WIDTH=3;
parameter DEPTH=1<<ADDR_WIDTH;

logic wr_clk;
logic rd_clk;
logic rst_n;

logic wr_en;
logic rd_en;

logic[DATA_WIDTH-1:0]din;
logic[DATA_WIDTH-1:0]dout;

logic full;
logic empty;

async_fifo #(
    .DATA_WIDTH(DATA_WIDTH),
    .ADDR_WIDTH(ADDR_WIDTH)
)DUT(
    .wr_clk(wr_clk),
    .rd_clk(rd_clk),
    .rst_n(rst_n),

    .wr_en(wr_en),
    .rd_en(rd_en),

    .din(din),
    .dout(dout),

    .full(full),
    .empty(empty)
);

initial begin
    wr_clk=0;
    forever #5 wr_clk=~wr_clk;
end

initial begin
    rd_clk=0;
    forever #7 rd_clk=~rd_clk;
end

task automatic write_data(input logic[7:0]data);
begin
 @(negedge wr_clk)
if(full) begin
    $display("ERROR:FIFO FULL DURING WRITE");
end
wr_en=1'b1;
din=data;
@(negedge wr_clk)
wr_en=0;
$display("WRITE:DATA=%0D",data);
end
endtask

task automatic read_data(input logic[7:0]expected);
begin
    wait(empty==0);
    @(negedge rd_clk);
    rd_en=1;
    @(posedge rd_clk);
    #1
    if(dout!=expected)begin
        $display("ERROR:Expected=%0d,got=%0d",expected,dout);
    $finish;
    end
    else begin
        $display("READ:DATA=%0d|pass",dout);
    end
    @(negedge rd_clk);
    rd_en=0;
end
endtask

integer i;
initial begin
    $dumpfile("asyn_fifo.vcd");
    $dumpvars(0,async_fifo_tb);

    rst_n=0;
    wr_en=0;
    rd_en=0;

    din=0;

    #25
    rst_n=1;

    $display("\n=====FIFO TEST STARTS====\n");

    $display("\n Test 1:writing data\n");
    for(i=1;i<=DEPTH;i=i+1) begin
        write_data(i*10);
    end

    wait(full==1);
    $display("\n FIFO FULL=%0b\n",full);

    $display("\n Test 2:READING DATA\n");
    for(i=1;i<=DEPTH;i=i+1) begin
        read_data(i*10);
    end

    wait(empty==1);
    $display("\nFIFO EMPTY=%0b",empty);

    $display("\n TEST 3:second Write/read test\n");
    for(i=1;i<=4;i=i+1) begin
        write_data(i*5);
    end
    for(i=1;i<=4;i=i+1) begin
        read_data(i*5);
    end
    wait(empty==1);
    $display("\n====ALL TEST PASSED=====\n");

    #20
    $finish;
end
endmodule