module sync_2ff #(
    parameter int unsigned WIDTH = 4
)(
    input logic clk,
    input logic rst_n,
    input logic [WIDTH-1:0] asyn_in,
    output logic [WIDTH-1:0] sync_out
);

    (* ASYNC_REG = "TRUE" *) logic [WIDTH-1:0] ff1_q;
    (* ASYNC_REG = "TRUE" *) logic [WIDTH-1:0] ff2_q;

    // 2FF Synchronize
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ff1_q <= '0;
            ff2_q <= '0;
        end
        else begin
            ff1_q <= asyn_in;
            ff2_q <= ff1_q;
        end
    end

    assign sync_out = ff2_q;

endmodule