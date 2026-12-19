module write_fsm #(
    parameter DATA_WIDTH = 8
)(
    input  wire                  clkA,
    input  wire                  rst,        // Active-high reset
    input  wire                  full,       // From Async FIFO (clkA domain)
    output wire                  wr_en,      // Write enable to FIFO
    output wire [DATA_WIDTH-1:0] wr_data     // Incremental 4-value pattern
);

    // State encoding
    localparam W_IDLE  = 1'b0;
    localparam W_WRITE = 1'b1;

    reg       state, next_state;
    reg [1:0] pattern_cnt; // 2-bit counter cycles 0 -> 1 -> 2 -> 3 -> 0

    // Next-state logic
    always @(*) begin
        next_state = state;
        case (state)
            W_IDLE:  next_state = W_WRITE;
            W_WRITE: next_state = W_WRITE;
            default: next_state = W_IDLE;
        endcase
    end

    // Write enable is strictly gated by !full and being in W_WRITE
    assign wr_en   = (state == W_WRITE) && !full;
    assign wr_data = {{(DATA_WIDTH-2){1'b0}}, pattern_cnt}; // 0x00, 0x01, 0x02, 0x03

    // Sequential state and data pattern update
    always @(posedge clkA or posedge rst) begin
        if (rst) begin
            state       <= W_IDLE;
            pattern_cnt <= 2'b00;
        end else begin
            state <= next_state;
            // Increment ONLY on a successful write (when FIFO is not full)
            if (wr_en) begin
                pattern_cnt <= pattern_cnt + 2'b01;
            end
        end
    end

endmodule


// ============================================================================
// 2. Read Domain Controller (clkB) - Updated for FWFT Semantics
// ============================================================================
module read_fsm #(
    parameter DATA_WIDTH = 8
)(
    input  wire                  clkB,
    input  wire                  rst,           // Active-high reset
    input  wire                  empty,         // From Async FIFO (clkB domain)
    input  wire [DATA_WIDTH-1:0] rd_data,       // Data from Async FIFO (FWFT)
    output wire                  rd_en,         // Read enable to FIFO
    output reg  [DATA_WIDTH-1:0] captured_data, // Registered received data
    output reg                   data_valid,    // Pulses high when captured_data is valid
    output reg                   err_flag       // High on sequence mismatch
);

    // State encoding
    localparam R_IDLE = 1'b0;
    localparam R_READ = 1'b1;

    reg       state, next_state;
    reg [1:0] exp_cnt; // Expected 4-value pattern: 0x00 -> 0x01 -> 0x02 -> 0x03

    // Next-state logic
    always @(*) begin
        next_state = state;
        case (state)
            R_IDLE:  next_state = R_READ;
            R_READ:  next_state = R_READ;
            default: next_state = R_IDLE;
        endcase
    end

    // Read enable is strictly gated by !empty and being in R_READ
    assign rd_en = (state == R_READ) && !empty;

    // Sequential state, data capture, and sequence checker
    always @(posedge clkB or posedge rst) begin
        if (rst) begin
            state         <= R_IDLE;
            exp_cnt       <= 2'b00;
            captured_data <= {DATA_WIDTH{1'b0}};
            data_valid    <= 1'b0;
            err_flag      <= 1'b0;
        end else begin
            state <= next_state;

            // FWFT FIFO: read_data is valid on the SAME cycle rd_en is asserted
            if (rd_en) begin
                captured_data <= rd_data;
                data_valid    <= 1'b1;

                if (rd_data !== {{(DATA_WIDTH-2){1'b0}}, exp_cnt}) begin
                    err_flag <= 1'b1;
                end else begin
                    err_flag <= 1'b0;
                end

                exp_cnt <= exp_cnt + 2'b01;
            end else begin
                data_valid <= 1'b0;
            end
        end
    end

endmodule


// ============================================================================
// 3. Top-Level Wrapper (instantiates unmodified fifo_async.v)
// ============================================================================
module async_fifo_top #(
    parameter DATA_WIDTH = 8,
    parameter DATA_DEPTH = 64,
    parameter ADDR_WIDTH = 6   // 2^6 = 64
)(
    input  wire                  clkA,
    input  wire                  clkB,
    input  wire                  rst,           // Active-high global reset
    output wire                  wr_en,
    output wire                  rd_en,
    output wire [DATA_WIDTH-1:0] wr_data,
    output wire [DATA_WIDTH-1:0] rd_data,
    output wire                  full,
    output wire                  empty,
    output wire [DATA_WIDTH-1:0] captured_data,
    output wire                  data_valid,
    output wire                  err_flag
);

    // Independent Write FSM (clkA domain)
    write_fsm #(
        .DATA_WIDTH(DATA_WIDTH)
    ) u_write_fsm (
        .clkA    (clkA),
        .rst     (rst),
        .full    (full),
        .wr_en   (wr_en),
        .wr_data (wr_data)
    );

    // Unmodified GitHub fifo_async.v instance
    fifo_async #(
        .DataWidth(DATA_WIDTH),
        .DataDepth(DATA_DEPTH),
        .AddrWidth(ADDR_WIDTH),
        .SyncStages(2),
        .InitFile(""),
        .InitCount(0),
        .VendorImpl("")
    ) u_fifo (
        .write_clk   (clkA),
        .write_reset (rst),
        .write_en    (wr_en),
        .write_data  (wr_data),
        .fifo_full   (full),
        .read_clk    (clkB),
        .read_reset  (rst),
        .read_en     (rd_en),
        .read_data   (rd_data),
        .fifo_empty  (empty)
    );

    // Independent Read FSM (clkB domain)
    read_fsm #(
        .DATA_WIDTH(DATA_WIDTH)
    ) u_read_fsm (
        .clkB          (clkB),
        .rst           (rst),
        .empty         (empty),
        .rd_data       (rd_data),
        .rd_en         (rd_en),
        .captured_data (captured_data),
        .data_valid    (data_valid),
        .err_flag      (err_flag)
    );

endmodule
