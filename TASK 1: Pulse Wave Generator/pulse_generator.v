module pulse_generator #(
    parameter PULSE_DURATION = 3,
    parameter PULSE_PERIOD = 8
)(
    input wire clk,
    input wire rst_n,
    output reg pulse_out
);
    // 4-bit counter
    reg [3:0] count;
    reg started;
    always @(posedge clk or negedge rst_n)
    begin
        if (!rst_n)
        begin
            count <= 0;
            pulse_out <= 0;
            started <= 0;
        end
        else
        begin
            // Start first pulse
            if (!started)
            begin
                started <= 1;
                count <= 0;
                pulse_out <= 1;
            end
            // HIGH duration completed
            else if (count == PULSE_DURATION - 1)
            begin
                count <= count + 1'b1;
                pulse_out <= 0;
            end
            // Complete period reached
            else if (count == PULSE_PERIOD - 1)
            begin
                count <= 0;
                pulse_out <= 1;
            end
            // Normal counter increment
            else
            begin
                count <= count + 1'b1;
            end
        end
    end
endmodule