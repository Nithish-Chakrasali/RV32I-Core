`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05.12.2026 17:46:22
// Design Name: 
// Module Name: arith_core_tb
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




module arith_core_tb;

    reg clk;
    reg rst;

    // DUT
    arith_core dut(
        .clk(clk),
        .rst(rst)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Register checking task
    task check_reg;
        input integer reg_num;
        input [31:0] expected;

        begin
            if (dut.register_file_inst.regs[reg_num] === expected)
                $display("PASS: x%0d = %h", reg_num, expected);
            else
                $display("FAIL: x%0d Expected = %h, Actual = %h",
                    reg_num, expected,
                    dut.register_file_inst.regs[reg_num]);
        end
    endtask

    initial begin

        clk = 0;
        rst = 1;

        // Apply reset
        #20;
        rst = 0;

        // Wait for all 14 instructions to execute
        repeat(14) @(posedge clk);
        #1;

        $display("--------------------------------");
        $display(" ARITHMETIC CORE TEST RESULTS");
        $display("--------------------------------");

        check_reg(1,  32'd15);
        check_reg(2,  32'hFFFFFFFD);
        check_reg(3,  32'd12);
        check_reg(4,  32'd18);
        check_reg(5,  32'd13);
        check_reg(6,  32'hFFFFFFFF);
        check_reg(7,  32'hFFFFFFF2);
        check_reg(8,  32'd1);
        check_reg(9,  32'd0);
        check_reg(10, 32'd240);
        check_reg(11, 32'h0FFFFFFF);
        check_reg(12, 32'hFFFFFFFF);
        check_reg(13, 32'd7);
        check_reg(0,  32'd0);

        $display("--------------------------------");
        $display(" TEST COMPLETED");
        $display("--------------------------------");

        $finish;
    end

endmodule

