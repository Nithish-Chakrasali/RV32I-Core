module register_file(
    input wire clk,                             // Global clock
    input wire rst,                             // Active-high synchronous reset

    input wire [4:0] rs1_addr,                  // Source register 1 address
    input wire [4:0] rs2_addr,                  // Source register 2 address

    input wire [4:0]  rd_addr,                  // Destination register address extracted from the instruction
    input wire [31:0] rd_data,                  // Data to be written into the destination register 

    input wire reg_write,                       // Register write enable (1: Write, 0: No write)

    output wire [31:0] rs1_data,                // Data read from source register 1
    output wire [31:0] rs2_data                 // Data read from source register 2
);

reg [31:0] regs [0:31];                         // Register array containing 32 registers, each 32 bits wide
integer i;                                      // looping variable 

// Sequential write operation
// ----------------------------------------------------------
always @(posedge clk) begin
    
    if (rst) begin
        for(i=0;i<32;i=i+1)begin
            regs[i] <= 32'd0;                   // Synchronously reset all registers to zero
        end
    end
    else if(reg_write && (rd_addr != 5'd0)) begin
        // Any write operation targeting x0 must be ignored.
        // Write data into the selected destination register
        regs[rd_addr] <= rd_data;               
    end
end

// Combinational read operation
// ----------------------------------------------------------
// Reading x0 must always return zero.
// Read data from the selected source register

assign rs1_data = (rs1_addr == 5'd0) ? 32'd0 : regs[rs1_addr];
assign rs2_data = (rs2_addr == 5'd0) ? 32'd0 : regs[rs2_addr];

endmodule