
module imem #(
    parameter DEPTH = 1024,
    parameter ADDR_BITS = 10,
    parameter INIT_FILE = "program.hex"
)(
    input wire [31:0] addr,
    output wire [31:0] instr
);


reg [31:0] mem [0:DEPTH-1];
integer i;


initial begin
    for (i = 0; i < DEPTH ; i = i + 1 ) begin
        mem[i] = 32'h0000_0013;
    end
    $readmemh(INIT_FILE, mem);
end

wire [ADDR_BITS-1:0] word_index;
assign word_index = addr[ADDR_BITS+1:2];
assign instr = mem[word_index];

endmodule
