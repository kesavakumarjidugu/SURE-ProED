module async_fifo_tb;

    reg rst;

    // ------------------------------------------------------------------------
    // Case 1: clkA = 100 MHz (half = 5.0 ns), clkB = 100 MHz (half = 5.0 ns)
    // ------------------------------------------------------------------------
    reg        clkA_1, clkB_1;
    wire       wr_en_1, rd_en_1, full_1, empty_1, valid_1, err_1;
    wire [7:0] wr_data_1, rd_data_1, cap_1;
    integer    wr_cnt_1, rd_cnt_1, err_cnt_1;

    // ------------------------------------------------------------------------
    // Case 2: clkA = 100 MHz (half = 5.0 ns), clkB = 75 MHz (half = 6.667 ns)
    // ------------------------------------------------------------------------
    reg        clkA_2, clkB_2;
    wire       wr_en_2, rd_en_2, full_2, empty_2, valid_2, err_2;
    wire [7:0] wr_data_2, rd_data_2, cap_2;
    integer    wr_cnt_2, rd_cnt_2, err_cnt_2;

    // ------------------------------------------------------------------------
    // Case 3: clkA = 75 MHz (half = 6.667 ns), clkB = 100 MHz (half = 5.0 ns)
    // ------------------------------------------------------------------------
    reg        clkA_3, clkB_3;
    wire       wr_en_3, rd_en_3, full_3, empty_3, valid_3, err_3;
    wire [7:0] wr_data_3, rd_data_3, cap_3;
    integer    wr_cnt_3, rd_cnt_3, err_cnt_3;

    // DUT Instances
    async_fifo_top #(.DATA_WIDTH(8), .DATA_DEPTH(64), .ADDR_WIDTH(6)) dut_c1 (
        .clkA(clkA_1), .clkB(clkB_1), .rst(rst),
        .wr_en(wr_en_1), .rd_en(rd_en_1), .wr_data(wr_data_1), .rd_data(rd_data_1),
        .full(full_1), .empty(empty_1), .captured_data(cap_1), .data_valid(valid_1), .err_flag(err_1)
    );

    async_fifo_top #(.DATA_WIDTH(8), .DATA_DEPTH(64), .ADDR_WIDTH(6)) dut_c2 (
        .clkA(clkA_2), .clkB(clkB_2), .rst(rst),
        .wr_en(wr_en_2), .rd_en(rd_en_2), .wr_data(wr_data_2), .rd_data(rd_data_2),
        .full(full_2), .empty(empty_2), .captured_data(cap_2), .data_valid(valid_2), .err_flag(err_2)
    );

    async_fifo_top #(.DATA_WIDTH(8), .DATA_DEPTH(64), .ADDR_WIDTH(6)) dut_c3 (
        .clkA(clkA_3), .clkB(clkB_3), .rst(rst),
        .wr_en(wr_en_3), .rd_en(rd_en_3), .wr_data(wr_data_3), .rd_data(rd_data_3),
        .full(full_3), .empty(empty_3), .captured_data(cap_3), .data_valid(valid_3), .err_flag(err_3)
    );

    // Clock Generators (100 MHz = 5.0 ns half, 75 MHz = 6.667 ns half)
    initial begin clkA_1 = 0; forever #5.0   clkA_1 = ~clkA_1; end
    initial begin clkB_1 = 0; #1.3; forever #5.0   clkB_1 = ~clkB_1; end

    initial begin clkA_2 = 0; forever #5.0   clkA_2 = ~clkA_2; end
    initial begin clkB_2 = 0; #1.3; forever #6.667 clkB_2 = ~clkB_2; end

    initial begin clkA_3 = 0; forever #6.667 clkA_3 = ~clkA_3; end
    initial begin clkB_3 = 0; #1.3; forever #5.0   clkB_3 = ~clkB_3; end

    // Monitors & Scoreboards
    always @(posedge clkA_1) if (!rst && wr_en_1) begin
        wr_cnt_1 = wr_cnt_1 + 1;
        if (full_1) err_cnt_1 = err_cnt_1 + 1;
    end
    always @(posedge clkB_1) begin
        if (!rst && rd_en_1 && empty_1) err_cnt_1 = err_cnt_1 + 1;
        if (!rst && valid_1) begin rd_cnt_1 = rd_cnt_1 + 1; if (err_1) err_cnt_1 = err_cnt_1 + 1; end
    end

    always @(posedge clkA_2) if (!rst && wr_en_2) begin
        wr_cnt_2 = wr_cnt_2 + 1;
        if (full_2) err_cnt_2 = err_cnt_2 + 1;
    end
    always @(posedge clkB_2) begin
        if (!rst && rd_en_2 && empty_2) err_cnt_2 = err_cnt_2 + 1;
        if (!rst && valid_2) begin rd_cnt_2 = rd_cnt_2 + 1; if (err_2) err_cnt_2 = err_cnt_2 + 1; end
    end

    always @(posedge clkA_3) if (!rst && wr_en_3) begin
        wr_cnt_3 = wr_cnt_3 + 1;
        if (full_3) err_cnt_3 = err_cnt_3 + 1;
    end
    always @(posedge clkB_3) begin
        if (!rst && rd_en_3 && empty_3) err_cnt_3 = err_cnt_3 + 1;
        if (!rst && valid_3) begin rd_cnt_3 = rd_cnt_3 + 1; if (err_3) err_cnt_3 = err_cnt_3 + 1; end
    end

    // Stimulus & Summary Output
    initial begin
        wr_cnt_1 = 0; rd_cnt_1 = 0; err_cnt_1 = 0;
        wr_cnt_2 = 0; rd_cnt_2 = 0; err_cnt_2 = 0;
        wr_cnt_3 = 0; rd_cnt_3 = 0; err_cnt_3 = 0;

        rst = 1'b1;
        #40;
        rst = 1'b0;

        #4000;

        $display("========================================");
        $display("CASE 1 (100 MHz / 100 MHz)");
        $display("Total Writes : %0d | Total Reads : %0d | Errors : %0d | FULL : %0b | EMPTY : %0b",
                 wr_cnt_1, rd_cnt_1, err_cnt_1, full_1, empty_1);
        $display("----------------------------------------");
        $display("CASE 2 (100 MHz / 75 MHz)");
        $display("Total Writes : %0d | Total Reads : %0d | Errors : %0d | FULL : %0b | EMPTY : %0b",
                 wr_cnt_2, rd_cnt_2, err_cnt_2, full_2, empty_2);
        $display("----------------------------------------");
        $display("CASE 3 (75 MHz / 100 MHz)");
        $display("Total Writes : %0d | Total Reads : %0d | Errors : %0d | FULL : %0b | EMPTY : %0b",
                 wr_cnt_3, rd_cnt_3, err_cnt_3, full_3, empty_3);
        $display("========================================");
        $finish;
    end

endmodule
