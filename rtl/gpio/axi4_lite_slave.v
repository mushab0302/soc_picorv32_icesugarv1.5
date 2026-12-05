`default_nettype wire

module axi4_lite_slave #(
    parameter ADDR_WIDTH = 32,
    parameter DATA_WIDTH = 32
) (
    input  wire                  iCLK,
    input  wire                  iRST,

    /* AXI4-Lite Write Address Channel */
    output reg                   s_AWREADY,
    input  wire                  s_AWVALID,
    input  wire [2:0]            s_AWPROT,
    input  wire [ADDR_WIDTH-1:0] s_AWADDR,

    /* AXI4-Lite Write Data Channel */
    output reg                   s_WREADY,
    input  wire                  s_WVALID,
    input  wire [DATA_WIDTH-1:0] s_WDATA,
    input  wire [(DATA_WIDTH/8)-1:0] s_WSTRB,

    /* AXI4-Lite Write Response Channel */
    output reg                   s_BVALID,
    output wire [1:0]            s_BRESP,
    input  wire                  s_BREADY,

    /* AXI4-Lite Read Address Channel */
    output reg                   s_ARREADY,
    input  wire                  s_ARVALID,
    input  wire [2:0]            s_ARPROT,
    input  wire [ADDR_WIDTH-1:0] s_ARADDR,

    /* AXI4-Lite Read Data Channel */
    output reg                   s_RVALID,
    output wire [1:0]            s_RRESP,
    output wire [DATA_WIDTH-1:0] s_RDATA,
    input  wire                  s_RREADY,

    /* Interface Signals to GPIO Core */
    output wire [ADDR_WIDTH-1:0] write_addr,
    output wire [DATA_WIDTH-1:0] write_data,
    output wire [(DATA_WIDTH/8)-1:0] write_strb,
    input  wire [1:0]            write_resp,

    output wire [ADDR_WIDTH-1:0] read_addr,
    input  wire [DATA_WIDTH-1:0] read_data,
    input  wire [1:0]            read_resp
);

    reg [ADDR_WIDTH-1:0] axi_awaddr;
    reg [ADDR_WIDTH-1:0] axi_araddr;

    assign write_addr = axi_awaddr;
    assign write_data = s_WDATA;
    assign write_strb = s_WSTRB;
    
    assign read_addr  = axi_araddr;
    assign s_RDATA    = read_data;

    assign s_BRESP    = write_resp;
    assign s_RRESP    = read_resp;

    // Write Address Handshake
    always @(posedge iCLK or negedge iRST) begin
        if (!iRST) begin
            s_AWREADY  <= 1'b0;
            axi_awaddr <= {ADDR_WIDTH{1'b0}};
        end else begin
            if (~s_AWREADY && s_AWVALID && s_WVALID) begin
                s_AWREADY  <= 1'b1;
                axi_awaddr <= s_AWADDR;
            end else begin
                s_AWREADY  <= 1'b0;
            end
        end
    end

    // Write Data Handshake
    always @(posedge iCLK or negedge iRST) begin
        if (!iRST) begin
            s_WREADY <= 1'b0;
        end else begin
            if (~s_WREADY && s_WVALID && s_AWVALID) begin
                s_WREADY <= 1'b1;
            end else begin
                s_WREADY <= 1'b0;
            end
        end
    end

    // Write Response Channel
    always @(posedge iCLK or negedge iRST) begin
        if (!iRST) begin
            s_BVALID <= 1'b0;
        end else begin
            if (s_AWREADY && s_WREADY) begin
                s_BVALID <= 1'b1;
            end else if (s_BREADY && s_BVALID) begin
                s_BVALID <= 1'b0;
            end
        end
    end

    // Read Address Handshake
    always @(posedge iCLK or negedge iRST) begin
        if (!iRST) begin
            s_ARREADY  <= 1'b0;
            axi_araddr <= {ADDR_WIDTH{1'b0}};
        end else begin
            if (~s_ARREADY && s_ARVALID) begin
                s_ARREADY  <= 1'b1;
                axi_araddr <= s_ARADDR;
            end else begin
                s_ARREADY  <= 1'b0;
            end
        end
    end

    // Read Data Channel
    always @(posedge iCLK or negedge iRST) begin
        if (!iRST) begin
            s_RVALID <= 1'b0;
        end else begin
            if (s_ARREADY && s_ARVALID) begin
                s_RVALID <= 1'b1;
            end else if (s_RREADY && s_RVALID) begin
                s_RVALID <= 1'b0;
            end
        end
    end

endmodule