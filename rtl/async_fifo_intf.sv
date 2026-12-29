interface async_fifo_intf;

    import async_fifo_pkg::*;

    // Reset
    logic rst_n;

    // Input and Write Side interface
    logic clk_wr;
    logic wr_en;
    logic [DATA_WIDTH-1:0] data_in;

    // Input and Read Side Interface
    logic clk_rd;
    logic rd_en;

    // Outputs
    logic full;
    logic empty;
    logic [DATA_WIDTH-1:0] data_out;

    // DUT Signals
    modport DUT (
    input clk_wr, clk_rd, rst_n, wr_en, rd_en, data_in,
    output full, empty, data_out
    );

    // Write Signal
    modport WR_TB (
        input full, clk_wr, rst_n,
        output wr_en, data_in
    );

    // Read Signals
    modport RD_TB (
        input empty, data_out, clk_rd, rst_n,
        output rd_en
    );

endinterface