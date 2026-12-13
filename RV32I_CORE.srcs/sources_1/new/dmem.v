`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.12.2026 16:13:04
// Design Name: 
// Module Name: dmem
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module dmem #(
    parameter DEPTH = 1024,
    parameter ADDR_BITS = 10
)(
    input wire clk,
    input wire mem_write,

    input wire [31:0] addr,
    input wire [31:0] wdata,
    input wire [3:0] wstrb,

    output wire [31:0] rdata
);

// 32-bit data memory
reg [31:0] mem [0:DEPTH-1];

integer i;

// Initialise all memory locations to zero
initial begin
    for (i = 0; i < DEPTH; i = i + 1) begin
        mem[i] = 32'd0;
    end
end

// Combinational read operation
wire [ADDR_BITS-1:0] word_index;
assign word_index = addr[ADDR_BITS+1:2];
assign rdata = mem[word_index];

// Synchronous byte-enabled write operation
always @(posedge clk) begin
    if (mem_write) begin

        if (wstrb[0])
            mem[word_index][7:0] <= wdata[7:0];

        if (wstrb[1])
            mem[word_index][15:8] <= wdata[15:8];

        if (wstrb[2])
            mem[word_index][23:16] <= wdata[23:16];

        if (wstrb[3])
            mem[word_index][31:24] <= wdata[31:24];

    end
end

endmodule
