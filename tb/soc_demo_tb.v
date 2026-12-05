`timescale 1ns / 1ps

module soc_demo_tb;

    // Sinyal input untuk picorv32_soc
    reg        clk;

    // Sinyal output & bidirectional dari picorv32_soc
    wire [2:0] oLED;
    wire       tm_sclk;
    wire       tm_dio;
    wire       tm_stb;

    // Simulasi resistor pull-up eksternal pada jalur bidirectional tm_dio
    pullup(tm_dio);

    // Instansiasi modul top-level sesuai port terbaru di rtl/soc_demo.v
    picorv32_soc dut (
        .clk     (clk),
        .oLED    (oLED),
        .tm_sclk (tm_sclk),
        .tm_dio  (tm_dio),
        .tm_stb  (tm_stb)
    );

    // Pembangkit clock 12 MHz / 50 MHz (periode 20 ns -> 50 MHz)
    initial begin
        clk = 1'b0;
        forever #10 clk = ~clk;
    end

    // Perekam waveform ke folder build/ sesuai target makefile
    initial begin
        $dumpfile("build/soc_demo_tb.vcd");
        $dumpvars(0, soc_demo_tb);
    end

    // Durasi simulasi (3 ms agar mencakup transaksi tulis ke TM1638)
    initial begin
        #3_000_000;
        $finish;
    end

endmodule