`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 16.12.2026 10:57:13
// Design Name: 
// Module Name: tb_sw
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

module tb_sw;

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
        $display("       SW INSTRUCTION TEST");
        $display("================================");

        // Wait until SW at PC=0x1C completes
        while ((dut.u_core.u_pc.pc != 32'h00000020) &&
               (cycles < 100)) begin

            @(posedge clk);
            #1;
            cycles = cycles + 1;

        end

        // Check whether SW executed successfully
        if (dut.u_core.u_pc.pc == 32'h00000020) begin

            // SW x5,-4(x2)
            // Effective address = 32 - 4 = 28 = 0x1C
            // Memory word index = 0x1C / 4 = 7

            if (dut.u_dmem.mem[7] == 32'h00000040) begin

                $display("TEST PASS: SW x5, -4(x2)");
                $display("Expected DMEM[7] = 00000040");
                $display("Actual   DMEM[7] = %h",
                         dut.u_dmem.mem[7]);

                pass_count = pass_count + 1;

            end
            else begin

                $display("TEST FAIL: Incorrect stored value");
                $display("Expected DMEM[7] = 00000040");
                $display("Actual   DMEM[7] = %h",
                         dut.u_dmem.mem[7]);

                fail_count = fail_count + 1;

            end

        end
        else begin

            $display("TEST FAIL: Timeout waiting for SW");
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

