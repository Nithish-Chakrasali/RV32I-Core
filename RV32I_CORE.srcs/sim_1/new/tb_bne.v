`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 16.12.2026 11:00:20
// Design Name: 
// Module Name: tb_bne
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

module tb_bne;

    parameter INIT_FILE = "q2_program.hex";

    // Clock and reset
    reg clk;
    reg rst;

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
        $display("       BNE INSTRUCTION TEST");
        $display("================================");

        // Wait until BNE at PC=0x24 completes
        // Expected branch target = 0x34

        while ((dut.u_core.u_pc.pc != 32'h00000034) &&
               (cycles < 100)) begin

            @(posedge clk);
            #1;
            cycles = cycles + 1;

        end

        // Check branch result
        if (dut.u_core.u_pc.pc == 32'h00000034) begin

            // Check source registers
            if ((dut.u_core.u_regfile.regs[1] == 32'h00000010) &&
                (dut.u_core.u_regfile.regs[2] == 32'h00000020)) begin

                $display("TEST PASS: BNE x1, x2, 16");
                $display("x1             = %h",
                         dut.u_core.u_regfile.regs[1]);
                $display("x2             = %h",
                         dut.u_core.u_regfile.regs[2]);
                $display("Branch target  = %h",
                         dut.u_core.u_pc.pc);

                pass_count = pass_count + 1;

            end
            else begin

                $display("TEST FAIL: Incorrect source register values");

                fail_count = fail_count + 1;

            end

        end
        else begin

            $display("TEST FAIL: Branch was not taken");
            $display("Expected PC = 00000034");
            $display("Actual PC   = %h",
                     dut.u_core.u_pc.pc);

            fail_count = fail_count + 1;

        end

        // Final summary
        $display("--------------------------------");
        $display("TOTAL TESTS : %0d", pass_count + fail_count);
        $display("PASSED      : %0d", pass_count);
        $display("FAILED      : %0d", fail_count);
        $display("--------------------------------");

        $finish;

    end

endmodule
