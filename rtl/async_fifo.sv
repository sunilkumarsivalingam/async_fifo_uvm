module async_fifo(
    async_fifo_intf.DUT fifo_if
);

    import async_fifo_pkg::*;

    // Local Parameter calculations - FIFO Address Width and Pointer Width
    localparam int unsigned ADDR_WIDTH = $clog2(FIFO_DEPTH);
    localparam int unsigned PTR_WIDTH = ADDR_WIDTH + 1;

    // Internal Write Signals
    logic [PTR_WIDTH-1:0] wr_ptr_gray;
    logic [ADDR_WIDTH-1:0] wr_addr;
    logic [PTR_WIDTH-1:0] wr_ptr_gray_sync;

    // Internal Read Signals
    logic [PTR_WIDTH-1:0] rd_ptr_gray;
    logic [ADDR_WIDTH-1:0] rd_addr;
    logic [PTR_WIDTH-1:0] rd_ptr_gray_sync;
    
    // Internal Reset Signals
    logic wr_rst_n;
    logic rd_rst_n;

    // Internal enable signals
    logic wr_accept;
    logic rd_accept;


    // Reset Synchronization for Write Clock
    reset_sync u_reset_sync_wr(
        .clk        (fifo_if.clk_wr), 
        .rst_n      (fifo_if.rst_n),
        .sync_rst_n (wr_rst_n) 
    );

    // Reset Synchronization for Read Clock
    reset_sync u_reset_sync_rd(
        .clk        (fifo_if.clk_rd),
        .rst_n      (fifo_if.rst_n),
        .sync_rst_n (rd_rst_n)
    );

    // Write Address and Full Logic
    wr_ptr_full #(FIFO_DEPTH) u_wr_ptr_full(
        .clk_wr(fifo_if.clk_wr),
        .wr_rst_n(wr_rst_n),
        .wr_en(fifo_if.wr_en),
        .rd_gray_sync(rd_ptr_gray_sync),
        .wr_addr(wr_addr),
        .wr_ptr_gray(wr_ptr_gray),
        .full(fifo_if.full)
    );

    // Read Address and Empty Logic
    rd_ptr_empty #(FIFO_DEPTH) u_rd_ptr_empty(
        .clk_rd(fifo_if.clk_rd),
        .rd_rst_n(rd_rst_n),
        .rd_en(fifo_if.rd_en),
        .wr_gray_sync(wr_ptr_gray_sync),
        .rd_addr(rd_addr),
        .rd_ptr_gray(rd_ptr_gray),
        .empty(fifo_if.empty)
    );

    // Gary code Write Synchronization with Read
    sync_2ff #(PTR_WIDTH) u_sync_2ff_wr(
        .clk(fifo_if.clk_rd),
        .rst_n(rd_rst_n),
        .asyn_in(wr_ptr_gray),
        .sync_out(wr_ptr_gray_sync)
    );

    // Gary code Read Synchronization with Write
    sync_2ff #(PTR_WIDTH) u_sync_2ff_rd(
        .clk(fifo_if.clk_wr),
        .rst_n(wr_rst_n),
        .asyn_in(rd_ptr_gray),
        .sync_out(rd_ptr_gray_sync)
    );

    // FIFO Memory
    fifo_mem #(DATA_WIDTH, FIFO_DEPTH) u_fifo_mem(
        .clk_wr(fifo_if.clk_wr),
        .wr_en(wr_accept),
        .wr_addr(wr_addr),
        .data_in(fifo_if.data_in),
        .clk_rd(fifo_if.clk_rd),
        .rd_en(rd_accept),
        .rd_addr(rd_addr),
        .data_out(fifo_if.data_out)
    );

    assign wr_accept = (wr_rst_n && fifo_if.wr_en && !fifo_if.full);
    assign rd_accept = (rd_rst_n && fifo_if.rd_en && !fifo_if.empty);

endmodule