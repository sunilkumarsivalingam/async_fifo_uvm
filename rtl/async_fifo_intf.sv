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

    modport DUT (
    input clk_wr, clk_rd, rst_n, wr_en, rd_en, data_in,
    output full, empty, data_out
    );

    modport TB (
        input full, empty, data_out,
        output wr_en, rd_en, data_in, clk_rd, clk_wr, rst_n
    );

endinterface