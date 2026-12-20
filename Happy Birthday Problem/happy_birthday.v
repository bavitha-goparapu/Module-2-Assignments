module happy_birthday #(
    parameter BIRTH_MONTH = 4'd12,
    parameter BIRTH_DATE  = 5'd3
)(
    input i_clk,
    input i_rst,
    input i_tx_ena_n,
    output reg o_tx_serial,
    output reg o_tx_valid,
    output [8:0] o_birthday_pattern,
    output reg [8:0] o_match_window,
    output reg [8:0] o_detected_sequence,
    output reg o_birthday_detected
);
    wire [8:0] birthday_pattern;

    assign birthday_pattern = {BIRTH_MONTH, BIRTH_DATE};
    assign o_birthday_pattern = birthday_pattern;

    // Transmitter registers
    reg tx_active;
    reg tx_started;
    reg [3:0] bit_index;

    // Receiver registers
    reg [8:0] shift_reg;
    reg [3:0] sample_count;
    wire [8:0] next_shift;
    assign next_shift = {shift_reg[7:0], o_tx_serial};

    // TRANSMITTER
    // Sends birthday MSB first
    always @(posedge i_clk) begin
        if (i_rst) begin
            tx_active <= 0;
            tx_started <= 0;
            bit_index <= 0;
            o_tx_serial <= 0;
            o_tx_valid <= 0;
        end else begin
            if (!tx_started && !i_tx_ena_n) begin
                tx_started <= 1;
                tx_active <= 1;
                bit_index <= 0;
                o_tx_serial <= birthday_pattern[8];
                o_tx_valid <= 1;
            end
            else if (tx_active) begin
                if (bit_index < 8) begin
                    o_tx_serial <=
                        birthday_pattern[7-bit_index];
                    bit_index <= bit_index + 1'b1;
                    o_tx_valid <= 1;
                end else begin
                    tx_active <= 0;
                    o_tx_serial <= 0;
                    o_tx_valid <= 0;
                end
            end else begin
                o_tx_serial <= 0;
                o_tx_valid <= 0;
            end
        end
    end

    // RECEIVER AND BIRTHDAY DETECTOR
    always @(posedge i_clk) begin
        if (i_rst) begin
            shift_reg <= 0;
            sample_count <= 0;
            o_match_window <= 0;
            o_detected_sequence <= 0;
            o_birthday_detected <= 0;
        end else begin
            // Default LOW on every clock
            o_birthday_detected <= 0;

            if (o_tx_valid) begin
                shift_reg <= next_shift;
                o_match_window <= next_shift;
                if (sample_count < 9)
                    sample_count <= sample_count + 1'b1;

                // Compare complete 9-bit sequence
                if ((sample_count >= 8) &&
                    (next_shift == birthday_pattern)) begin
                    o_birthday_detected <= 1;
                    o_detected_sequence <= next_shift;
                end
            end
        end
    end
endmodule