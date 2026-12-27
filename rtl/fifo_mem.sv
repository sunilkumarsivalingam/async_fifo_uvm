module fifo_mem #(
    parameter int unsigned DATA_WIDTH = 32,
    parameter int unsigned FIFO_DEPTH = 16,

    localparam int unsigned ADDR_WIDTH = $clog2(FIFO_DEPTH)
)(
    // Write Side Signals
    input logic clk_wr,
    input logic wr_en,
    input logic [ADDR_WIDTH-1:0] wr_addr,
    input logic [DATA_WIDTH-1:0] data_in,

    // Read Side Signals
    input logic clk_rd,
    input logic rd_en,
    input logic [ADDR_WIDTH-1:0] rd_addr,

    // Output Signal
    output logic [DATA_WIDTH-1:0] data_out
);
    // Internal Memory
    logic [DATA_WIDTH-1:0] mem [0:FIFO_DEPTH-1];

    always_ff @(posedge clk_wr) begin
        if(wr_en) begin
            mem[wr_addr] <= data_in;
        end
    end

    always_ff @(posedge clk_rd) begin
        if(rd_en) begin
            data_out <= mem[rd_addr];
        end
    end

endmodule