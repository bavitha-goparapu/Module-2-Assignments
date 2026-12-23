`timescale 1ns/10ps
module tb_ram_dp;
    reg write_clk;
    reg read_clk;
    reg write_en;
    reg [7:0] write_addr;
    reg [31:0] write_data;
    reg [31:0] write_mask;
    reg read_en;
    reg [7:0] read_addr;
    wire [31:0] read_data;
    integer i;
    integer error_count;
    integer address_count;
    reg [31:0] expected_data;
    ram_dp #(
        .DataWidth(32),
        .DataDepth(256),
        .AddrWidth(8),
        .MaskEnable(0),
        .InitFile(""),
        .InitValue(0),
        .InitCount(0),
        .VendorImpl(""),
        .VendorDebug(0)
    ) DUT (
        .write_clk(write_clk),
        .write_en(write_en),
        .write_addr(write_addr),
        .write_data(write_data),
        .write_mask(write_mask),
        .read_clk(read_clk),
        .read_en(read_en),
        .read_addr(read_addr),
        .read_data(read_data)

    );
    initial begin
        write_clk = 0;
        forever #5 write_clk = ~write_clk;
    end
    initial begin
        read_clk = 0;
        forever #7 read_clk = ~read_clk;
    end
    task write_memory;
        input [7:0] address;
        input [31:0] data;
        begin
            @(negedge write_clk);
            write_en = 1;
            write_addr = address;
            write_data = data;
            @(posedge write_clk);
            #1;
            write_en = 0;
        end
    endtask

    task read_and_check;
        input [7:0] address;
        input [31:0] expected;
        begin
            @(negedge read_clk);
            read_en = 1;
            read_addr = address;

            @(posedge read_clk);
            #1;
            if (read_data !== expected) begin
                error_count = error_count + 1;
                $display(
                    "ERROR: Address=%0d Expected=%h Received=%h",
                    address, expected, read_data
                );
            end
            else begin
                $display(
                    "PASS: Address=%0d Data=%h",
                    address, read_data
                );
            end
            read_en = 0;
        end
    endtask
    initial begin
        write_en = 0;
        write_addr = 0;
        write_data = 0;
        write_mask = 32'hFFFFFFFF;

        read_en = 0;
        read_addr = 0;

        error_count = 0;
        address_count = 0;

        // Waveform generation
        $dumpfile("ram_dp.vcd");
        $dumpvars(0, tb_ram_dp);

        #20;
        $display("");
        $display(" BASIC RAM OPERATION TEST");
    

        // Write and read address 10
        write_memory(8'd10, 32'h12345678);
        read_and_check(8'd10, 32'h12345678);

        // Write and read address 20
        write_memory(8'd20, 32'hABCDEF12);
        read_and_check(8'd20, 32'hABCDEF12);

        // Access different addresses
        write_memory(8'd30, 32'h11223344);
        write_memory(8'd40, 32'h55667788);
        read_and_check(8'd30, 32'h11223344);
        read_and_check(8'd40, 32'h55667788);

        $display("");
        $display("Basic RAM test completed.");
        $display("");
        $display(" AUTOMATIC MEMORY TEST");
        $display("");
        $display("Writing data into memory...");

        for (i = 0; i < 256; i = i + 1) begin
            write_memory(i, i);
        end
        $display("All 256 locations written successfully.");

        $display("");
        $display("Reading and checking memory...");
        for (i = 0; i < 256; i = i + 1) begin
            expected_data = i;
            read_and_check(i, expected_data);
            address_count = address_count + 1;
        end

        $display("");
        $display("MEMORY TEST COMPLETE");
        $display("Addresses tested : %0d", address_count);
        $display("Errors           : %0d", error_count);
        if (error_count == 0) begin
            $display("RESULT : PASS");
        end
        else begin
            $display("RESULT : FAIL");
        end
        #20;
        $finish;
    end
endmodule