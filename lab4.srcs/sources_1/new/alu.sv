`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/19/2025 03:01:22 PM
// Design Name: 
// Module Name: alu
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


 module alu #(parameter OPWIDTH=32)(
    input wire [OPWIDTH-1:0]op1,
    input wire [OPWIDTH-1:0]op2,
    input wire [3:0]control,
    output reg [OPWIDTH-1:0]res,
    output reg error,
    output wire sign,
    output wire zero
    );
    localparam UNKNOWN=4'b0000;
    localparam ADD= 4'b0001;
    localparam SUB=4'b0010;
    localparam XOR=4'b0011;
    localparam OR=4'b0100;
    localparam AND=4'b0101;
    localparam SLL=4'b0110;
    localparam SRL=4'b0111;
    localparam SRA=4'b1000;
    
    assign sign = res[OPWIDTH-1];
    assign zero = (res==0);
    always @* begin
    error = 0;
    res=0;
    case (control)
        ADD: begin
            res=op1+op2;
        end
        SUB: begin
            res=op1-op2;
        end
        XOR: begin
            res=op1 ^op2;
        end
        OR: begin
            res=op1 | op2;
        end
        AND: begin
            res=op1 & op2;
        end
        SLL: begin
            res=op1 << op2;
        end
        SRL: begin
            res=op1>>op2;
        end
        SRA: begin
            res=$signed(op1)>>>op2;
        end
        default: begin
            res = 0;                       // Invalid operation
            error = 1;
        end
    endcase
    end
endmodule

