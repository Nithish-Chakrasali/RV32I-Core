`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 16.12.2026 10:47:09
// Design Name: 
// Module Name: tb_lw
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

module tb_lw;

    // Parameters
    parameter INIT_FILE = "q2_program.hex";

    // Clock and reset
    reg clk;
    reg rst;

    // Clock generation: 10 ns period
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // DUT instantiation
    rv32i_top #(
        .INIT_FILE(INIT_FILE)
    ) dut (
        .clk(clk),
        .rst(rst)
    );
    
    // Testbench variables
    integer cycles;
    integer pass_count;
    integer fail_count;
    
    
    initial begin

        rst        = 1'b1;
        cycles     = 0;
        pass_count = 0;
        fail_count = 0;
    
        // Hold reset for two clock cycles
        repeat (2) @(posedge clk);
    
        @(negedge clk);
        rst = 1'b0;
    
        $display("");
        $display("================================");
        $display("       LW INSTRUCTION TEST");
        $display("================================");
        
        // Wait until LW instruction completes
        while ((dut.u_core.u_pc.pc != 32'h0000001C) &&
               (cycles < 100)) begin
        
            @(posedge clk);
            #1;
            cycles = cycles + 1;
        
        end
        

    if (dut.u_core.u_pc.pc == 32'h0000001C) begin

        if (dut.u_core.u_regfile.regs[5] == 32'h00000040) begin
    
            $display("TEST PASS: LW x5, 8(x2)");
            $display("Expected x5 = 00000040");
            $display("Actual   x5 = %h",
                     dut.u_core.u_regfile.regs[5]);
    
            pass_count = pass_count + 1;
    
        end
        else begin
    
            $display("TEST FAIL: Incorrect loaded value");
            $display("Expected x5 = 00000040");
            $display("Actual   x5 = %h",
                     dut.u_core.u_regfile.regs[5]);
    
            fail_count = fail_count + 1;
    
        end
    
    end
    else begin
    
        $display("TEST FAIL: Timeout waiting for LW");
        $display("Current PC = %h", dut.u_core.u_pc.pc);
    
        fail_count = fail_count + 1;
    
    end
    $display("--------------------------------");
    $display("TOTAL TESTS : %0d", pass_count + fail_count);
    $display("PASSED      : %0d", pass_count);
    $display("FAILED      : %0d", fail_count);
    $display("--------------------------------");

    $finish;
    end
endmodule

