`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05.12.2026 17:36:00
// Design Name: 
// Module Name: control_unit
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

module control_unit(

    input wire [6:0] opcode,

    output reg       reg_write,
    output reg [2:0] imm_src,
    output reg       alu_src_a,
    output reg       alu_src_b,
    output reg       mem_write,
    output reg       mem_read,
    output reg [1:0] result_src,
    output reg       branch,
    output reg       jump,
    output reg       jalr,
    output reg [3:0] alu_op

);
  
  always @(*) begin

    reg_write = 1'b0;
    imm_src   = `IMM_I;
    alu_src_a = 1'b0;
    alu_src_b = 1'b0;
    mem_write = 1'b0;
    mem_read  = 1'b0;
    result_src = 2'b00;
    branch    = 1'b0;
    jump      = 1'b0;
    jalr      = 1'b0;
    alu_op    = `ALUOP_ADD;
    
    case(opcode)
      `OPCODE_RTYPE : begin
          reg_write = 1'b1;
          imm_src   = `IMM_I;
          alu_src_a = 1'b0;
          alu_src_b = 1'b0;
          mem_write = 1'b0;
          mem_read  = 1'b0;
          result_src = 2'b00;
          branch    = 1'b0;
          jump      = 1'b0;
          jalr      = 1'b0;
          alu_op    = `ALUOP_FUNCT;
        end
        `OPCODE_ITYPE : begin
          reg_write = 1'b1;
          imm_src   = `IMM_I;
          alu_src_a = 1'b0;
          alu_src_b = 1'b1;
          mem_write = 1'b0;
          mem_read  = 1'b0;
          result_src = 2'b00;
          branch    = 1'b0;
          jump      = 1'b0;
          jalr      = 1'b0;
          alu_op    = `ALUOP_FUNCT;
        end
        `OPCODE_LOAD : begin
            reg_write = 1'b1;
            imm_src   = `IMM_I;
            alu_src_a = 1'b0;
            alu_src_b = 1'b1;
            mem_write = 1'b0;
            mem_read  = 1'b1;
            result_src = 2'b01;
            branch    = 1'b0;
            jump      = 1'b0;
            jalr      = 1'b0;
            alu_op    = `ALUOP_ADD;
          end
          `OPCODE_STORE : begin
            reg_write = 1'b0;
            imm_src   = `IMM_S;
            alu_src_a = 1'b0;
            alu_src_b = 1'b1;
            mem_write = 1'b1;
            mem_read  = 1'b0;
            result_src = 2'b00;
            branch    = 1'b0;
            jump      = 1'b0;
            jalr      = 1'b0;
            alu_op    = `ALUOP_ADD;
          end
          `OPCODE_BRANCH : begin
            reg_write = 1'b0;
            imm_src   = `IMM_B;
            alu_src_a = 1'b0;
            alu_src_b = 1'b0;
            mem_write = 1'b0;
            mem_read  = 1'b0;
            result_src = 2'b00;
            branch    = 1'b1;
            jump      = 1'b0;
            jalr      = 1'b0;
            alu_op    = `ALUOP_ADD;
          end
      	  `OPCODE_JAL : begin
            reg_write = 1'b1;
            imm_src   = `IMM_J;
            alu_src_a = 1'b1;
            alu_src_b = 1'b1;
            mem_write = 1'b0;
            mem_read  = 1'b0;
            result_src = 2'b10;
            branch    = 1'b0;
            jump      = 1'b1;
            jalr      = 1'b0;
            alu_op    = `ALUOP_ADD;
          end
          `OPCODE_JALR : begin
            reg_write = 1'b1;
            imm_src   = `IMM_I;
            alu_src_a = 1'b0;
            alu_src_b = 1'b1;
            mem_write = 1'b0;
            mem_read  = 1'b0;
            result_src = 2'b10;
            branch    = 1'b0;
            jump      = 1'b1;
            jalr      = 1'b1;
            alu_op    = `ALUOP_ADD;
          end
      	  `OPCODE_LUI : begin
            reg_write = 1'b1;
            imm_src   = `IMM_U;
            alu_src_a = 1'b0;
            alu_src_b = 1'b1;
            mem_write = 1'b0;
            mem_read  = 1'b0;
            result_src = 2'b00;
            branch    = 1'b0;
            jump      = 1'b0;
            jalr      = 1'b0;
            alu_op    = `ALUOP_PASS_B;
          end
      	  `OPCODE_AUIPC : begin
            reg_write = 1'b1;
            imm_src   = `IMM_U;
            alu_src_a = 1'b1;
            alu_src_b = 1'b1;
            mem_write = 1'b0;
            mem_read  = 1'b0;
            result_src = 2'b00;
            branch    = 1'b0;
            jump      = 1'b0;
            jalr      = 1'b0;
            alu_op    = `ALUOP_ADD;
          end
      	  `OPCODE_FENCE : begin
            reg_write = 1'b0;
            imm_src   = `IMM_I;
            alu_src_a = 1'b0;
            alu_src_b = 1'b0;
            mem_write = 1'b0;
            mem_read  = 1'b0;
            result_src = 2'b00;
            branch    = 1'b0;
            jump      = 1'b0;
            jalr      = 1'b0;
            alu_op    = `ALUOP_ADD;
          end
          `OPCODE_SYSTEM : begin
            reg_write = 1'b0;
            imm_src   = `IMM_I;
            alu_src_a = 1'b0;
            alu_src_b = 1'b0;
            mem_write = 1'b0;
            mem_read  = 1'b0;
            result_src = 2'b00;
            branch    = 1'b0;
            jump      = 1'b0;
            jalr      = 1'b0;
            alu_op    = `ALUOP_ADD;
          end
    endcase
  end
endmodule

