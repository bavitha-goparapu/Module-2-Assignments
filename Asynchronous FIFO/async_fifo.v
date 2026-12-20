module async_fifo (
    input wire wr_clk,
    input wire rd_clk,
    input wire reset,
    input wire write_en,
    input wire [7:0] write_data,
    input wire read_en,
    output wire [7:0] read_data,
    output reg fifo_full,
    output reg fifo_empty
);

    reg [7:0] mem [0:63];
    // Binary and Gray pointers (7 bits)
    reg [6:0] wbin, rbin;
    reg [6:0] wgray, rgray;
    // Pointer synchronizers
    reg [6:0] rgray_sync1, rgray_sync2;
    reg [6:0] wgray_sync1, wgray_sync2;
    wire [6:0] wbin_next;
    wire [6:0] rbin_next;
    wire [6:0] wgray_next;
    wire [6:0] rgray_next;
    // Calculate next pointers
    assign wbin_next =
        wbin + ((write_en && !fifo_full) ? 7'd1 : 7'd0);
    assign rbin_next =
        rbin + ((read_en && !fifo_empty) ? 7'd1 : 7'd0);
    // Binary to Gray conversion
    assign wgray_next = (wbin_next >> 1) ^ wbin_next;
    assign rgray_next = (rbin_next >> 1) ^ rbin_next;
    // Synchronize READ pointer into WRITE domain
    always @(posedge wr_clk or posedge reset) begin
        if (reset) begin
            rgray_sync1 <= 0;
            rgray_sync2 <= 0;
        end
        else begin
            rgray_sync1 <= rgray;
            rgray_sync2 <= rgray_sync1;
        end
    end
    // Synchronize WRITE pointer into READ domain
    always @(posedge rd_clk or posedge reset) begin
        if (reset) begin
            wgray_sync1 <= 0;
            wgray_sync2 <= 0;
        end
        else begin
            wgray_sync1 <= wgray;
            wgray_sync2 <= wgray_sync1;
        end
    end
    // WRITE pointer and FULL detection
    always @(posedge wr_clk or posedge reset) begin
        if (reset) begin
            wbin <= 0;
            wgray <= 0;
            fifo_full <= 0;
        end
        else begin
            wbin <= wbin_next;
            wgray <= wgray_next;

            fifo_full <=
                (wgray_next ==
                {~rgray_sync2[6:5], rgray_sync2[4:0]});
        end
    end
    // READ pointer and EMPTY detection
    always @(posedge rd_clk or posedge reset) begin
        if (reset) begin
            rbin <= 0;
            rgray <= 0;
            fifo_empty <= 1;
        end
        else begin
            rbin <= rbin_next;
            rgray <= rgray_next;

            fifo_empty <= (rgray_next == wgray_sync2);
        end
    end
    // Memory WRITE
    always @(posedge wr_clk) begin
        if (!reset && write_en && !fifo_full)
            mem[wbin[5:0]] <= write_data;
    end
    // First-word fall-through READ
    assign read_data = mem[rbin[5:0]];
endmodule


module fifo_controller (
    input wire clkA,
    input wire clkB,
    input wire reset,
	input wire pause_read,
    output wire validA,
    output wire validB,
    output wire ready,
    output wire [7:0] dataA,
    output wire [7:0] dataB,
    output wire fifo_full,
    output wire fifo_empty,
    output wire write_en,
    output wire read_en,
    output wire write_state,
    output wire read_state,
    output reg [8:0] write_total,
    output reg [8:0] read_total,
    output reg done
);

    // WRITE FSM states
    localparam WRITE = 1'b0;
    localparam WAIT_FULL = 1'b1;

    // READ FSM states
    localparam WAIT_EMPTY = 1'b0;
    localparam READ = 1'b1;

    reg wstate;
    reg rstate;
    reg [7:0] data_counter;
    wire [7:0] fifo_data;

    assign validA = (wstate == WRITE);
    assign ready = (rstate == READ);
    assign validB = !fifo_empty;
    assign write_state = (wstate == WRITE);
    assign read_state = (rstate == READ);
    assign dataA = data_counter;
    assign dataB = fifo_data;
    assign write_en =
        validA && !fifo_full && (write_total < 9'd256);
    assign read_en =
    ready && !fifo_empty &&
    !pause_read &&
    (read_total < 9'd256);

    async_fifo FIFO (
        .wr_clk(clkA),
        .rd_clk(clkB),
        .reset(reset),
        .write_en(write_en),
        .write_data(dataA),
        .read_en(read_en),
        .read_data(fifo_data),
        .fifo_full(fifo_full),
        .fifo_empty(fifo_empty)
    );

    // WRITE FSM - CLOCK A
    always @(posedge clkA or posedge reset) begin
        if (reset)
            wstate <= WRITE;
        else begin
            case (wstate)
                WRITE: begin
                    if (fifo_full || write_total == 9'd256)
                        wstate <= WAIT_FULL;
                end
                WAIT_FULL: begin
                    if (!fifo_full && write_total < 9'd256)
                        wstate <= WRITE;
                end
                default:
                    wstate <= WRITE;
            endcase
        end
    end
    always @(posedge clkB or posedge reset) begin
        if (reset)
            rstate <= WAIT_EMPTY;
        else begin
            case (rstate)
                WAIT_EMPTY: begin
                    if (!fifo_empty && read_total < 9'd256)
                        rstate <= READ;
                end
                READ: begin
                    if (fifo_empty || read_total == 9'd256)
                        rstate <= WAIT_EMPTY;
                end
                default:
                    rstate <= WAIT_EMPTY;
            endcase
        end
    end
    always @(posedge clkA or posedge reset) begin
        if (reset) begin
            data_counter <= 8'd0;
            write_total <= 9'd0;
        end
        else if (write_en) begin
            write_total <= write_total + 1'b1;
            if (data_counter == 8'd3)
                data_counter <= 8'd0;
            else
                data_counter <= data_counter + 1'b1;
        end
    end
    always @(posedge clkB or posedge reset) begin
        if (reset) begin
            read_total <= 9'd0;
            done <= 1'b0;
        end
        else if (read_en) begin
            read_total <= read_total + 1'b1;
            if (read_total == 9'd255)
                done <= 1'b1;
        end
    end
endmodule
