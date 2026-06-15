`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/09/2025 07:18:49 PM
// Design Name: 
// Module Name: control_unit_tb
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
module control_unit_tb(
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

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk; // 10ns period


    // Main stimulus
    initial begin
        // Initialize
        clk = 0; rst = 1; valid = 0; instruction = 0;
        repeat(2) @(posedge clk);
        rst = 0;
        repeat(2) @(posedge clk);

        // Initialize r1 = 10
        

        // TESTING 0x0 reg
        $display("=== TEST 1: addi x0, x0, 100 ===");
        valid = 1;
        instruction = {12'd100, 5'd0, 3'h0,5'd0, 7'b0010011}; 
        repeat(2) @(posedge clk);
        valid = 0;

        // Wait for operation to finish
        wait(ready == 1);
        repeat(1) @(posedge clk);

 
        $display("=== TEST 2: ori x0, x0, -1 ===");
        valid = 1;
        instruction = {{12{1'b1}}, 5'd0, 3'h6,5'd0, 7'b0010011}; 
        repeat(3) @(posedge clk);
        valid = 0;

        wait(ready == 1);
        repeat(1) @(posedge clk);
        
        // TESTING LUI
        $display("=== TEST 3: lui t0, 0xfa0af ===");
        valid = 1;
        instruction = {20'hfa0af,5'd5,7'b0110111}; 
        repeat(3) @(posedge clk);
        valid = 0;
        
        wait(ready == 1);
        repeat(1) @(posedge clk);
        $display("=== TEST 4: lui t1, 0x15f51 ===");
        valid = 1;
        instruction = {20'h15f51,5'd6,7'b0110111}; 
        repeat(3) @(posedge clk);
        valid = 0;

        wait(ready == 1);
        repeat(1) @(posedge clk);
        
        // TESTING I-Types
        $display("=== TEST 5: addi t2, t0, 0x123 ===");
        valid = 1;
        instruction = {12'h123, 5'd5, 3'h0,5'd7, 7'b0010011}; 
        repeat(3) @(posedge clk);
        valid = 0;
        wait(ready == 1);
        repeat(1) @(posedge clk);
        $display("=== TEST 6: addi t2, t1, 0x800 ===");
        valid = 1;
        instruction = {12'h800, 5'd6, 3'h0,5'd7, 7'b0010011}; 
        repeat(3) @(posedge clk);
        valid = 0;
        wait(ready == 1);
        repeat(1) @(posedge clk);
        $display("=== TEST 7: xori t2, t0, -1 ===");
        valid = 1;
        instruction = {{12{1'b1}}, 5'd5, 3'h4,5'd7, 7'b0010011}; 
        repeat(3) @(posedge clk);
        valid = 0;
        wait(ready == 1);
        repeat(1) @(posedge clk);
        $display("=== TEST 8: andi t2, t1, -1 ===");
        valid = 1;
        instruction = {{12{1'b1}}, 5'd6, 3'h7,5'd7, 7'b0010011}; 
        repeat(3) @(posedge clk);
        valid = 0;
        wait(ready == 1);
        repeat(1) @(posedge clk);
        $display("=== TEST 8: ori t2, t0, 0xaaa ===");
        valid = 1;
        instruction = {12'haaa, 5'd5, 3'h6,5'd7, 7'b0010011}; 
        repeat(2) @(posedge clk);
        valid = 0;
        wait(ready == 1);
        
        //TESTING R-TYPE
        
        //loading into t1 and t2
        valid = 1;
        instruction = {12'ha0f, 5'd5, 3'h0,5'd5, 7'b0010011}; 
        repeat(2) @(posedge clk);
        valid = 0;
        wait(ready == 1);
        valid = 1;
        instruction = {12'h5f1, 5'd6, 3'h0,5'd6, 7'b0010011}; 
        repeat(2) @(posedge clk);
        valid = 0;
        wait(ready == 1);
        
        
        //add t2,t0,t1
        $display("=== TEST 9: add t2, t0, t1 ===");
        valid = 1;
        instruction = {7'h0,5'd6,5'd5,3'h0,5'd7,7'b0110011}; 
        repeat(2) @(posedge clk);
        valid = 0;
        wait(ready == 1);
        //sub t2,t0,t1
        $display("=== TEST 10: sub t2, t0, t1 ===");
        valid = 1;
        instruction = {7'h20,5'd6,5'd5,3'h0,5'd7,7'b0110011}; 
        repeat(2) @(posedge clk);
        valid = 0;
        wait(ready == 1);
        //xor t2,t0,t1
        $display("=== TEST 11: xor t2, t0, t1 ===");
        valid = 1;
        instruction = {7'h0,5'd6,5'd5,3'h4,5'd7,7'b0110011}; 
        repeat(2) @(posedge clk);
        valid = 0;
        wait(ready == 1);
        //or t2,t0,t1
        $display("=== TEST 12: or t2, t0, t1 ===");
        valid = 1;
        instruction = {7'h0,5'd6,5'd5,3'h6,5'd7,7'b0110011}; 
        repeat(2) @(posedge clk);
        valid = 0;
        wait(ready == 1);
        //and t2,t0,t1
        $display("=== TEST 13: and t2, t0, t1 ===");
        valid = 1;
        instruction = {7'h0,5'd6,5'd5,3'h7,5'd7,7'b0110011}; 
        repeat(2) @(posedge clk);
        valid = 0;
        wait(ready == 1);
        //load register t1 with 5
        valid = 1;
        instruction = {12'd5, 5'd0, 3'h0,5'd6, 7'b0010011}; 
        repeat(2) @(posedge clk);
        valid = 0;
        wait(ready == 1); 
        //sll t2, t0, t1
        $display("=== TEST 14: sll t2, t0, t1 ===");
        valid = 1;
        instruction = {7'h0,5'd6,5'd5,3'h1,5'd7,7'b0110011}; 
        repeat(2) @(posedge clk);
        valid = 0;
        wait(ready == 1);
        //srl t2, t0, t1
        $display("=== TEST 14: sll t2, t0, t1 ===");
        valid = 1;
        instruction = {7'h0,5'd6,5'd5,3'h5,5'd7,7'b0110011}; 
        repeat(2) @(posedge clk);
        valid = 0;
        wait(ready == 1);
        
        repeat(1) @(posedge clk);
        $display("=== Simulation complete ===");
        $stop;
        $finish;
    end

endmodule