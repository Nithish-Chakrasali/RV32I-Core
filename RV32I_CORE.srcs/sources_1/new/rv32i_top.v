`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.12.2026 16:12:17
// Design Name: 
// Module Name: rv32i_top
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

module rv32i_top #(
    parameter INIT_FILE = "program.hex"
)(
    input wire clk,
    input wire rst
);

    // Internal connections
    wire [31:0] pc;
    wire [31:0] instr;

    wire [31:0] dmem_rdata;
    wire        dmem_read;
    wire        dmem_write;
    wire [31:0] dmem_addr;
    wire [31:0] dmem_wdata;
    wire [3:0]  dmem_wstrb;


    // Instruction Memory
    imem #(
        .DEPTH(1024),
        .ADDR_BITS(10),
        .INIT_FILE(INIT_FILE)
    ) u_imem (
        .addr(pc),
        .instr(instr)
    );


    // RV32I Core
    rv32i_core u_core (
        .clk(clk),
        .rst(rst),

        .instr(instr),
        .pc(pc),

        .dmem_rdata(dmem_rdata),

        .dmem_read(dmem_read),
        .dmem_write(dmem_write),
        .dmem_addr(dmem_addr),
        .dmem_wdata(dmem_wdata),
        .dmem_wstrb(dmem_wstrb)
    );


    // Data Memory
    dmem #(
        .DEPTH(1024),
        .ADDR_BITS(10)
    ) u_dmem (
        .clk(clk),
        .mem_write(dmem_write),

        .addr(dmem_addr),
        .wdata(dmem_wdata),
        .wstrb(dmem_wstrb),

        .rdata(dmem_rdata)
    );

endmodule

