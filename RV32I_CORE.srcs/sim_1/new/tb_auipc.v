`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 16.12.2026 10:58:50
// Design Name: 
// Module Name: tb_auipc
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

module tb_auipc;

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
        $display("      AUIPC INSTRUCTION TEST");
        $display("================================");

        // Wait until AUIPC at PC=0x20 completes
        while ((dut.u_core.u_pc.pc != 32'h00000024) &&
               (cycles < 100)) begin

            @(posedge clk);
            #1;
            cycles = cycles + 1;

        end

        // Check AUIPC result
        if (dut.u_core.u_pc.pc == 32'h00000024) begin

            if (dut.u_core.u_regfile.regs[3] == 32'h10000020) begin

                $display("TEST PASS: AUIPC x3, 0x10000");
                $display("Instruction PC = 00000020");
                $display("Expected x3     = 10000020");
                $display("Actual x3       = %h",
                         dut.u_core.u_regfile.regs[3]);

                pass_count = pass_count + 1;

            end
            else begin

                $display("TEST FAIL: Incorrect AUIPC result");
                $display("Expected x3 = 10000020");
                $display("Actual x3   = %h",
                         dut.u_core.u_regfile.regs[3]);

                fail_count = fail_count + 1;

            end

        end
        else begin

            $display("TEST FAIL: Timeout waiting for AUIPC");
            $display("Current PC = %h", dut.u_core.u_pc.pc);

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
