`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05.12.2026 12:05:20
// Design Name: 
// Module Name: Alu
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


`timescale 1ns/1ns

`include "rv32i_defines.vh"

module alu(
  
  input wire [31:0] a,
  input wire [31:0] b,
  input wire [3:0]  alu_ctrl,
  output reg [31:0] result
);
  
  wire [4:0] shamt; 
  assign shamt = b[4:0]; 
  
  always@(*)begin
    result = 32'd0;
    
    case(alu_ctrl)
      
      `ALU_ADD 		: result = a + b;
      `ALU_SUB 		: result = a - b;
      `ALU_AND 		: result = a & b;
      `ALU_OR  		: result = a | b;
      `ALU_XOR 		: result = a ^ b;
      `ALU_SLL 		: result = a << shamt;
      `ALU_SRL 		: result = a >> shamt;
      `ALU_SRA 		: result = ($signed(a) >>> shamt);
      `ALU_SLT 		: result = ($signed(a) < $signed(b))?32'd1:32'd0;
      `ALU_SLTU		: result = (a < b)?32'd1:32'd0;
      `ALU_PASS_B	: result = b;
      
       default		: result = 32'd0;
      
    endcase
  end

endmodule
