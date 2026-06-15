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
module control_unit(
    input  wire clk,
    input  wire rst,
    // AR CHANNEL
    output reg arvalid,
    input wire arready,
    output reg[19:0] araddr,
    //R CHANNEL
    input wire rvalid,
    output reg rready,
    input wire[31:0] rdata,
    //AW CHANNEL
    output reg awvalid,
    input wire awready,
    output reg[19:0] awaddr,
    //W CHANNEL
    output reg wvalid,
    input wire wready,
    output reg[31:0] wdata,
    output reg[3:0] wstrb,
    //R CHANNEL
    input wire bvalid,
    output reg bready,
    //B CHANNEL
    output reg error
);
//ALU OPERATIONS
localparam UNKNOWN=4'b0000;
localparam ADD= 4'b0001;
localparam SUB=4'b0010;
localparam XOR=4'b0011;
localparam OR=4'b0100;
localparam AND=4'b0101;
localparam SLL=4'b0110;
localparam SRL=4'b0111;
localparam SRA=4'b1000;

//OPCODES-INSTRUCTION TYPES
localparam EBREAK = 7'b1110011;
localparam LUI = 7'b0110111;
localparam ITYPE = 7'b0010011;
localparam RTYPE = 7'b0110011;
localparam ILTYPE = 7'b0000011;
localparam STYPE = 7'b0100011;
localparam BTYPE = 7'b1100011;

//STATES OF EXECUTION
localparam HALT= 1;
localparam IDLE =0;
localparam FETCH = 2; 
localparam DECODE =3;
localparam EXECUTE =4;
localparam WRITEBACK = 5;
localparam RESTART = 6;
localparam MEM_FETCH = 7;
localparam MEM_FETCH_WB=8;
localparam MEM_WRITE=9;
localparam MEM_ACK=10;
localparam BRANCH = 11;


reg[31:0] curr_instruction;
reg[31:0] curr_IIMM;
reg[31:0] curr_UIMM;
reg[31:0] curr_SIMM;
reg[31:0] curr_BIMM;
reg[6:0] curr_opcode;
reg[2:0] func3;
reg[6:0] func7;
reg[4:0] state; // 0 means ready, 1 means sending to ALU, 2 means writing to register
reg[19:0] pc;


reg we;
reg[31:0] d_in;
reg[4:0] rd_sel;
reg[4:0] rs_sel; //change bit width
reg[4:0] rt_sel;
wire[31:0] rs;
wire[31:0] rt;
register_file cpu_rf(
    .clk(clk),
    .we(we),
    .d_in(d_in),
    .rd_sel(rd_sel),
    .rs_sel(rs_sel),
    .rt_sel(rt_sel),
    .rs(rs),
    .rt(rt)
);

reg[31:0] alu_op1;
reg[31:0] alu_op2;
reg[3:0] alu_control;
wire[31:0] alu_res;
wire alu_error;
wire alu_sign;
wire alu_zero;
alu cpu_alu(
    .op1(alu_op1),
    .op2(alu_op2),
    .control(alu_control),
    .res(alu_res),
    .error(alu_error),
    .zero(alu_zero),
    .sign(alu_sign)
);

always @(posedge clk) begin
    if (rst) begin
        state <= 0;
        we <= 0;
        error <= 0;
        pc<=0;
        
    end 
    else if (state==IDLE && !rst) begin //IDLE, LOAD PC
       araddr<=pc;
        rready<=0; 
        arvalid<=0;
        awvalid<=0;
        bready<=0;
        state<=FETCH;
    end
    else if(state==FETCH) begin //AR HANDSHAKE STAGE
        arvalid<=1;
        if(arready && arvalid) begin //assert ARVALID for one cycle and wait until handshake
            error<=0;
            arvalid<=0;
            rready<=1;
            state<=DECODE;
            
        end
    end
    else if (state == DECODE) begin //READ HANDSHAKE STAGE
        if(rvalid==1&&rready==1) begin //confirm R handshake and begin decoding
            
            curr_instruction <= rdata;
            curr_opcode<= rdata[6:0];
            func3<=rdata[14:12];
            func7<=rdata[31:25];
            curr_IIMM<={{20{rdata[31]}},rdata[31:20]};
            curr_UIMM<={{12{rdata[31]}},rdata[31:12]};
            curr_SIMM<={{20{rdata[31]}},rdata[31:25],rdata[11:7]};
            curr_BIMM<={{19{rdata[31]}},rdata[31],rdata[7],rdata[30:25],rdata[11:8],1'b0};
            rs_sel <= rdata[19:15];
            rt_sel <= rdata[24:20];
            rd_sel <= rdata[11:7];
            rready<=0;
            state<=EXECUTE;
            
        end
        else;
    end 
     else if (state == EXECUTE) begin //EXECUTE: Send to ALU
        case (curr_opcode)
            EBREAK: begin //HALT UPON EBREAK
                state <= HALT;
            end
            LUI: begin //LUI command
                state <= WRITEBACK;
                alu_op1 <= curr_UIMM;
                alu_op2 <= 12;
                alu_control<=SLL;
            end
            RTYPE: begin
                state <= WRITEBACK;
                alu_op1 <= rs;
                alu_op2<=rt;
                if(func3==3'h0 && func7==7'h00) begin
                    alu_control<=ADD;
                end
                else if(func3==3'h0 && func7==7'h20) begin
                    alu_control<=SUB;
                end
                else if(func3==3'h4 && func7==7'h00) begin
                    alu_control<=XOR;
                end
                else if(func3==3'h6 && func7==7'h00) begin
                    alu_control<= OR;
                end
                else if(func3==3'h7 && func7==7'h00) begin
                    alu_control<=AND;
                end
                else if(func3==3'h1 && func7==7'h00) begin
                    alu_control<=SLL;
                end
                else if(func3==3'h5 && func7==7'h00) begin
                    alu_control<=SRL;
                end
                else if(func3==3'h5 && func7==7'h20) begin
                    alu_control<=SRA;
                end
                else begin
                    alu_control<=UNKNOWN;
                end
            end
            ITYPE: begin
                state <= WRITEBACK;
                alu_op1 <= rs;
                alu_op2 <= curr_IIMM;
                if(func3==3'h0) begin
                    alu_control<=ADD;
                end
                else if(func3==3'h4 ) begin
                    alu_control<=XOR;
                end
                else if(func3==3'h6) begin
                    alu_control<=OR;
                end
                else if(func3==3'h7) begin
                    alu_control<=AND;
                end
                else if(func3==3'h1 && curr_IIMM[11:5]==7'h00) begin
                    alu_control<=SLL;
                end
                else if(func3==3'h5 && curr_IIMM[11:5]==7'h00) begin
                    alu_control<=SRL;
                end
                else if(func3==3'h5 && curr_IIMM[11:5]==7'h20) begin
                    alu_control<=SRA;
                end
                else begin
                    alu_control<=UNKNOWN;
                end
            end
            ILTYPE: begin //ITYPE Load instructions
                state<=MEM_FETCH;
                alu_op1<=rs;
                alu_op2<=curr_IIMM;
                alu_control<=ADD;
            end
            STYPE: begin
                state<=MEM_WRITE; //STYPE load instruction
                alu_op1<=rs;
                alu_op2<=curr_SIMM;
                alu_control<=ADD;
            end
            BTYPE: begin
                alu_op1<=rs;
                alu_op2<=rt;
                alu_control<=SUB;
                state<=BRANCH; //PLACEHOLDER
            end
            default: begin
                state <= WRITEBACK;
                alu_control<=UNKNOWN;
            end
        endcase
        
    end else if (state == WRITEBACK) begin //Begin Writeback
        if (alu_error || error) begin
            error <= 1;
            state <= HALT;
        end 
        else begin
            we<=1;
            d_in <= alu_res;    
            state <= RESTART;
        end
    end else if (state == RESTART) begin //resetand prep for IDLE
        we <= 0;    
        state <= IDLE;
        pc<=pc+4;
        

    end
    else if (state == MEM_FETCH) begin
        araddr<=alu_res;
        arvalid<=1;
        if(arready && arvalid) begin
            arvalid<=0;
            rready<=1;
            state<=MEM_FETCH_WB;
        end
    end
    else if (state == MEM_FETCH_WB) begin
        if(rready && rvalid) begin
            state<=RESTART;
            if(func3==3'h0)
                d_in<={{24{rdata[7]}},rdata[7:0]}; //LB (sign extended)
            else if(func3==3'h1)
                d_in<={{16{rdata[15]}},rdata[15:0]}; //LH (sign extended)
            else if(func3==3'h2)
                d_in<=rdata; //LW
            else if(func3==3'h4)
                d_in<={{24{rdata[1'b0]}},rdata[7:0]}; //lbu (zero extended)
            else if(func3==3'h5)
                d_in<={{16{rdata[1'b0]}},rdata[15:0]}; //lhu (zero extended)
            else begin
                error<=1; //unkown command
                state<=HALT;
            end
            we<=1;
            rready<=0;
            
        end
    end
    else if (state== MEM_WRITE) begin //AW send write address
        awvalid<=1;
        awaddr<=alu_res;
        wdata<=rt;
        if(func3==3'h0) begin
            wstrb <= 4'b0001; //only write lowest 8 bits
        end else if(func3==3'h1) begin
            wstrb <= 4'b0011; //write lowest 16 bits
        end else if(func3==3'h2) begin
            wstrb <= 4'b1111; //write 32 bits
        end else begin
            error<=1;
            state<=HALT;
            wvalid<=0;
        end
        wvalid<=1;
        if(awready && wready) begin //double handshake
            awvalid<=0;
            wvalid<=0;
            bready<=1;
            state<=MEM_ACK;
        end
    end
    else if(state==MEM_ACK) begin
        
        if(bready&&bvalid) begin
            bready<=0;
            state<=RESTART;
        end
    end
    else if(state==BRANCH) begin
        case(func3)
            3'h0: begin //BEQ
                if(alu_zero) begin
                    pc<=pc+curr_BIMM; //take branch
                    state<=IDLE;
                end
                else
                    state<=RESTART; //continue as normal
            end
            3'h1: begin
                if(!alu_zero) begin
                    pc<=pc+curr_BIMM;
                    state<=IDLE;
                end
                else
                    state<=RESTART;
            end
            3'h4: begin //BLT
                if(alu_sign) begin
                    pc<=pc+curr_BIMM;
                    state<=IDLE;
                end
                else
                    state<=RESTART;
            end
            3'h5: begin //BGT
                if(alu_zero || !alu_sign) begin
                    pc<=pc+curr_BIMM;
                    state<=IDLE;
                end
                else
                    state<=RESTART;
            end
            default: begin
                error<=1;
                state<=HALT;
            end
        endcase
    end
    else; //DEFAULT: NOP for unidentified state or halting state 
end

endmodule