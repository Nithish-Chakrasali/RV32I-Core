`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.12.2026 12:15:40
// Design Name: 
// Module Name: next_pc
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

module next_pc(

    input wire [31:0] pc,
    input wire [31:0] rs1_data,
    input wire [31:0] imm,

    input wire jalr,
    input wire jump,
    input wire branch_taken,

    output wire [31:0] pc_plus4,
    output wire [31:0] pc_next
);

    wire [31:0] branch_target;
    wire [31:0] jalr_target_raw;
    wire [31:0] jalr_target;

    reg [1:0] pc_sel;
  
	// Adder 1: PC + 4
    adder adder_inst0(
      .a(pc),
      .b(32'd4),
      .sum(pc_plus4)
    );

    // Adder 2: PC + immediate
    adder adder_inst1(
      .a(pc),
      .b(imm),
      .sum(branch_target)
    );

    // Adder 3: RS1 + immediate
    adder adder_inst2(
      .a(rs1_data),
      .b(imm),
      .sum(jalr_target_raw)
    );

    // Force bit 0 to zero for JALR
    assign jalr_target = {jalr_target_raw[31:1], 1'b0};

    mux4 #(.WIDTH(32)) mux_inst(
                                  .a(pc_plus4),
                                  .b(branch_target),
                                  .c(jalr_target),
                                  .d(pc_plus4),
                                  .sel(pc_sel),
                                  .y(pc_next)
                                );   
    always @(*) begin
        if (jalr)
            pc_sel = 2'b10;
        else if (jump)
            pc_sel = 2'b01;
        else if (branch_taken)
            pc_sel = 2'b01;
        else
            pc_sel = 2'b00;
    end
endmodule