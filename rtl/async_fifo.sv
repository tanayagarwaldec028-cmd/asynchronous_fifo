`timescale 1ns/1ps

module async_fifo #(
    parameter DATA_WIDTH=8,
    parameter ADDR_WIDTH=3
)(
input logic wr_clk,
input logic rd_clk,
input logic rst_n,
input logic wr_en,
input logic rd_en,
input logic[DATA_WIDTH-1:0]din,
output logic[DATA_WIDTH-1:0]dout,
output logic full,
output logic empty
);

localparam DEPTH=(1<<ADDR_WIDTH);
localparam PTR_WIDTH=ADDR_WIDTH+1;

logic[DATA_WIDTH-1:0]mem[0:DEPTH-1];

logic[PTR_WIDTH-1:0]wr_bin;
logic[PTR_WIDTH-1:0]rd_bin;

logic[PTR_WIDTH-1:0]wr_gray;
logic[PTR_WIDTH-1:0]rd_gray;

logic[PTR_WIDTH-1:0]wr_bin_next;
logic[PTR_WIDTH-1:0]rd_bin_next;

logic[PTR_WIDTH-1:0]wr_gray_next;
logic[PTR_WIDTH-1:0]rd_gray_next;

logic[PTR_WIDTH-1:0]rd_gray_sync1;
logic[PTR_WIDTH-1:0]rd_gray_sync2;

logic[PTR_WIDTH-1:0]wr_gray_sync1;
logic[PTR_WIDTH-1:0]wr_gray_sync2;

function automatic logic[PTR_WIDTH-1:0]
bin_to_gray(input logic[PTR_WIDTH-1:0]bin);
bin_to_gray=(bin>>1)^bin;
endfunction

always_comb begin
    wr_bin_next=wr_bin;
    if(wr_en && !full)
    wr_bin_next=wr_bin+1'b1;

    rd_bin_next=rd_bin;
    if(rd_en && !empty)
    rd_bin_next=rd_bin+1'b1;

wr_gray_next=bin_to_gray(wr_bin_next);
rd_gray_next=bin_to_gray(rd_bin_next);

end

always_ff @(posedge wr_clk or negedge rst_n) begin
    if(!rst_n) begin
        wr_bin<=1'b0;
        wr_gray<=1'b0;
    end
    else begin
        if(wr_en && !full) begin
            mem[wr_bin[ADDR_WIDTH-1:0]]<=din;
        end
        wr_bin<=wr_bin_next;
        wr_gray<=wr_gray_next;
    end
end

always_ff @(posedge rd_clk or negedge rst_n)begin
    if(!rst_n) begin
        rd_bin<=0;
        rd_gray<=0;
        dout<=0;
    end

    else begin
        if(rd_en && !empty) begin
            dout<=mem[rd_bin[ADDR_WIDTH-1:0]];
        end

        rd_bin<=rd_bin_next;
        rd_gray<=rd_gray_next;
    end
end


always_ff @(posedge wr_clk or negedge rst_n) begin
    if(!rst_n) begin
        rd_gray_sync1<=0;
        rd_gray_sync2<=0;
    end

    else begin
        rd_gray_sync1<=rd_gray;
        rd_gray_sync2<=rd_gray_sync1;
    end
end

always_ff @(posedge wr_clk or negedge rst_n) begin
    if(!rst_n) begin
        wr_gray_sync1<=0;
        wr_gray_sync2<=0;
    end

    else begin
        wr_gray_sync1<=wr_gray;
        wr_gray_sync2<=wr_gray_sync1;
    end
end

always_ff @(posedge wr_clk or negedge rst_n)begin
    if(!rst_n)
    full<=1'b0;

    else 
    full<=(wr_gray_next=={~rd_gray_sync2[PTR_WIDTH-1:PTR_WIDTH-2],rd_gray_sync2[PTR_WIDTH-3:0]});
    end

    always_ff @(posedge rd_clk or negedge rst_n) begin
        if(!rst_n)
        empty<=1'b1;
        else
        empty<=(rd_gray_next==wr_gray_sync2);
    end
endmodule