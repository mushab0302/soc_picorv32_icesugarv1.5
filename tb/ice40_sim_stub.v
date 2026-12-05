`timescale 1ns / 1ps

// Model simulasi minimal untuk primitif SB_IO Lattice iCE40
module SB_IO #(
    parameter [5:0] PIN_TYPE = 6'b000000,
    parameter [0:0] PULLUP   = 1'b0,
    parameter [0:0] NEG_TRIGGER = 1'b0,
    parameter       IO_STANDARD = "SB_LVCMOS"
) (
    inout  PACKAGE_PIN,
    input  LATCH_INPUT_VALUE,
    input  CLOCK_ENABLE,
    input  INPUT_CLK,
    input  OUTPUT_CLK,
    input  OUTPUT_ENABLE,
    input  D_OUT_0,
    input  D_OUT_1,
    output D_IN_0,
    output D_IN_1
);
    assign PACKAGE_PIN = OUTPUT_ENABLE ? D_OUT_0 : 1'bz;
    assign D_IN_0      = PACKAGE_PIN;
    assign D_IN_1      = PACKAGE_PIN;
endmodule