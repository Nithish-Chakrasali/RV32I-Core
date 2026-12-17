`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 16.12.2026 11:01:42
// Design Name: 
// Module Name: tb_jalr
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

module tb_jalr;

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
        $display("      JALR INSTRUCTION TEST");
        $display("================================");

        // Wait until JALR at PC=0x34 completes
        // Expected target = 0x40

        while ((dut.u_core.u_pc.pc != 32'h00000040) &&
               (cycles < 100)) begin

            @(posedge clk);
            #1;
            cycles = cycles + 1;

        end

        // Check JALR result
        if (dut.u_core.u_pc.pc == 32'h00000040) begin

            // Check link address in x1
            if ((dut.u_core.u_regfile.regs[1] == 32'h00000038) &&
                (dut.u_core.u_regfile.regs[5] == 32'h00000040)) begin

                $display("TEST PASS: JALR x1, 0(x5)");
                $display("x5 (base)       = %h",
                         dut.u_core.u_regfile.regs[5]);
                $display("Expected x1     = 00000038");
                $display("Actual x1       = %h",
                         dut.u_core.u_regfile.regs[1]);
                $display("JALR target PC  = %h",
                         dut.u_core.u_pc.pc);

                pass_count = pass_count + 1;

            end
            else begin

                $display("TEST FAIL: Incorrect JALR result");
                $display("Expected x1 = 00000038");
                $display("Actual x1   = %h",
                         dut.u_core.u_regfile.regs[1]);

                fail_count = fail_count + 1;

            end

        end
        else begin

            $display("TEST FAIL: JALR target not reached");
            $display("Expected PC = 00000040");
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
