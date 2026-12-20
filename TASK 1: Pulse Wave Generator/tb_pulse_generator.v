`timescale 1ns/1ps
module tb_pulse_generator;
    reg clk;
    reg rst_n;
    wire pulse1;
    wire pulse2;
    wire pulse3;
    // Test case 1: HIGH=2, PERIOD=5
    pulse_generator #(
        .PULSE_DURATION(2),
        .PULSE_PERIOD(5)
    ) dut1 (
        .clk(clk),
        .rst_n(rst_n),
        .pulse_out(pulse1)
    );
    // Test case 2: HIGH=3, PERIOD=8
    pulse_generator #(
        .PULSE_DURATION(3),
        .PULSE_PERIOD(8)
    ) dut2 (
        .clk(clk),
        .rst_n(rst_n),
        .pulse_out(pulse2)
    );
    // Test case 3: HIGH=4, PERIOD=10
    pulse_generator #(
        .PULSE_DURATION(4),
        .PULSE_PERIOD(10)
    ) dut3 (
        .clk(clk),
        .rst_n(rst_n),
        .pulse_out(pulse3)
    );
    // Clock generation
    always #5 clk = ~clk;
    // Apply reset and run simulation
    initial
    begin
        $dumpfile("pulse.vcd");
        $dumpvars(0, tb_pulse_generator);
        clk = 0;
        rst_n = 0;
        #12;
        rst_n = 1;
        #160;
        $finish;
    end
    // Display output
    initial
    begin
        $monitor("Time=%0t | Pulse1=%b | Pulse2=%b | Pulse3=%b",
                  $time, pulse1, pulse2, pulse3);
    end
endmodule