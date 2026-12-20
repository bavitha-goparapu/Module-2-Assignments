`timescale 1ns/1ps
module tb_happy_birthday;
    parameter BIRTH_MONTH = 4'd12;
    parameter BIRTH_DATE  = 5'd3;
    reg i_clk;
    reg i_rst;
    reg i_tx_ena_n;
    wire o_tx_serial;
    wire o_tx_valid;
    wire [8:0] o_birthday_pattern;
    wire [8:0] o_match_window;
    wire [8:0] o_detected_sequence;
    wire o_birthday_detected;
    happy_birthday #(
        .BIRTH_MONTH(BIRTH_MONTH),
        .BIRTH_DATE(BIRTH_DATE)
    ) DUT (
        .i_clk(i_clk),
        .i_rst(i_rst),
        .i_tx_ena_n(i_tx_ena_n),
        .o_tx_serial(o_tx_serial),
        .o_tx_valid(o_tx_valid),
        .o_birthday_pattern(o_birthday_pattern),
        .o_match_window(o_match_window),
        .o_detected_sequence(o_detected_sequence),
        .o_birthday_detected(o_birthday_detected)
    );
    initial begin
        i_clk = 0;
        forever #5 i_clk = ~i_clk;
    end
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_happy_birthday);
    end
    initial begin
        i_rst = 1;
        i_tx_ena_n = 1;
        repeat (2) @(negedge i_clk);
        i_rst = 0;
        @(negedge i_clk);
        // Enable transmitter (active LOW)
        i_tx_ena_n = 0;
        $display("HAPPY BIRTHDAY SEQUENCE DETECTOR");
        $display("Expected Pattern = %09b",
                 o_birthday_pattern);
    end

    initial begin
        wait(o_birthday_detected == 1'b1);
        #1;
        $display("BIRTHDAY SEQUENCE DETECTED!");
        $display("Expected Sequence = %09b",
                 o_birthday_pattern);
        $display("Received Sequence = %09b",
                 o_detected_sequence);
        $display("Detection Output = %b",
                 o_birthday_detected);
        if (o_detected_sequence == o_birthday_pattern)

            $display("TEST PASSED");
        else
            $display("TEST FAILED");
        // Allow LOW output to be visible
        repeat (3) @(posedge i_clk);
        #1;
        $display("Detection Output After Match = %b",
                 o_birthday_detected);
        $finish;
    end
    initial begin
        #1000;
        $display("ERROR: Detection timeout");
        $finish;
    end
endmodule