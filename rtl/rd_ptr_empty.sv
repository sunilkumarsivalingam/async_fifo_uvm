module rd_ptr_empty #(
    parameter int unsigned FIFO_DEPTH = 16,
    localparam int unsigned ADDR_WIDTH = $clog2(FIFO_DEPTH),
    localparam int unsigned PTR_WIDTH = ADDR_WIDTH + 1
)(
    input logic clk_rd,
    input logic rd_rst_n,
    input logic rd_en,
    input logic [PTR_WIDTH-1:0] wr_gray_sync,

    output logic [ADDR_WIDTH-1:0] rd_addr,
    output logic [PTR_WIDTH-1:0] rd_ptr_gray,
    output logic empty
);

    // Internal Signal
    logic [PTR_WIDTH-1:0] rd_ptr_bin;
    logic [PTR_WIDTH-1:0] rd_ptr_bin_next;
    logic [PTR_WIDTH-1:0] rd_ptr_gray_next;
    logic empty_next;

    // Next Binary Calculation
    always_comb begin
        if(rd_en && !empty) begin
            rd_ptr_bin_next = rd_ptr_bin + 1'b1;
        end
        else begin
            rd_ptr_bin_next = rd_ptr_bin;
        end
    end

    // Memory address extraction
    assign rd_addr = rd_ptr_bin[ADDR_WIDTH-1:0];

    // Binary to Gray Code Encoding
    assign rd_ptr_gray_next = rd_ptr_bin_next ^ (rd_ptr_bin_next >> 1);

    // Empty condition calculation
    assign empty_next = (wr_gray_sync == rd_ptr_gray_next);

    // Sequential Logic - Store Calculated Values
    always_ff @(posedge clk_rd or negedge rd_rst_n) begin
        if(!rd_rst_n) begin
            rd_ptr_bin <= '0;
            rd_ptr_gray <= '0;
            empty <= 1'b1;
        end
        else begin
            rd_ptr_bin <= rd_ptr_bin_next;
            rd_ptr_gray <= rd_ptr_gray_next;
            empty <= empty_next;
        end
    end

endmodule