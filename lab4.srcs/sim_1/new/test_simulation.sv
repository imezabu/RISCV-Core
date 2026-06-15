`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/30/2025 07:51:47 PM
// Design Name: 
// Module Name: test_simulation
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: AXI testbench for CPU + BRAM instruction memory
// 
//////////////////////////////////////////////////////////////////////////////////

module test_simulation;

    // ============================================================
    // Clock / Reset
    // ============================================================
    bit clk;
bit rst;
bit bramrst;

wire awready;
bit awvalid;
bit[19:0] awaddr;
wire wready;
bit wvalid;
bit[31:0] wdata;
bit bready;
bit[3:0] wstrb;
wire bvalid;
wire[1:0] bresp;
wire arready;
bit arvalid;
bit[19:0] araddr;
bit rready;
wire rvalid;
wire[31:0] rdata;

reg [3:0] _wstrb;
reg _bramrst;
reg _rst;
reg _awvalid;
reg[19:0] _awaddr;
reg _wvalid;
reg[31:0] _wdata;
reg _bready;
reg _arvalid;
reg[19:0] _araddr;
reg _rready;

always #5ns begin
    clk = ~clk;
end
    reg [7:0] my_memory[511:0];

    // ============================================================
    // DUT and BRAM controller
    // ============================================================
    always @ (posedge clk) begin
    _wstrb<=wstrb;
    _bramrst<=bramrst;
    _rst <= rst;
    _awvalid <= awvalid;
    _awaddr <= awaddr;
    _wvalid <= wvalid;
    _wdata <= wdata;
    _bready <= bready;
    _arvalid <= arvalid;
    _araddr <= araddr;
    _rready <= rready;
end
    axi_bram_controller my_bram(
        .s_axi_aclk(clk),
    .s_axi_aresetn(~bramrst),
    .s_axi_araddr(_araddr),
    .s_axi_arprot(3'b000),
    .s_axi_arready(arready),
    .s_axi_arvalid(_arvalid),
    .s_axi_awaddr(_awaddr),
    .s_axi_awprot(3'b000),
    .s_axi_awready(awready),
    .s_axi_awvalid(_awvalid),
    .s_axi_bready(_bready),
    .s_axi_bresp(bresp),
    .s_axi_bvalid(bvalid),
    .s_axi_rdata(rdata),
    .s_axi_rready(_rready),
    .s_axi_rvalid(rvalid),
    .s_axi_wdata(_wdata),
    .s_axi_wready(wready),
    .s_axi_wstrb(_wstrb),
    .s_axi_wvalid(_wvalid),
    .s_axi_rresp()
    );

    wire error;

    control_unit dut(
        .clk(clk),
        .rst(rst),
        // AXI AR channel
        .arvalid(arvalid),
        .arready(arready),
        .araddr(araddr),
        // AXI R channel
        .rready(rready),
        .rvalid(rvalid),
        .rdata(rdata),
        //AXI AW channel
        .awaddr(awaddr),
        .awvalid(awvalid),
        .awready(awready),
        //AXI W channel
        .wvalid(wvalid),
        .wready(wready),
        .wdata(wdata),
        .wstrb(wstrb),
        //AXI B channel
        .bready(bready),
        .bvalid(bvalid),
        .error(error)
    );

    // Testbench initialization
    initial begin
        // Initialize all AXI signals to safe idle
        clk = 0;
    end

    // Program preload into BRAM
   
    initial begin
        $readmemh("lab4_binary.hex", my_memory);
        
        rst=1; bramrst=1; //split into two different reset signals to better ensure isolation
        #40ns; // wait for reset to settle
        bramrst=0;
        
        $display("[TB] Writing program into BRAM...");

       for (int i = 0; i < 512; i += 4) begin
            wstrb = 4'b1111;
            awvalid = 1;
            wvalid = 1;
            awaddr = i;
            wdata = {my_memory[i+3], my_memory[i+2], my_memory[i+1], my_memory[i]}; // be careful
            #20ns;
            awvalid = 0;
            wvalid = 0;
            bready = 1;
            #20ns;
            bready = 0;
            #20ns;
        end

        $display("Program written successfully.");
        // Let BRAM controller settle before CPU begins
        #200ns;

        // Release CPU to start fetching instructions
        $display("Starting CPU execution...");
   
        // Give CPU time to execute
        rst=1; 
        #200ns; 
        rst=0;
        wait(dut.state==1);

        $display("\nRegister dump:");
        for (int i = 0; i < dut.cpu_rf.REGISTER_COUNT; i++) begin
            $display("x%d = 0x%h", i, dut.cpu_rf.regs[i]);
        end

        

        $finish;
    end

endmodule
