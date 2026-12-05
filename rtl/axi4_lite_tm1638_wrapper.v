`default_nettype wire

module axi4_lite_tm1638_wrapper #(
    parameter ADDR_WIDTH = 32,
    parameter DATA_WIDTH = 32
) (
    input  wire                      clk,
    input  wire                      rst_n,

    // AXI4-Lite Slave Interface
    input  wire                      s_AWVALID,
    output wire                      s_AWREADY,
    input  wire [ADDR_WIDTH-1:0]     s_AWADDR,

    input  wire                      s_WVALID,
    output wire                      s_WREADY,
    input  wire [DATA_WIDTH-1:0]     s_WDATA,
    input  wire [(DATA_WIDTH/8)-1:0] s_WSTRB,

    output wire                      s_BVALID,
    input  wire                      s_BREADY,
    output wire [1:0]                s_BRESP,

    input  wire                      s_ARVALID,
    output wire                      s_ARREADY,
    input  wire [ADDR_WIDTH-1:0]     s_ARADDR,

    output wire                      s_RVALID,
    input  wire                      s_RREADY,
    output wire [1:0]                s_RRESP,
    output wire [DATA_WIDTH-1:0]     s_RDATA,

    // TM1638 Board Interface Signals
    output wire                      tm_sclk,
    inout  wire                      tm_dio,
    output wire                      tm_stb
);

    wire [7:0] tm_bus_data;
    reg  [7:0] tm_write_data;
    reg        tm_latch;
    reg        tm_rw;
    wire       tm_busy;
    reg        stb_reg;

    wire       dio_in;
    wire       dio_out;

    reg        s_awready_r, s_wready_r, s_bvalid_r;
    reg        s_arready_r, s_rvalid_r;
    reg [31:0] s_rdata_r;

    assign s_AWREADY = s_awready_r;
    assign s_WREADY  = s_wready_r;
    assign s_BVALID  = s_bvalid_r;
    assign s_BRESP   = 2'b00;

    assign s_ARREADY = s_arready_r;
    assign s_RVALID  = s_rvalid_r;
    assign s_RRESP   = 2'b00;
    assign s_RDATA   = s_rdata_r;

    assign tm_bus_data = (tm_rw == 1'b1) ? tm_write_data : 8'hZZ;
    assign tm_stb      = stb_reg;

    SB_IO #(
        .PIN_TYPE(6'b101001),
        .PULLUP(1'b1)
    ) tm_dio_io (
        .PACKAGE_PIN(tm_dio),
        .OUTPUT_ENABLE(tm_rw),
        .D_IN_0(dio_in),
        .D_OUT_0(dio_out)
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s_awready_r   <= 1'b0;
            s_wready_r    <= 1'b0;
            s_bvalid_r    <= 1'b0;
            s_arready_r   <= 1'b0;
            s_rvalid_r    <= 1'b0;
            s_rdata_r     <= 32'h0;
            tm_latch      <= 1'b0;
            tm_rw         <= 1'b1;
            tm_write_data <= 8'h0;
            stb_reg       <= 1'b1;
        end else begin
            tm_latch <= 1'b0;

            // Write Transaction
            if (~s_awready_r && s_AWVALID && s_WVALID && ~s_bvalid_r && ~tm_busy) begin
                s_awready_r <= 1'b1;
                s_wready_r  <= 1'b1;

                if (s_AWADDR[2]) begin
                    // Offset 0x4 (0x00030004): Kontrol langsung pin STB (0 atau 1)
                    stb_reg <= s_WDATA[0];
                end else begin
                    // Offset 0x0 (0x00030000): Kirim 1 byte data
                    tm_write_data <= s_WDATA[7:0];
                    tm_rw         <= 1'b1;
                    tm_latch      <= 1'b1;
                end
            end else begin
                s_awready_r <= 1'b0;
                s_wready_r  <= 1'b0;
            end

            if (s_awready_r && s_wready_r) begin
                s_bvalid_r <= 1'b1;
            end else if (s_BREADY && s_bvalid_r) begin
                s_bvalid_r <= 1'b0;
            end

            // Read Transaction
            if (~s_arready_r && s_ARVALID && ~s_rvalid_r && ~tm_busy) begin
                s_arready_r <= 1'b1;
                if (!s_ARADDR[2]) begin
                    // Offset 0x0: Mulai siklus baca serial dari TM1638
                    tm_rw    <= 1'b0;
                    tm_latch <= 1'b1;
                end
            end else begin
                s_arready_r <= 1'b0;
            end

            if (s_arready_r) begin
                s_rvalid_r <= 1'b1;
                s_rdata_r  <= {23'b0, tm_busy, tm_bus_data};
            end else if (s_RREADY && s_rvalid_r) begin
                s_rvalid_r <= 1'b0;
            end
        end
    end

    tm1638 tm_core (
        .clk        (clk),
        .rst        (~rst_n),
        .data_latch (tm_latch),
        .data       (tm_bus_data),
        .rw         (tm_rw),
        .busy       (tm_busy),
        .sclk       (tm_sclk),
        .dio_in     (dio_in),
        .dio_out    (dio_out)
    );

endmodule