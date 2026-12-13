`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05.12.2026 17:21:15
// Design Name: 
// Module Name: alu_decoder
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

`include "rv32i_defines.vh"

module alu_decoder(
    input wire [3:0] alu_op,
    input wire [2:0] func3,          // From the Program Memory
    input wire       funct7_5,       // typically instru[30], indicates wheather the inst is add/sub
    input wire       opcode_5,       // instr[5] : 1 - R-type , 0 - I-type
    output reg [3:0] alu_ctrl        // Alu control output 
);

always @(*) begin
    alu_ctrl = `ALU_ADD;

    case (alu_op)
        `ALUOP_ADD: alu_ctrl = `ALU_ADD;
        `ALUOP_PASS_B: alu_ctrl = `ALU_PASS_B;
        `ALUOP_FUNCT:begin
            case (func3)
                3'b000: alu_ctrl = (funct7_5 && opcode_5) ? `ALU_SUB : `ALU_ADD; 
                3'b001: alu_ctrl = `ALU_SLL;
                3'b010: alu_ctrl = `ALU_SLT;
                3'b011: alu_ctrl = `ALU_SLTU;
                3'b100: alu_ctrl = `ALU_XOR;
                3'b101: alu_ctrl = funct7_5 ? `ALU_SRA : `ALU_SRL;
                3'b110: alu_ctrl = `ALU_OR;
                3'b111: alu_ctrl = `ALU_AND;
                default: alu_ctrl = `ALU_ADD;              
            endcase
        end 
        default: alu_ctrl = `ALU_ADD; 
    endcase
end
endmodule
