`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/08/2025 06:46:55 PM
// Design Name: 
// Module Name: register_file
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


module register_file #(
parameter REGISTER_COUNT=32,
parameter REGISTER_WIDTH=32,
localparam SEL_WIDTH=$clog2(REGISTER_COUNT)
)(
    input wire [SEL_WIDTH-1:0] rs_sel,
    input wire [SEL_WIDTH-1:0] rt_sel,
    input wire [SEL_WIDTH-1:0] rd_sel,
    input wire [REGISTER_WIDTH-1:0] d_in,
    input wire we,
    input wire clk,
    output wire [REGISTER_WIDTH-1:0] rs,
    output wire [REGISTER_WIDTH-1:0] rt
    );
    reg [REGISTER_WIDTH-1:0] regs[0:REGISTER_COUNT-1]= '{default: '0};
    assign rs = regs[rs_sel];
    assign rt= regs[rt_sel];
    
    always @(posedge clk) begin
        if(we && rd_sel !=0)
            regs[rd_sel]<=d_in;
        else;
    end
endmodule