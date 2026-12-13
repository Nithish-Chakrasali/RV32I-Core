`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05.12.2026 12:09:40
// Design Name: 
// Module Name: alu_tb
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
`include "alu.v"

module alu_tb;
  
  reg [31:0] a;
  reg [31:0] b;
  reg [3:0] alu_ctrl;
  wire [31:0] result;
  
  
  alu dut(.a(a),.b(b),.alu_ctrl(alu_ctrl),.result(result));
  
  reg [31:0] exp_res;
  int test_num = 0;
  int pass_count = 0;
  int fail_count = 0;
  
  task check_alu;
    
    input [31:0] test_a;
    input [31:0] test_b;
    input [3:0]  alu_ctrl_test;
    
    begin
      a = test_a;
      b = test_b;
      alu_ctrl = alu_ctrl_test;
      
      #1; // Wait for the value to settle
      
      case(alu_ctrl_test)
        `ALU_ADD 		: exp_res = test_a + test_b;
        `ALU_SUB 		: exp_res = test_a - test_b;
        `ALU_AND 		: exp_res = test_a & test_b;
        `ALU_OR  		: exp_res = test_a | test_b;
        `ALU_XOR 		: exp_res = test_a ^ test_b;
        `ALU_SLL 		: exp_res = test_a << test_b[4:0];
        `ALU_SRL 		: exp_res = test_a >> test_b[4:0];
        `ALU_SRA 		: exp_res = ($signed(test_a) >>> test_b[4:0]);
        `ALU_SLT 		: exp_res = ($signed(test_a) < $signed(test_b))?32'd1:32'd0;
        `ALU_SLTU		: exp_res = (test_a < test_b)?32'd1:32'd0;
        `ALU_PASS_B		: exp_res = test_b;

         default		: exp_res = 32'd0;
      endcase
      
      test_num = test_num + 1;
      
      $display("------------------------------------------");
      $display("TEST NUM: %0d",test_num);
      $display("A: %0h, B: %0h, ALU_CTRL: %b",a,b,alu_ctrl);
      $display("EXP RESULT: %0h",exp_res);
      $display("ACTUAL RESULT: %0h",result);
      
      if(exp_res === result)begin
        $display("STATUS: PASS");
        pass_count++;
      end
      else begin
        $display("STATUS: FAIL");
        fail_count++;
      end
    end
  endtask
  
  initial begin
    check_alu(32'd2,32'd3,4'd0); //ADD
    check_alu(32'd3,32'd2,4'd1); //SUB
    check_alu(32'd1,32'd0,4'd2); //AND
    check_alu(32'd3,32'd3,4'd3); //OR
    check_alu(32'hA,32'hB,4'd4); //XOR
    check_alu(32'd23,32'd2,4'd5);//SLL
    check_alu(32'd23,32'd2,4'd6);//SRL
    check_alu(32'h8000_0000,32'd1,4'd7);//SRA
    check_alu(-32'd3,32'd2,4'd8);//SLT
    check_alu(-32'd3,32'd2,4'd9);//SLTU
    check_alu(32'd3,32'd2,4'hA); //PASS_B
    
    
    $display("------------------------------------------");
    $display("PASS COUNT : %0d",pass_count);
    $display("FAIL COUNT : %0d",fail_count);
    
    $display("ALL TEST FINISHED");
    $display("------------------------------------------");
    $finish;
  end
endmodule
  
    
      
        
      
      
      
  
  
