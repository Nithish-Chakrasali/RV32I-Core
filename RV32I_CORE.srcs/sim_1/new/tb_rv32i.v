
`timescale 1ns / 1ps

module tb_rv32i;

    //==================================================
    // 1. PARAMETERS
    //==================================================

    parameter INIT_FILE          = "program.hex";
    parameter EXPECTED_REG_FILE  = "expected.hex";
    parameter EXPECTED_MEM_FILE  = "C:/RV32I_CORE/RV32I_CORE.ip_user_files/mem_init_files/expected_dmem.hex";
    

    parameter integer MAX_CYCLES      = 1000;
    parameter integer MEM_START_WORD  = 0;
    parameter integer MEM_CHECK_WORDS = 16;

    //==================================================
    // 2. CLOCK AND RESET
    //==================================================

    reg clk;
    reg rst;

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    //==================================================
    // 3. DUT INSTANTIATION
    //==================================================

    rv32i_top #(
        .INIT_FILE(INIT_FILE)
    ) dut (
        .clk(clk),
        .rst(rst)
    );

    //==================================================
    // 4. EXPECTED RESULTS
    //==================================================

    reg [31:0] expected_regs [0:31];
    reg [31:0] expected_mem [0:MEM_CHECK_WORDS-1];

    //==================================================
    // 5. TESTBENCH VARIABLES
    //==================================================

    integer cycles;
    integer pass_count;
    integer fail_count;
    integer i;

    reg done;
    reg first_sample;

    reg [31:0] previous_pc;
    reg [31:0] current_pc;

    //==================================================
    // 6. VCD GENERATION
    //==================================================

    initial begin
        $dumpfile("rv32i_waveform.vcd");
        $dumpvars(0, tb_rv32i);
    end

    //==================================================
    // 7. MAIN TEST SEQUENCE
    //==================================================

    initial begin

        rst          = 1'b1;
        cycles       = 0;
        pass_count   = 0;
        fail_count   = 0;
        done         = 1'b0;
        first_sample = 1'b1;

        previous_pc = 32'hxxxxxxxx;
        current_pc  = 32'hxxxxxxxx;

        $display("");
        $display("========================================");
        $display("       RV32I SELF-CHECKING TESTBENCH");
        $display("========================================");

        $display("Program file : %s", INIT_FILE);
        $display("Register file: %s", EXPECTED_REG_FILE);
        $display("Memory file  : %s", EXPECTED_MEM_FILE);
        $display("Reading memory file: %s", EXPECTED_MEM_FILE);
        // Load expected values
        $readmemh(EXPECTED_REG_FILE, expected_regs);
        $readmemh(EXPECTED_MEM_FILE, expected_mem);

        //==================================================
        // 8. RESET FOR AT LEAST TWO CLOCK CYCLES
        //==================================================

        repeat (2) @(posedge clk);

        @(negedge clk);
        rst = 1'b0;

        $display("");
        $display("Reset released. Program execution started.");

        //==================================================
        // 9. COMPLETION DETECTION AND TIMEOUT
        //==================================================

        while ((done == 1'b0) && (cycles < MAX_CYCLES)) begin

            @(posedge clk);
            #1;

            cycles = cycles + 1;

            current_pc = dut.u_core.u_pc.pc;

            if (first_sample == 1'b0) begin

                if ((current_pc === previous_pc) &&
                    (^current_pc !== 1'bx)) begin

                    done = 1'b1;

                end

            end

            previous_pc = current_pc;
            first_sample = 1'b0;

        end

        //==================================================
        // 10. TIMEOUT HANDLING
        //==================================================

        if (done == 1'b0) begin

            $display("");
            $display("TIMEOUT: Program did not complete.");
            $display("Cycles executed: %0d", cycles);

            $fatal(1, "RV32I TEST FAILED: TIMEOUT");

        end

        $display("");
        $display("Program completion detected.");
        $display("Final PC       : %08h", current_pc);
        $display("Cycles executed: %0d", cycles);

        //==================================================
        // 11. REGISTER VERIFICATION
        //==================================================

        $display("");
        $display("========== REGISTER CHECK ==========");

        for (i = 0; i < 32; i = i + 1) begin

            if (dut.u_core.u_regfile.regs[i] === expected_regs[i]) begin

                $display(
                    "PASS: x%0d Expected=%08h Actual=%08h",
                    i,
                    expected_regs[i],
                    dut.u_core.u_regfile.regs[i]
                );

                pass_count = pass_count + 1;

            end
            else begin

                $display(
                    "FAIL: x%0d Expected=%08h Actual=%08h",
                    i,
                    expected_regs[i],
                    dut.u_core.u_regfile.regs[i]
                );

                fail_count = fail_count + 1;

            end

        end

        //==================================================
        // 12. DATA MEMORY VERIFICATION
        //==================================================

        $display("");
        $display("========== DATA MEMORY CHECK ==========");

        for (i = 0; i < MEM_CHECK_WORDS; i = i + 1) begin

            if (dut.u_dmem.mem[MEM_START_WORD+i] === expected_mem[i]) begin

                $display(
                    "PASS: MEM[%0d] Expected=%08h Actual=%08h",
                    MEM_START_WORD+i,
                    expected_mem[i],
                    dut.u_dmem.mem[MEM_START_WORD+i]
                );

                pass_count = pass_count + 1;

            end
            else begin

                $display(
                    "FAIL: MEM[%0d] Expected=%08h Actual=%08h",
                    MEM_START_WORD+i,
                    expected_mem[i],
                    dut.u_dmem.mem[MEM_START_WORD+i]
                );

                fail_count = fail_count + 1;

            end

        end

        //==================================================
        // 13. FINAL SUMMARY
        //==================================================

        $display("");
        $display("========================================");
        $display("             FINAL SUMMARY");
        $display("========================================");

        $display("Cycles executed : %0d", cycles);
        $display("Checks passed   : %0d", pass_count);
        $display("Checks failed   : %0d", fail_count);

        $display("----------------------------------------");

        if (fail_count == 0) begin

            $display("OVERALL RESULT: PASS");
            $display("========================================");

            $finish;

        end
        else begin

            $display("OVERALL RESULT: FAIL");
            $display("========================================");

            $fatal(1, "RV32I TEST FAILED: MISMATCHES DETECTED");

        end

    end

endmodule
