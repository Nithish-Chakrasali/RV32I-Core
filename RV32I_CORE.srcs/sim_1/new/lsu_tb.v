`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.12.2026 12:18:18
// Design Name: 
// Module Name: lsu_tb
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


`include "lsu.v"

module lsu_tb;
  
  reg mem_write;
  reg [1:0] addr_lsb;
  reg [2:0] funct3;
  
  reg [31:0] store_data;
  reg [31:0] mem_rdata;
  
  wire [31:0] mem_wdata;
  wire [3:0] wstrb;
  
  wire [31:0] load_data;
  
  lsu dut(
    .mem_write(mem_write),
    .addr_lsb(addr_lsb),
    .funct3(funct3),
    .store_data(store_data),
    .mem_rdata(mem_rdata),
    .mem_wdata(mem_wdata),
    .wstrb(wstrb),
    .load_data(load_data)
  );
  
  reg [31:0] exp_mem_wdata;
  reg [3:0] exp_wstrb;
  reg [31:0] exp_load_data;
  int test_num =0;
  int pass_count = 0;
  int fail_count = 0;
  
  task check_store;
    
    input test_mem_write;
    input [1:0] test_addr_lsb;
    input [2:0] test_funct3;
    input [31:0]test_store_data;
    
    begin
      mem_write = test_mem_write;
      addr_lsb = test_addr_lsb;
      funct3 = test_funct3;
      store_data = test_store_data;
      
      #1;
      
        exp_mem_wdata = 32'd0;
        exp_wstrb = 4'b0000;

        if(test_mem_write)begin
          case(test_funct3)
            3'b000 : begin
              exp_mem_wdata = (test_store_data << (test_addr_lsb * 8));
              exp_wstrb = 4'b0001 << test_addr_lsb;
            end
            3'b001 : begin
              if(test_addr_lsb[0] == 1'b0)begin
                exp_mem_wdata = test_store_data << (test_addr_lsb[1] * 16);
                exp_wstrb = (test_addr_lsb[1] == 1'b0)?4'b0011:4'b1100;
              end
            end
            3'b010 : begin
              if(test_addr_lsb == 2'b00)begin
                exp_mem_wdata = test_store_data;
                exp_wstrb = 4'b1111;
              end
            end
          endcase
        end
      
      test_num = test_num + 1;
      
      $display("---------------------------------------------------");
      $display("Test num : %0d",test_num);
      $display("Mem_Write: %0d, ADDR_LSB: %b, FUNCT3: %b, STORE_DATA: %h",mem_write,addr_lsb,funct3,store_data);
      $display("Expected Values: [MEM_WDATA]: %h, [WSTRB]: %b",exp_mem_wdata,exp_wstrb);
      $display("Actual Values: [MEM_WDATA]: %h, [WSTRB]: %b",mem_wdata,wstrb);
      $display("---------------------------------------------------");
      
      
      if((exp_mem_wdata === mem_wdata) && (exp_wstrb === wstrb))begin
        $display ("STATUS: PASS");
        pass_count = pass_count+1;
      end
      else begin
        $display ("STATUS: FAIL");
        fail_count = fail_count+1;
      end
    end
  endtask
  
  //reg [31:0] exp_load_data;
  
  task check_load;
    input test_mem_write;
    input [1:0] test_addr_lsb;
    input [2:0] test_funct3;
    input [31:0]test_mem_rdata;
    
    input [31:0] exp_load_data;
    
    begin
      mem_write = test_mem_write;
      addr_lsb = test_addr_lsb;
      funct3 = test_funct3;
      mem_rdata = test_mem_rdata;
      
      #1;
      
      test_num = test_num + 1;
      
      $display("---------------------------------------------------");
      $display("Test num : %0d",test_num);
      $display("Mem_Write: %0d, ADDR_LSB: %b, FUNCT3: %b, RDATA_DATA: %h",mem_write,addr_lsb,funct3,mem_rdata);
      $display("Expected Values: [EXP_LOAD_DATA]: %h",exp_load_data);
      $display("Actual Values: [LOAD_DATA]: %h",load_data);
      $display("---------------------------------------------------");
      
      if(exp_load_data === load_data)begin
        $display ("STATUS: PASS");
        pass_count = pass_count+1;
      end
      else begin
        $display ("STATUS: FAIL");
        fail_count = fail_count+1;
      end
    end
  endtask
 
  
  initial begin
    $display("===================================================");
    $display("STARTING STORE TEST CASE - 1");
    $display("===================================================");
    //STORE BYTE (SB)
    check_store(1'b1,2'b00,3'b000,32'hAABBCCDD);
    check_store(1'b1,2'b01,3'b000,32'hAABBCCDD);
    check_store(1'b1,2'b10,3'b000,32'hAABBCCDD);
    check_store(1'b1,2'b11,3'b000,32'hAABBCCDD);
    
    //STORE HALFWORD (SH)
    check_store(1'b1,2'b00,3'b001,32'hAABBCCDD);
    check_store(1'b1,2'b01,3'b001,32'hAABBCCDD);
    check_store(1'b1,2'b10,3'b001,32'hAABBCCDD);
    check_store(1'b1,2'b11,3'b001,32'hAABBCCDD);
    
    //STORE WORD (SW)
    check_store(1'b1,2'b00,3'b010,32'hAABBCCDD);
    check_store(1'b1,2'b01,3'b010,32'hAABBCCDD);
    check_store(1'b1,2'b10,3'b010,32'hAABBCCDD);
    check_store(1'b1,2'b11,3'b010,32'hAABBCCDD);
    
    $display("===================================================");
    $display("STARTING LOAD TEST CASE - 1");
    $display("===================================================");
    // LB - Load Byte (Signed)
    check_load(1'b0,2'b00,3'b000,32'hAABBCCDD,32'hFFFFFFDD);
    check_load(1'b0, 2'b01, 3'b000, 32'hAABBCCDD, 32'hFFFFFFCC);
    check_load(1'b0, 2'b10, 3'b000, 32'hAABBCCDD, 32'hFFFFFFBB);
    check_load(1'b0, 2'b11, 3'b000, 32'hAABBCCDD, 32'hFFFFFFAA);

    // LH - Load Halfword (Signed)
    check_load(1'b0, 2'b00, 3'b001, 32'hAABBCCDD, 32'hFFFFCCDD);
    check_load(1'b0, 2'b01, 3'b001, 32'hAABBCCDD, 32'h00000000);
    check_load(1'b0, 2'b10, 3'b001, 32'hAABBCCDD, 32'hFFFFAABB);
    check_load(1'b0, 2'b11, 3'b001, 32'hAABBCCDD, 32'h00000000);

    // LW - Load Word
    check_load(1'b0, 2'b00, 3'b010, 32'hAABBCCDD, 32'hAABBCCDD);
    check_load(1'b0, 2'b01, 3'b010, 32'hAABBCCDD, 32'h00000000);
    check_load(1'b0, 2'b10, 3'b010, 32'hAABBCCDD, 32'h00000000);
    check_load(1'b0, 2'b11, 3'b010, 32'hAABBCCDD, 32'h00000000);

    // LBU - Load Byte Unsigned
    check_load(1'b0, 2'b00, 3'b100, 32'hAABBCCDD, 32'h000000DD);
    check_load(1'b0, 2'b01, 3'b100, 32'hAABBCCDD, 32'h000000CC);
    check_load(1'b0, 2'b10, 3'b100, 32'hAABBCCDD, 32'h000000BB);
    check_load(1'b0, 2'b11, 3'b100, 32'hAABBCCDD, 32'h000000AA);

    // LHU - Load Halfword Unsigned
    check_load(1'b0, 2'b00, 3'b101, 32'hAABBCCDD, 32'h0000CCDD);
    check_load(1'b0, 2'b01, 3'b101, 32'hAABBCCDD, 32'h00000000);
    check_load(1'b0, 2'b10, 3'b101, 32'hAABBCCDD, 32'h0000AABB);
	check_load(1'b0, 2'b11, 3'b101, 32'hAABBCCDD, 32'h00000000);
    
    $display("===================================================");
    $display("STARTING STORE TEST CASE - 2");
    $display("===================================================");
    
    // STORE BYTE (SB)
    check_store(1'b1, 2'b00, 3'b000, 32'h7F80A55A);
    check_store(1'b1, 2'b01, 3'b000, 32'h7F80A55A);
    check_store(1'b1, 2'b10, 3'b000, 32'h7F80A55A);
    check_store(1'b1, 2'b11, 3'b000, 32'h7F80A55A);

    // STORE HALFWORD (SH)
    check_store(1'b1, 2'b00, 3'b001, 32'h7F80A55A);
    check_store(1'b1, 2'b01, 3'b001, 32'h7F80A55A);
    check_store(1'b1, 2'b10, 3'b001, 32'h7F80A55A);
    check_store(1'b1, 2'b11, 3'b001, 32'h7F80A55A);

    // STORE WORD (SW)
    check_store(1'b1, 2'b00, 3'b010, 32'h7F80A55A);
    check_store(1'b1, 2'b01, 3'b010, 32'h7F80A55A);
    check_store(1'b1, 2'b10, 3'b010, 32'h7F80A55A);
    check_store(1'b1, 2'b11, 3'b010, 32'h7F80A55A);

    $display("===================================================");
    $display("STARTING LOAD TEST CASE - 2");
    $display("===================================================");

    // LB - Load Byte (Signed)
    check_load(1'b0, 2'b00, 3'b000, 32'h7F80A55A, 32'h0000005A);
    check_load(1'b0, 2'b01, 3'b000, 32'h7F80A55A, 32'hFFFFFFA5);
    check_load(1'b0, 2'b10, 3'b000, 32'h7F80A55A, 32'hFFFFFF80);
    check_load(1'b0, 2'b11, 3'b000, 32'h7F80A55A, 32'h0000007F);

    // LH - Load Halfword (Signed)
    check_load(1'b0, 2'b00, 3'b001, 32'h7F80A55A, 32'hFFFFA55A);
    check_load(1'b0, 2'b01, 3'b001, 32'h7F80A55A, 32'h00000000);
    check_load(1'b0, 2'b10, 3'b001, 32'h7F80A55A, 32'h00007F80);
    check_load(1'b0, 2'b11, 3'b001, 32'h7F80A55A, 32'h00000000);

    // LW - Load Word
    check_load(1'b0, 2'b00, 3'b010, 32'h7F80A55A, 32'h7F80A55A);
    check_load(1'b0, 2'b01, 3'b010, 32'h7F80A55A, 32'h00000000);
    check_load(1'b0, 2'b10, 3'b010, 32'h7F80A55A, 32'h00000000);
    check_load(1'b0, 2'b11, 3'b010, 32'h7F80A55A, 32'h00000000);

    // LBU - Load Byte Unsigned
    check_load(1'b0, 2'b00, 3'b100, 32'h7F80A55A, 32'h0000005A);
    check_load(1'b0, 2'b01, 3'b100, 32'h7F80A55A, 32'h000000A5);
    check_load(1'b0, 2'b10, 3'b100, 32'h7F80A55A, 32'h00000080);
    check_load(1'b0, 2'b11, 3'b100, 32'h7F80A55A, 32'h0000007F);

    // LHU - Load Halfword Unsigned
    check_load(1'b0, 2'b00, 3'b101, 32'h7F80A55A, 32'h0000A55A);
    check_load(1'b0, 2'b01, 3'b101, 32'h7F80A55A, 32'h00000000);
    check_load(1'b0, 2'b10, 3'b101, 32'h7F80A55A, 32'h00007F80);
    check_load(1'b0, 2'b11, 3'b101, 32'h7F80A55A, 32'h00000000);
   
    $display("---------------------------------------------------");
    $display("PASS_COUNT: %0d",pass_count);
    $display("FAIL_COUNT: %0d",fail_count);
    $display("ALL TEST CASES FINISHED");
    $display("---------------------------------------------------");    
    $finish;
  end
endmodule
      
      
  
