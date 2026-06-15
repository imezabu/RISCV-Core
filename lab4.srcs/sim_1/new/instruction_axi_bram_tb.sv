`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/30/2025 02:43:48 PM
// Design Name: 
// Module Name: instruction_axi_bram_tb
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


module instruction_axi_bram_tb(

    );
    reg clk, rst, valid;
    reg [31:0] instruction;
    wire ready, error;

    // Instantiate your control unit
    control_unit dut(
        .clk(clk),
        .rst(rst),
        .valid(valid),
        .instruction(instruction),
        .ready(ready),
        .error(error)
    );
    
    //AR CHANNEL
    reg arvalid;
    wire arready;
    reg [19:0] araddr;
    //R CHANNEL
    wire rvalid;
    reg rready;
    wire [31:0] rdata;
    
    axi_bram_controller bram(
    .s_axi_aclk(clk),
    .s_axi_aresetn(~rst),
    //AR Channel
    .s_axi_araddr(araddr),
    .s_axi_arprot(3'b000), //not necessary at the moment
    .s_axi_arready(arready),
    .s_axi_arvalid(arvalid),
    //R Channel
    .s_axi_rdata(rdata),
    .s_axi_rready(rready),
    .s_axi_rresp(), //not necessary at the moment
    .s_axi_rvalid(rvalid),
    //WRITING NOT IMPLEMENTED SINCE WE ONLY ARE READING FROM INSTRUCTION MEMORY ATM
    //AW Channel
    .s_axi_awaddr(20'd0),
    .s_axi_awprot(3'b000),
    .s_axi_awready(),
    .s_axi_awvalid(1'b0),
    //W Channel
    .s_axi_wdata(32'd0),
    .s_axi_wready(),
    .s_axi_wstrb(4'b0000),
    .s_axi_wvalid(1'b0),
    //B CHANNEL
    .s_axi_bready(1'b0),
    .s_axi_bresp(),
    .s_axi_bvalid()
    );
    
    initial clk=0;
    always #5 clk=~clk;
    initial begin
        clk = 0; rst = 1; valid = 0; arvalid=0; araddr=0; rready=0;instruction = 0;
        repeat(2) @(posedge clk);
        rst = 0;
        repeat(2) @(posedge clk);
    end
endmodule
