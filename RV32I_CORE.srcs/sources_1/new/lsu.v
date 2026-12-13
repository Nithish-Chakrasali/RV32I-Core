`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.12.2026 12:17:27
// Design Name: 
// Module Name: lsu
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


module lsu(

  input wire mem_write,
  input wire [1:0] addr_lsb,
  input wire [2:0] funct3,
  
  input wire [31:0] store_data, // Store side input
  input wire [31:0] mem_rdata,  // Load side input
  
  //Store side outputs
  output reg [31:0] mem_wdata,
  output reg [3:0] wstrb,
  
  //Load side outputs
  output reg [31:0] load_data
);
  
  always@(*)begin
    
    mem_wdata = 32'd0;
    wstrb = 4'b0000;
    load_data = 32'd0;
    
    if(mem_write)begin
      case(funct3)
        3'b000 : begin
          mem_wdata = (store_data << (addr_lsb * 8));
          wstrb = 4'b0001 << addr_lsb;
        end
        3'b001 : begin
          if(addr_lsb[0] == 1'b0)begin
            mem_wdata = store_data << (addr_lsb[1] * 16);
            wstrb = (addr_lsb[1] == 1'b0)?4'b0011:4'b1100;
          end
        end
        3'b010 : begin
          if(addr_lsb == 2'b00)begin
            mem_wdata = store_data;
            wstrb = 4'b1111;
          end
        end
      endcase
    end
    else begin
      
      case(funct3)
        3'b000 : begin
          case(addr_lsb)
            2'b00: load_data = {{24{mem_rdata[7]}},  mem_rdata[7:0]};
            2'b01: load_data = {{24{mem_rdata[15]}}, mem_rdata[15:8]};
            2'b10: load_data = {{24{mem_rdata[23]}}, mem_rdata[23:16]};
            2'b11: load_data = {{24{mem_rdata[31]}}, mem_rdata[31:24]};
      	  endcase
        end
        3'b001: begin
          if (addr_lsb[0] == 1'b0) begin
            if (addr_lsb[1] == 1'b0)
              load_data = {{16{mem_rdata[15]}},  mem_rdata[15:0]};
            else
              load_data = {{16{mem_rdata[31]}},  mem_rdata[31:16]};
          end
        end
        3'b010: begin
          if (addr_lsb == 2'b00) begin
            load_data = mem_rdata;
          end
        end
        3'b100: begin
          case(addr_lsb)
            2'b00: load_data = {{24{1'b0}}, mem_rdata[7:0]};
            2'b01: load_data = {{24{1'b0}}, mem_rdata[15:8]};
            2'b10: load_data = {{24{1'b0}}, mem_rdata[23:16]};
            2'b11: load_data = {{24{1'b0}}, mem_rdata[31:24]};
      	  endcase
        end
        3'b101: begin
          if (addr_lsb[0] == 1'b0) begin
            if (addr_lsb[1] == 1'b0)
              load_data = {{16{1'b0}},  mem_rdata[15:0]};
            else
              load_data = {{16{1'b0}},  mem_rdata[31:16]};
          end
        end
      endcase     
    end
  end
endmodule

 
  
  
  
