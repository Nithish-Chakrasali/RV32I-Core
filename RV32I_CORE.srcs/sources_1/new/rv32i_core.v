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


module rv32i_core(
    input wire clk,
    input wire rst,
    
    input wire [31:0] instr,
    output wire [31:0] pc,
    
    // Data memory interface
    input  wire [31:0] dmem_rdata,
    
    output wire        dmem_read,
    output wire [31:0] dmem_addr,
    output wire [31:0] dmem_wdata,
    output wire [3:0]  dmem_wstrb,
    output wire dmem_write

);

    // Program Counter
    wire [31:0] pc_next;
    
    // Next PC logic
    wire [31:0] rs1_data;
    wire [31:0] rs2_data;
    wire [31:0] imm_ext;
    wire       jump;
    wire       jalr;
    wire [31:0] pc_plus4;
    wire branch_taken;
    
    // Control Unit outputs
    wire       reg_write;
    wire [2:0] imm_src;
    wire       alu_src_a;
    wire       alu_src_b;
    wire       mem_write;
    wire       mem_read;
    wire [1:0] result_src;
    wire       branch;

    wire [3:0] alu_op;
    wire [31:0] rd_data;
    
    pc_reg u_pc(
        .clk(clk),
        .rst(rst),
        .pc_next(pc_next),
        .pc(pc)
        );
 
    next_pc next_pc_inst(
        .pc(pc),
        .rs1_data(rs1_data),
        .imm(imm_ext),
        .jalr(jalr),
        .jump(jump),
        .branch_taken(branch_taken),
        .pc_plus4(pc_plus4),
        .pc_next(pc_next)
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
        

    
    register_file u_regfile(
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
        
    branch_unit branch_unit_inst(
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .funct3(funct3),
        .branch(branch),
        .branch_taken(branch_taken)
    );
    
 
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
    
    // ALU operand A selection
    wire [31:0] alu_operand_a;
    
    mux2 #(
        .WIDTH(32)
    ) alu_src_a_mux(
        .a(rs1_data),
        .b(pc),
        .sel(alu_src_a),
        .y(alu_operand_a)
    );
    
    wire [31:0] alu_result;
    
    alu alu_inst(
        .a(alu_operand_a),
        .b(alu_operand_b),
        .alu_ctrl(alu_ctrl),
        .result(alu_result)
    );
    
    // LSU connections
    wire [31:0] load_data;
    
    assign dmem_addr = alu_result;
    assign dmem_read = mem_read;
    
    lsu lsu_inst(
        .mem_write(mem_write),
        .addr_lsb(alu_result[1:0]),
        .funct3(funct3),
        .store_data(rs2_data),
        .mem_rdata(dmem_rdata),
        .mem_wdata(dmem_wdata),
        .wstrb(dmem_wstrb),
        .load_data(load_data)
    );
    
    // Writeback
        mux4 #(.WIDTH(32)) writeback_mux(
        .a(alu_result),
        .b(load_data),
        .c(pc_plus4),
        .d(32'd0),
        .sel(result_src),
        .y(rd_data)
    );
    
    assign dmem_write = mem_write;
endmodule
