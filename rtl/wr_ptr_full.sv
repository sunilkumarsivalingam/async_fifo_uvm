module wr_ptr_full #(
    parameter int unsigned FIFO_DEPTH = 16,
    localparam int unsigned ADDR_WIDTH = $clog2(FIFO_DEPTH),
    localparam int unsigned PTR_WIDTH = ADDR_WIDTH + 1
)(
    input logic clk_wr,                         // Write Clock
    input logic wr_rst_n,                       // Write reset
    input logic wr_en,                          // Write Enable
    input logic [PTR_WIDTH-1:0]rd_gray_sync,    // Read gray code synchroniser

    output logic [ADDR_WIDTH-1:0] wr_addr,      // Write address
    output logic [PTR_WIDTH-1:0] wr_ptr_gray,   // Write gray code current state
    output logic full                           // FIFO full condition
);

    // Internal Signals
    logic [PTR_WIDTH-1:0] wr_ptr_bin;           // Write pointer in Binary - Current State
    logic [PTR_WIDTH-1:0] wr_ptr_bin_next;      // Write pointer in Binary - Next State
    logic [PTR_WIDTH-1:0] wr_ptr_gray_next;     // Write gray code next state
    logic full_next;                            // FIFO Full condition next

    // Next Binary Pointer Calculation
    always_comb begin
        if (wr_en && !full) begin
            wr_ptr_bin_next = wr_ptr_bin + 1'b1;
        end
        else begin
            wr_ptr_bin_next = wr_ptr_bin;
        end
    end

    // Memory Address extraction
    assign wr_addr = wr_ptr_bin[ADDR_WIDTH-1:0];

    // Binary to Gray Code Encoding
    assign wr_ptr_gray_next = wr_ptr_bin_next ^ (wr_ptr_bin_next >> 1);

    // Full condition calculation
    // Upper two Gray bits must be opposite.
    // Remaining bits must be identical.
    assign full_next = (wr_ptr_gray_next[PTR_WIDTH-1:PTR_WIDTH-2] == ~rd_gray_sync[PTR_WIDTH-1:PTR_WIDTH-2]) &&
                        (wr_ptr_gray_next[PTR_WIDTH-3:0] == rd_gray_sync[PTR_WIDTH-3:0]);

    // Sequential Logic - Store Calculated Values
    always_ff @(posedge clk_wr or negedge wr_rst_n) begin
        if(!wr_rst_n) begin
            wr_ptr_bin <= '0;
            wr_ptr_gray <= '0;
            full <= 1'b0;
        end
        else begin
            wr_ptr_bin <= wr_ptr_bin_next;
            wr_ptr_gray <= wr_ptr_gray_next;
            full <= full_next;
        end
    end

endmodule