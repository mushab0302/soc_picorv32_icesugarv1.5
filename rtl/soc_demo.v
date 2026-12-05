`default_nettype wire

module picorv32_soc (
    input  wire           clk,
    // input  wire           rst_n,
    // tambahkan pin yang sesuai
    // Top-level I/O pins
    //input  wire [15:0]    iSW,
    output wire [2:0]    oLED,
    
    // TM1638 Interface Pins
    output wire           tm_sclk,
    inout  wire           tm_dio,
    output wire           tm_stb
);

    reg rst_n;
    reg [3:0] reset_cnt = 4'h0;

    always @(posedge clk) begin
        if (reset_cnt < 4'hf) begin
            reset_cnt <= reset_cnt + 1'b1;
            rst_n     <= 1'b0; // Tahan reset (aktif rendah) selama beberapa clock awal
        end else begin
            rst_n     <= 1'b1; // Lepas reset setelah counter penuh
        end
    end

    // Master AXI Signals
    wire        m0_AWVALID, m0_AWREADY;
    wire [31:0] m0_AWADDR;
    wire        m0_WVALID, m0_WREADY;
    wire [31:0] m0_WDATA;
    wire [3:0]  m0_WSTRB;
    wire        m0_BVALID, m0_BREADY;
    wire [1:0]  m0_BRESP;

    wire        m0_ARVALID, m0_ARREADY;
    wire [31:0] m0_ARADDR;
    wire        m0_RVALID, m0_RREADY;
    wire [1:0]  m0_RRESP;
    wire [31:0] m0_RDATA;

    // Slave 0 Signals (ROM)
    wire        s0_AWREADY, s0_AWVALID;
    wire [31:0] s0_AWADDR;
    wire        s0_WREADY, s0_WVALID;
    wire [3:0]  s0_WSTRB;
    wire [31:0] s0_WDATA;
    wire        s0_BVALID, s0_BREADY;
    wire [1:0]  s0_BRESP;
    wire        s0_ARREADY, s0_ARVALID;
    wire [31:0] s0_ARADDR;
    wire        s0_RVALID, s0_RREADY;
    wire [1:0]  s0_RRESP;
    wire [31:0] s0_RDATA;

    // Slave 1 Signals (RAM)
    wire        s1_AWREADY, s1_AWVALID;
    wire [31:0] s1_AWADDR;
    wire        s1_WREADY, s1_WVALID;
    wire [3:0]  s1_WSTRB;
    wire [31:0] s1_WDATA;
    wire        s1_BVALID, s1_BREADY;
    wire [1:0]  s1_BRESP;
    wire        s1_ARREADY, s1_ARVALID;
    wire [31:0] s1_ARADDR;
    wire        s1_RVALID, s1_RREADY;
    wire [1:0]  s1_RRESP;
    wire [31:0] s1_RDATA;

    // Slave 2 Signals (GPIO)
    wire        s2_AWREADY, s2_AWVALID;
    wire [31:0] s2_AWADDR;
    wire        s2_WREADY, s2_WVALID;
    wire [3:0]  s2_WSTRB;
    wire [31:0] s2_WDATA;
    wire        s2_BVALID, s2_BREADY;
    wire [1:0]  s2_BRESP;
    wire        s2_ARREADY, s2_ARVALID;
    wire [31:0] s2_ARADDR;
    wire        s2_RVALID, s2_RREADY;
    wire [1:0]  s2_RRESP;
    wire [31:0] s2_RDATA;

    // Slave 3 Signals (TM1638)
    wire        s3_AWREADY, s3_AWVALID;
    wire [31:0] s3_AWADDR;
    wire        s3_WREADY, s3_WVALID;
    wire [3:0]  s3_WSTRB;
    wire [31:0] s3_WDATA;
    wire        s3_BVALID, s3_BREADY;
    wire [1:0]  s3_BRESP;
    wire        s3_ARREADY, s3_ARVALID;
    wire [31:0] s3_ARADDR;
    wire        s3_RVALID, s3_RREADY;
    wire [1:0]  s3_RRESP;
    wire [31:0] s3_RDATA;

    wire [15:0] gpio_oLED_w;
    assign oLED = gpio_oLED_w[2:0];

picorv32_axi #(
    .COMPRESSED_ISA  (0),              
    .ENABLE_MUL      (0),              
    .ENABLE_DIV      (0),
    .ENABLE_COUNTERS (0),
    .STACKADDR       (32'h0001_2000)   // Arahkan stack pointer ke batas atas RAM (4 KB)
) m0 (
	.clk(clk),
    .resetn(rst_n),
	.trap(),

	// AXI4-lite master memory interface
	.mem_axi_awvalid(m0_AWVALID),
	.mem_axi_awready(m0_AWREADY),
	.mem_axi_awaddr(m0_AWADDR),
	.mem_axi_awprot(),

	.mem_axi_wvalid(m0_WVALID),
	.mem_axi_wready(m0_WREADY),
	.mem_axi_wdata(m0_WDATA),
	.mem_axi_wstrb(m0_WSTRB),

	.mem_axi_bvalid(m0_BVALID),
	.mem_axi_bready(m0_BREADY),

	.mem_axi_arvalid(m0_ARVALID),
	.mem_axi_arready(m0_ARREADY),
	.mem_axi_araddr(m0_ARADDR),
	.mem_axi_arprot(),

	.mem_axi_rvalid(m0_RVALID),
	.mem_axi_rready(m0_RREADY),
	.mem_axi_rdata(m0_RDATA),

	// IRQ interface
	.irq(32'h0),
	.eoi(),

	// Trace Interface
	.trace_valid(),
	.trace_data()
);

// lanjutkan disini

axi4_lite_interconnect_m1s4 u_interconnect (
    .iCLK(clk), 
    .iRST(rst_n),

    /* master interface 0 */
    /* write address channel */    
    .m0_AWVALID(m0_AWVALID),
    .m0_AWADDR(m0_AWADDR),
    .m0_AWREADY(m0_AWREADY),

    /* write data channel */    
    .m0_WVALID(m0_WVALID),
    .m0_WSTRB(m0_WSTRB),
    .m0_WDATA(m0_WDATA),
    .m0_WREADY(m0_WREADY),

    /* write response channel */    
    .m0_BREADY(m0_BREADY),
    .m0_BVALID(m0_BVALID),
    .m0_BRESP(m0_BRESP),

    /* read address channel */    
    .m0_ARVALID(m0_ARVALID),
    .m0_ARADDR(m0_ARADDR),
    .m0_ARREADY(m0_ARREADY),

    /* read data channel */    
    .m0_RREADY(m0_RREADY),
    .m0_RVALID(m0_RVALID),
    .m0_RRESP(m0_RRESP),
    .m0_RDATA(m0_RDATA),

    /* slave interface 0 */
    /* write address channel */
    .s0_AWREADY(s0_AWREADY),
    .s0_AWVALID(s0_AWVALID),
    .s0_AWADDR(s0_AWADDR),

    /* write data channel */
    .s0_WREADY(s0_WREADY),
    .s0_WVALID(s0_WVALID),
    .s0_WSTRB(s0_WSTRB),
    .s0_WDATA(s0_WDATA),

    /* write response channel */
    .s0_BVALID(s0_BVALID),
    .s0_BRESP(s0_BRESP),
    .s0_BREADY(s0_BREADY),

    /* read address channel */
    .s0_ARREADY(s0_ARREADY),
    .s0_ARVALID(s0_ARVALID),
    .s0_ARADDR(s0_ARADDR),

    /* read data channel */
    .s0_RVALID(s0_RVALID),
    .s0_RRESP(s0_RRESP),
    .s0_RDATA(s0_RDATA),
    .s0_RREADY(s0_RREADY),

    /* slave interface 1 */
    /* write address channel */
    .s1_AWREADY(s1_AWREADY),
    .s1_AWVALID(s1_AWVALID),
    .s1_AWADDR(s1_AWADDR),

    /* write data channel */
    .s1_WREADY(s1_WREADY),
    .s1_WVALID(s1_WVALID),
    .s1_WSTRB(s1_WSTRB),
    .s1_WDATA(s1_WDATA),

    /* write response channel */
    .s1_BVALID(s1_BVALID),
    .s1_BRESP(s1_BRESP),
    .s1_BREADY(s1_BREADY),

    /* read address channel */
    .s1_ARREADY(s1_ARREADY),
    .s1_ARVALID(s1_ARVALID),
    .s1_ARADDR(s1_ARADDR),

    /* read data channel */
    .s1_RVALID(s1_RVALID),
    .s1_RRESP(s1_RRESP),
    .s1_RDATA(s1_RDATA),
    .s1_RREADY(s1_RREADY),

    /* slave interface 2 */
    /* write address channel */
    .s2_AWREADY(s2_AWREADY),
    .s2_AWVALID(s2_AWVALID),
    .s2_AWADDR(s2_AWADDR),

    /* write data channel */
    .s2_WREADY(s2_WREADY),
    .s2_WVALID(s2_WVALID),
    .s2_WSTRB(s2_WSTRB),
    .s2_WDATA(s2_WDATA),

    /* write response channel */
    .s2_BVALID(s2_BVALID),
    .s2_BRESP(s2_BRESP),
    .s2_BREADY(s2_BREADY),

    /* read address channel */
    .s2_ARREADY(s2_ARREADY),
    .s2_ARVALID(s2_ARVALID),
    .s2_ARADDR(s2_ARADDR),

    /* read data channel */
    .s2_RVALID(s2_RVALID),
    .s2_RRESP(s2_RRESP),
    .s2_RDATA(s2_RDATA),
    .s2_RREADY(s2_RREADY),

    /* slave interface 3 */
    /* write address channel */
    .s3_AWREADY(s3_AWREADY),
    .s3_AWVALID(s3_AWVALID),
    .s3_AWADDR(s3_AWADDR),

    /* write data channel */
    .s3_WREADY(s3_WREADY),
    .s3_WVALID(s3_WVALID),
    .s3_WSTRB(s3_WSTRB),
    .s3_WDATA(s3_WDATA),

    /* write response channel */
    .s3_BVALID(s3_BVALID),
    .s3_BRESP(s3_BRESP),
    .s3_BREADY(s3_BREADY),

    /* read address channel */
    .s3_ARREADY(s3_ARREADY),
    .s3_ARVALID(s3_ARVALID),
    .s3_ARADDR(s3_ARADDR),

    /* read data channel */
    .s3_RVALID(s3_RVALID),
    .s3_RRESP(s3_RRESP),
    .s3_RDATA(s3_RDATA),
    .s3_RREADY(s3_RREADY)
);

axi_rom s0 (
    .clk(clk),
    .rst_n(rst_n),

    // AXI4-Lite Interface (Read-Only) -- Port A (CPU fetch/read)
    .axi_arvalid(s0_ARVALID),
    .axi_arready(s0_ARREADY),
    .axi_araddr(s0_ARADDR),
    .axi_rvalid(s0_RVALID),
    .axi_rready(s0_RREADY),
    .axi_rdata(s0_RDATA),

    // Loader Interface -- Port B (SPI boot-loader writes new firmware here).
    // ld_addr is a WORD index. Used only while the CPU is held in reset.
    .ld_we(1'b0),
    .ld_addr(32'h0),
    .ld_data(32'h0)
);

axi_ram s1 (
    .clk(clk),
    .rst_n(rst_n),
    // AXI4-Lite Interface (Read/Write)
    .axi_awvalid(s1_AWVALID),
    .axi_awready(s1_AWREADY),
    .axi_awaddr(s1_AWADDR),
    .axi_wvalid(s1_WVALID),
    .axi_wready(s1_WREADY),
    .axi_wdata(s1_WDATA),
    .axi_wstrb(s1_WSTRB),
    .axi_bvalid(s1_BVALID),
    .axi_bready(s1_BREADY),
    .axi_arvalid(s1_ARVALID),
    .axi_arready(s1_ARREADY),
    .axi_araddr(s1_ARADDR),
    .axi_rvalid(s1_RVALID),
    .axi_rready(s1_RREADY),
    .axi_rdata(s1_RDATA)
);

axi4_lite_gpio_wrapper s2 (
    .iCLK(clk),
    .iRST(rst_n),
    .iSW(16'h0000),
    .oLED(gpio_oLED_w),
    
    /* write address channel */
    .s_AWVALID(s2_AWVALID),
    .s_AWPROT(3'b000),
    .s_AWADDR(s2_AWADDR),
    .s_AWREADY(s2_AWREADY),
    
    /* write data channel */
    .s_WVALID(s2_WVALID),
    .s_WDATA(s2_WDATA),
    .s_WSTRB(s2_WSTRB),
    .s_WREADY(s2_WREADY),
    
    /* write response channel */
    .s_BREADY(s2_BREADY),
    .s_BVALID(s2_BVALID),
    .s_BRESP(s2_BRESP),
    
    /* read address channel */
    .s_ARVALID(s2_ARVALID),
    .s_ARPROT(3'b000),
    .s_ARADDR(s2_ARADDR),
    .s_ARREADY(s2_ARREADY),
    
    /* read data channel */
    .s_RREADY(s2_RREADY),
    .s_RVALID(s2_RVALID),
    .s_RRESP(s2_RRESP),
    .s_RDATA(s2_RDATA)
);

axi4_lite_tm1638_wrapper s3 (
    .clk(clk),
    .rst_n(rst_n),
    // AXI4-Lite Slave Interface
    .s_AWVALID(s3_AWVALID),
    .s_AWREADY(s3_AWREADY),
    .s_AWADDR(s3_AWADDR),
    .s_WVALID(s3_WVALID),
    .s_WREADY(s3_WREADY),
    .s_WDATA(s3_WDATA),
    .s_WSTRB(s3_WSTRB),
    .s_BVALID(s3_BVALID),
    .s_BREADY(s3_BREADY),
    .s_BRESP(s3_BRESP),
    .s_ARVALID(s3_ARVALID),
    .s_ARREADY(s3_ARREADY),
    .s_ARADDR(s3_ARADDR),
    .s_RVALID(s3_RVALID),
    .s_RREADY(s3_RREADY),
    .s_RRESP(s3_RRESP),
    .s_RDATA(s3_RDATA),

    // TM1638 Board Interface Signals
    .tm_sclk (tm_sclk),
    .tm_dio  (tm_dio),
    .tm_stb  (tm_stb)
);

endmodule