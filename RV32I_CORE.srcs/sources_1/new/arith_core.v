`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05.12.2026 17:22:53
// Design Name: 
// Module Name: arith_core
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


module arith_core(
    input wire clk,
    input wire rst
);

    // Program Counter
    wire [31:0] pc;
    wire [31:0] pc_next;
    
    pc_reg pc_reg_inst(
        .clk(clk),
        .rst(rst),
        .pc_next(pc_next),
        .pc(pc)
        );

    // PC + 4
    wire [31:0] pc_plus4;
    
    adder pc_adder(
        .a(pc),
        .b(32'd4),
        .sum(pc_plus4)
        );
    
    assign pc_next = pc_plus4;

    // Instruction Memory
    wire [31:0] instr;
    
    imem #(
           .INIT_FILE("arith.hex")
          ) imem_inst(
            .addr(pc),
            .instr(instr)
          );
          
    // Instruction fields
    wire [6:0] opcode;
    wire [4:0] rd;
    wire [2:0] funct3;
    wire [4:0] rs1;
    wire [4:0] rs2;
    wire [6:0] funct7;
    
    // Instruction field extraction
    assign opcode = instr[6:0];
    assign rd     = instr[11:7];
    assign funct3 = instr[14:12];
    assign rs1    = instr[19:15];
    assign rs2    = instr[24:20];
    assign funct7 = instr[31:25];
          
    // Control Unit outputs
    wire       reg_write;
    wire [2:0] imm_src;
    wire       alu_src_a;
    wire       alu_src_b;
    wire       mem_write;
    wire       mem_read;
    wire [1:0] result_src;
    wire       branch;
    wire       jump;
    wire       jalr;
    wire [3:0] alu_op;
    
    control_unit control_unit_inst(
            .opcode(opcode),
            .reg_write(reg_write),
            .imm_src(imm_src),
            .alu_src_a(alu_src_a),
            .alu_src_b(alu_src_b),
            .mem_write(mem_write),
            .mem_read(mem_read),
            .result_src(result_src),
            .branch(branch),
            .jump(jump),
            .jalr(jalr),
            .alu_op(alu_op)
        );
        
     // Register File connections
    wire [31:0] rs1_data;
    wire [31:0] rs2_data;
    wire [31:0] rd_data;
    
    register_file register_file_inst(
            .clk(clk),
            .rst(rst),
            .rs1_addr(rs1),
            .rs2_addr(rs2),
            .rd_addr(rd),
            .rd_data(rd_data),
            .reg_write(reg_write),
            .rs1_data(rs1_data),
            .rs2_data(rs2_data)
        );
        
     // Immediate Generator
    wire [31:0] imm_ext;
    
    imm_gen imm_gen_inst(
        .instr(instr),
        .imm_src(imm_src),
        .imm_out(imm_ext)
    );
    
    // ALU operand B selection
    wire [31:0] alu_operand_b;
    
    mux2 #(
        .WIDTH(32)
    ) alu_src_b_mux(
        .a(rs2_data),
        .b(imm_ext),
        .sel(alu_src_b),
        .y(alu_operand_b)
    );
    
    // ALU Decoder
    wire [3:0] alu_ctrl;
    
    alu_decoder alu_decoder_inst(
        .alu_op(alu_op),
        .func3(funct3),
        .funct7_5(funct7[5]),
        .opcode_5(instr[5]),
        .alu_ctrl(alu_ctrl)
    );
    
    wire [31:0] alu_result;
    
    alu alu_inst(
        .a(rs1_data),
        .b(alu_operand_b),
        .alu_ctrl(alu_ctrl),
        .result(alu_result)
    );
    
    // Writeback
    assign rd_data = alu_result;

endmodule
